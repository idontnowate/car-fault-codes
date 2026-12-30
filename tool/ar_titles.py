"""Builds Arabic titles for trouble codes from their English definition.

A definition is a component phrase plus a fault pattern ("Fuel Pump A Control Circuit Low").  The component phrase is cut
into known chunks (tool/terms/*.txt, longest match first) and the chunks are joined in Arabic order; the fault pattern
picks a hand-written Arabic template.  Nothing is guessed: a phrase with an unknown word yields no title and is reported,
so it can be added to the dictionary or to tool/terms/manual_titles.txt.
"""
from __future__ import annotations
import glob, os, re
from dataclasses import dataclass, field

from ar_rules import LOW_HIGH, QTY, RULES_C

HERE = os.path.dirname(os.path.abspath(__file__))


def load_terms(folder: str = os.path.join(HERE, "terms")) -> dict[str, str]:
    terms: dict[str, str] = {}
    for path in sorted(glob.glob(os.path.join(folder, "0*.txt"))):
        for line in open(path, encoding="utf-8"):
            line = line.rstrip("\n")
            if not line.strip() or line.startswith("#"):
                continue
            en, ar = line.split("|", 1)
            terms[en.strip().lower()] = ar.strip()
    return terms


TERMS = load_terms()
MAX_WORDS = max(len(k.split()) for k in TERMS)

# ---------------------------------------------------------------- Arabic joining

def definite(ar: str) -> str:
    return re.sub(r"\s*\+\S$", "", ar).replace("~", "ال")


def construct(ar: str) -> str:
    return re.sub(r"\s*\+\S$", "", ar).replace("~", "")


def with_prefix(prefix: str, text: str) -> str:
    """Joins the one-letter prepositions ب and ل to a word, with the usual spelling changes."""
    if not text:
        return text
    if text[0] == "(":
        return f"{prefix}ـ{text}"
    if re.match(r"[A-Za-z0-9]", text):
        return f"{prefix}ـ {text}"
    if text.startswith("ال") and prefix == "ل":
        rest = text[2:]
        return "ل" + rest if rest.startswith("ل") else "لل" + rest
    return prefix + text


def _closed(ar: str) -> bool:
    """True when nothing can be added straight after the chunk, so the next one needs a preposition."""
    if "+" in ar or re.search(r"\s(?:ب|لل)\S|\s(?:من|في|على|مع) ", ar):
        return True
    marks = ar.count("~")
    if marks >= 2 or "(" in ar:
        return True
    if marks == 0:
        return bool(re.search(r"(^|\s)ال", ar)) or bool(re.search(r"[A-Za-z]", ar))
    return False


@dataclass
class Phrase:
    text: str = ""
    quals: list[str] = field(default_factory=list)
    missing: list[str] = field(default_factory=list)
    chunks: list[str] = field(default_factory=list)


DESIG = re.compile(r"^(?:[A-Z]|[A-Z]\d|\d{1,2}|[A-Z](?:/[A-Z])+|\d(?:/\d)+|[A-Z]-[A-Z](?:-[A-Z])?|[A-Z]\+|II|I)$")


def chunk_phrase(en: str):
    words = [w for w in re.split(r"\s+", en.replace(" - ", " ").strip(" -,.:;")) if w]
    out, missing, i = [], [], 0          # out: [english, arabic, designator]
    pending = ""
    while i < len(words):
        w = words[i].strip(",")
        size = 0
        for n in range(min(MAX_WORDS, len(words) - i), 0, -1):
            key = " ".join(words[i:i + n]).lower().strip(",")
            if key in TERMS and not (n == 1 and re.fullmatch(r"[A-Za-z]|\d{1,2}", w)):
                size = n
                break
        if size:
            key = " ".join(words[i:i + size]).lower().strip(",")
            out.append([key, TERMS[key], ""])
            if pending:
                out[-1][2], pending = pending, ""
            i += size
        elif DESIG.match(w):
            if out and not out[-1][2]:
                out[-1][2] = w
            elif out:
                out[-1][2] += " " + w
            else:
                pending = w
            i += 1
        else:
            missing.append(w)
            i += 1
    return out, missing


def translate_np(en: str) -> Phrase:
    en = en.strip(" -,")
    for sep, joiner in ((" and ", " و"), (" & ", " و"), (" or ", " أو ")):
        if sep in en.lower() and en.lower() not in TERMS:
            i = en.lower().index(sep)
            a, b = translate_np(en[:i]), translate_np(en[i + len(sep):])
            if a.text and b.text:
                return Phrase(a.text + joiner + b.text, a.quals + [q for q in b.quals if q not in a.quals],
                              a.missing + b.missing, a.chunks + b.chunks)
    raw, missing = chunk_phrase(en)
    ph = Phrase(missing=missing, chunks=[c[0] for c in raw])
    items = []
    for key, ar, d in raw:
        if ar.startswith("@"):
            ph.quals.append(ar[1:] + (f" {d}" if d else ""))
        else:
            items.append([key, ar, d])
    if not items:
        return ph
    head_d = items[-1][2]
    others = any(c[2] for c in items[:-1])
    tail = ""
    if head_d and len(items) > 1 and not others:
        tail, items[-1][2] = head_d, ""
    text, prefix = "", ""
    for pos in range(len(items) - 1, -1, -1):
        key, ar, d = items[pos]
        last = pos == 0
        m = re.search(r"\+(\S)$", ar)
        if last:
            piece = definite(ar) + (f" {d}" if d else "")
            nxt = ""
        elif d or _closed(ar):
            piece = definite(ar) + (f" {d}" if d else "")
            nxt = m.group(1) if m else "ل"
        else:
            piece, nxt = construct(ar), ""
        text += (" " if text else "") + (with_prefix(prefix, piece) if prefix else piece)
        prefix = nxt
    ph.text = text + (f" {tail}" if tail else "")
    return ph


# ---------------------------------------------------------------- normalising the English text

ABBR = [
    (r"\s?#\s?(?=\d)", " "), (r"\bCircuit Is\b", "Circuit"), (r"\bGND\b", "Ground"), (r"\bIAT(?! Sensor| Circuit| Signal| B1)\b", "Intake Air Temperature"),
    (r"\bECT\b(?! Sensor)", "Engine Coolant Temperature"), (r"\bIAT Sensor\b", "Intake Air Temperature Sensor"), (r"\bECT Sensor\b", "Engine Coolant Temperature Sensor"),
    (r"\bShort Circuit [Tt]o\b", "Circuit Short To"), (r"\bShort Circuit\b", "Circuit Short"), (r"\bCircuit Shorts? [Tt]o Ground\b", "Circuit Short To Ground"),
    (r"\bGrounded Circuit\b", "Circuit Short To Ground"), (r"\bCircuit Grounded\b", "Circuit Short To Ground"), (r"\bCircuit Signal (?=High|Low)", "Circuit "),
    (r"\b(Low|High) Voltage Input\b", r"\1 Voltage"), (r"\bSensor Heating Circuit\b", "Sensor Heater Circuit"),
    (r"\bCkt\.?\b", "Circuit"), (r"\bSw\.?(?=\s|$)", "Switch"), (r"\bTemp\.?(?=\s|$)", "Temperature"), (r"\bVolt(?=\s(?:Low|High|Circuit))", "Voltage"),
    (r"\bPerf\.?\b", "Performance"), (r"\bPress\.?(?=\s|$)", "Pressure"), (r"\bCont\.?(?=\s)", "Control"), (r"\bCtrl\b", "Control"),
    (r"\bAux\.?\b", "Auxiliary"), (r"\bTrans\.?(?=\s)", "Transmission"), (r"\bCyl\.?\s?(?=#?\d)", "Cylinder "), (r"\bNo\.?\s(?=\d)", ""),
    (r"\bH02S", "HO2S"), (r"\bHeated Oxygen Sensor\b", "HO2S"), (r"\bOxygen Sensor\b", "O2 Sensor"), (r"\bO2S\b", "O2 Sensor"),
    (r"\bHO2S\s?(\d)(\d)\b", r"HO2S (Bank \1 Sensor \2)"), (r"\bHO2S\s?(\d)/(\d)\b", r"HO2S (Bank \1 Sensor \2)"),
    (r"\bAPP Sensor\b", "Accelerator Pedal Position Sensor"), (r"\bRange Performance\b", "Range/Performance"), (r"\bRange\s?/\s?Perform(?:ance)?\b", "Range/Performance"),
    (r"\bShort(?:ed)? [Tt]o Gnd\b", "Short To Ground"), (r"\bShort [Tt]o (?:B\+|Battery Positive|Battery Voltage|Battery|Vbatt|VBAT|Vbat|Positive|Power|Voltage)(?=\s|$)", "Short To Battery"),
    (r"\bShorted [Tt]o (?:B\+|Battery Positive|Battery Voltage|Battery|Vbatt|VBAT|Vbat|Power|Voltage)(?=\s|$)", "Short To Battery"),
    (r"\bElectrical Malfunction\b", "Electrical"), (r"\bMalf\.?\b", "Malfunction"), (r"\bMis-?fire\b", "Misfire"), (r"\bSolenoid 'B'", "Solenoid B"),
    (r"\bLeft Hand\b", "Left"), (r"\bRight Hand\b", "Right"), (r"\bSignals?\s+Intermittent\b", "Signal Intermittent"),
    (r"\bAir Conditioning\b", "A/C"), (r"\bOil Temp\b", "Oil Temperature"), (r"\bAirbag\b", "Air Bag"),
]


def normalize(t: str) -> str:
    t = (t.replace("“", '"').replace("”", '"').replace("–", "-").replace("—", "-").replace("’", "'").replace("‘", "'"))
    t = re.sub(r'"([^"]+)"', r"\1", t)
    t = re.sub(r"(?<![A-Za-z])'([A-Z0-9])'", r"\1", t)
    t = re.sub(r"\s+", " ", t).strip(" .")
    for rx, rep in ABBR:
        t = re.sub(rx, rep, t)
    t = re.sub(r"\b((?:\w+ ){1,3}\w+) \(?\1\)?(?=\s|$)", r"\1", t)          # "Engine Coolant Temperature (Engine Coolant Temperature)"
    t = re.sub(r"\bCircuit Voltage (Low|High)\b", r"Circuit \1", t)
    t = re.sub(r"\bCircuit (Low|High) (?:Input|Voltage)\b", r"Circuit \1", t)
    # "X Circuit A Low" -> "X A Circuit Low"
    t = re.sub(r"\b((?:Control |Sense |Feedback )?Circuit) ((?:[A-Z]|\d|[A-Z]/[A-Z]))(?=$|\s(?!Correlation)|/(?:Open|Performance))", r"\2 \1", t)
    t = re.sub(r"\bThrottle Actuator ([A-Z]) Control\b", r"Throttle Actuator Control \1", t)
    t = re.sub(r"\bThrottle Actuator Control ([A-Z]) Motor\b", r"Throttle Actuator Control Motor \1", t)
    t = re.sub(r"\bFuel Injection Pump\b", "Fuel Injection Pump", t)
    return re.sub(r"\s+", " ", t).strip(" -")


QUAL = [
    (re.compile(r"^TCM A/T (?=\w)"), lambda m: "كمبيوتر الگير"),
    (re.compile(r"\bBank (\d) \+ (\d) Sensor (\d)\b"), lambda m: f"بنك {m[1]} و{m[2]}، حساس {m[3]}"),
    (re.compile(r"^(?P<a>[AB]) (?=Camshaft (?:Profile|Position Actuator))"), lambda m: f"كامات {m['a']}"),
    (re.compile(r"\(?\bBank (\d) Sensor (\d)\s*/\s*Bank (\d) Sensor (\d)\b\)?"), lambda m: f"بنك {m[1]} حساس {m[2]} / بنك {m[3]} حساس {m[4]}"),
    (re.compile(r"\s(?:-\s)?[Dd]uring Cylinder Deactivation\b"), lambda m: "أثناء إيقاف بعض السلندرات"),
    (re.compile(r"\s(?:-\s)?[Dd]uring Deceleration\b"), lambda m: "أثناء تخفيف السرعة"),
    (re.compile(r"\s(?:[Aa]t|[Dd]uring) Idle\b"), lambda m: "على وضع الخمول"),
    (re.compile(r"\sOff Idle\b"), lambda m: "خارج وضع الخمول"),
    (re.compile(r"\s[Aa]t Higher Load\b"), lambda m: "عند الحمل العالي"),
    (re.compile(r"\s(?:-\s)?[Ff]orced Limited Power\b"), lambda m: "الكمبيوتر حدّد قوة المحرك"),
    (re.compile(r"\s(?:-\s)?[Ff]orced Limited RPM\b"), lambda m: "الكمبيوتر حدّد دورات المحرك"),
    (re.compile(r"\s(?:-\s)?[Ff]orced Engine Shutdown\b"), lambda m: "الكمبيوتر أطفأ المحرك"),
    (re.compile(r"\(?\bBanks? (\d)\s*(?:-|,)?\s*Sensors? (\d)\b\)?"), lambda m: f"بنك {m[1]}، حساس {m[2]}"),
    (re.compile(r"\(?\bBank (\d) Unit (\d)\b\)?"), lambda m: f"بنك {m[1]}، وحدة {m[2]}"),
    (re.compile(r"\(?\bBanks? (\d) (?:and|or|&) (?:Bank )?(\d)\b\)?"), lambda m: f"بنك {m[1]} و{m[2]}"),
    (re.compile(r"\(?\bBank ?(\d)\b\)?"), lambda m: f"بنك {m[1]}"),
    (re.compile(r"\(Sensor (\d)\)"), lambda m: f"حساس {m[1]}"),
    (re.compile(r"(?<=HO2S) Sensor (\d)\b"), lambda m: f"حساس {m[1]}"),
    (re.compile(r"\((?:Cam/Rotor/Injector)\)"), lambda m: "كامة/روتور/بخاخ"),
    (re.compile(r"\((?:Single Sensor|or Single Sensor)\)"), lambda m: "حساس واحد"),
]


def take_quals(t: str):
    quals = []
    for rx, fn in QUAL:
        while True:
            m = rx.search(t)
            if not m:
                break
            q = fn(m)
            if q not in quals:
                quals.append(q)
            t = (t[:m.start()] + " " + t[m.end():])
    t = re.sub(r"\(\s*\)", " ", t)
    return re.sub(r"\s+", " ", t).strip(" -,"), quals


@dataclass
class Title:
    ar: str = ""
    fault: str = ""
    np_en: str = ""
    np_ar: str = ""
    quals: list[str] = field(default_factory=list)
    missing: list[str] = field(default_factory=list)


def load_manual() -> dict[str, tuple[str, str]]:
    out: dict[str, tuple[str, str]] = {}
    for path in sorted(glob.glob(os.path.join(HERE, "terms", "manual_*.txt"))):
        for line in open(path, encoding="utf-8"):
            line = line.rstrip("\n")
            if not line.strip() or line.startswith("# "):
                continue
            en, fault, ar = [p.strip() for p in line.split("|", 2)]
            for variant in expand(en):
                out.setdefault(mask(variant)[0].lower(), (fault, ar))
                out.setdefault(mask(normalize(variant))[0].lower(), (fault, ar))
    return out


def expand(en: str) -> list[str]:
    """"'A [B;C] D' -> 'A B D', 'A C D'; '[B]' alone means optional."""
    m = re.search(r"\[([^\[\]]*)\]", en)
    if not m:
        return [re.sub(r"\s+", " ", en).strip()]
    options = m[1].split(";") if ";" in m[1] else [m[1], ""]
    return [v for o in options for v in expand(en[:m.start()] + o + en[m.end():])]


LETTER = re.compile(r"(?<![\w/'(&-])[A-Z](?![\w/')&-])")


def mask(t: str):
    """Replaces digits that index a part ("Cylinder 3") by # so that one manual line covers the whole family."""
    nums = re.findall(r"(?<![\w.])\d{1,2}(?![\w.%])", t)
    return re.sub(r"(?<![\w.])\d{1,2}(?![\w.%])", "#", t), nums


def _fill(tpl: str, ph: Phrase) -> str:
    return tpl.replace("{bx}", with_prefix("ب", ph.text)).replace("{lx}", with_prefix("ل", ph.text)).replace("{x}", ph.text)


def _finish(text: str, quals: list[str]) -> str:
    seen = []
    for q in quals:
        if q not in seen:
            seen.append(q)
    if seen:
        text += " (" + "، ".join(seen) + ")"
    text = re.sub(r"\s+", " ", text).strip()
    text = re.sub(r"(?<!\w)ال(?=[A-Za-z])", "", text)                      # "صمام دخول الABS"
    return re.sub(r"(?<!\w)(\w{3,}) ((?:ال)?\1)(?!\w)", r"\2", text)       # "شدّاد حزام حزام الأمان"


MANUAL: dict[str, tuple[str, str]] = {}


def _correlation(core: str):
    """'X Temperature/Y Temperature Correlation': two different readings that disagree."""
    m = re.match(r"(.+?) (?:Correlation|Mismatch|Plausibility)$", core, re.I)
    if not m:
        return None
    text = m[1]
    for sep in (" - ", " / ", "/"):
        for i in [k.start() for k in re.finditer(re.escape(sep), text)]:
            a, b = text[:i].strip(), text[i + len(sep):].strip()
            if all(QTY.search(p) or re.search(r"(?:sensor|position|switch)(?: [A-Z0-9]{1,2})?$", p, re.I) for p in (a, b)):
                pa, pb = translate_np(a), translate_np(b)
                if pa.text and pb.text and not pa.missing and not pb.missing:
                    return pa, pb
    return None


def translate(title_en: str) -> Title:
    global MANUAL
    if not MANUAL:
        MANUAL = load_manual() or {"": ("", "")}
    base = normalize(title_en)
    core, quals = take_quals(base)
    for cand, q in ((base, []), (core, quals)):
        key, nums = mask(cand)
        letters = LETTER.findall(key)
        for k, used in ((key, []), (LETTER.sub("@", key), letters)):
            hit = MANUAL.get(k.lower())
            if hit:
                fault, ar = hit
                ar = re.sub(r"\{#(\d)\}", lambda m: nums[int(m[1]) - 1], ar)
                ar = re.sub(r"\{@(\d)\}", lambda m: used[int(m[1]) - 1], ar)
                for n in nums:
                    ar = ar.replace("#", n, 1)
                for n in used:
                    ar = ar.replace("@", n, 1)
                return Title(_finish(ar, q), fault, cand, "", q)
    pair = _correlation(core)
    if pair:
        a, b = pair
        return Title(_finish(f"عدم تطابق بين {a.text} و{b.text}", a.quals + b.quals + quals), "corr", core, a.text, quals)
    best_missing: tuple[str, list[str]] | None = None
    for rx, fault, tpl in RULES_C:
        m = rx.match(core)
        if not m:
            continue
        ph = translate_np(m["x"])
        if "{d}" in tpl:
            tpl = tpl.replace("{d}", m["d"])
        if "{y}" in tpl:
            other = translate_np(m["y"])
            tpl = tpl.replace("{y}", other.text)
            ph.missing += other.missing
        if ph.text and not ph.missing:
            return Title(_finish(_fill(tpl, ph), ph.quals + quals), fault, m["x"], ph.text, ph.quals + quals)
        if best_missing is None or len(ph.missing) < len(best_missing[1]):
            best_missing = (m["x"], ph.missing)
    for rx, fault, tq, td in LOW_HIGH:
        m = rx.match(core)
        if m:
            ph = translate_np(m["x"])
            if ph.text and not ph.missing:
                return Title(_finish(_fill(tq if QTY.search(m["x"]) else td, ph), ph.quals + quals), fault, m["x"], ph.text, ph.quals + quals)
    ph = translate_np(core)
    if ph.text and not ph.missing:
        tpl = "خلل في {x}" if not QTY.search(core) else "قيمة غير طبيعية في {x}"
        return Title(_finish(_fill(tpl, ph), ph.quals + quals), "generic", core, ph.text, ph.quals + quals)
    if best_missing and best_missing[1]:
        return Title("", "", best_missing[0], "", quals, best_missing[1])
    return Title("", "", core, "", quals, ph.missing or ["?"])
