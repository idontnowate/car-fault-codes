#!/usr/bin/env python3
"""Builds the offline database (assets/db) from the open data sets and the Arabic knowledge base.

    tool/sources.sh && python3 -I tool/build_db.py --src .sources

Row layout of codes_*.json is documented in ROW below; lib/data/models.dart reads it.
"""
import argparse, collections, concurrent.futures as cf, glob, json, os, re, sqlite3, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import ar_titles as T                                    # noqa: E402
from kb import checks, faults                            # noqa: E402
from kb.causes import CAUSES                             # noqa: E402
from kb.context import place, place_symptom                             # noqa: E402
from kb.mapping import map_cause, map_symptom            # noqa: E402
from kb.match import ALL, match                          # noqa: E402
from kb.symptoms import SYMPTOMS                         # noqa: E402
from makes import FAMILIES, FAMILY_AR, GROUPS, MAKES, POPULAR  # noqa: E402

VERSION = 1
ROW = "code ar en comp fault cls sev flags diff causes own symptoms steps why related variants".split()
LEVEL = {"high": 0, "medium": 1, "low": 2}
SEV = {"immobilizer": 3, "crank_cam_corr": 3, "vvt": 2, "scr": 2, "hv_batt_temp": 2}            # these stop the car, they do not endanger it
NAME = {"other": "هذا النظام"}                          # wording used inside the explanations

HV_ONLY = {"hv_interlock": None, "hv_isolation": None, "hv_contactor": None, "hv_cells": "sensor_int", "hv_cooling": None,
           "hv_bms": "ecu", "inverter": "drv", "e_motor": "motor", "resolver": "sensor_int", "charger": None, "charge_plug": None, "dcdc": None}
HV_OK = {"ac_comp", "dct", "trans_pump", "eps", "alternator", "starter", "batt12", "coolant_pump", "turbo", "network"}
ENGINE_ONLY = {"compression": "stuck", "ocv": "stuck", **{k: None for k in
    "timing_chain phaser head_gasket plugs coils knock_real flywheel glow inj inj_code hp_pump misfire mixture oil_quality oil_pressure".split()}}
MIN_CAUSES, MAX_CAUSES, MAX_SYMPTOMS = 3, 8, 7


def filter_cause(cause, code, comp):
    cause = place(cause, comp)
    if cause in HV_ONLY and ALL[comp][1] != "hv" and comp not in HV_OK:
        cause = HV_ONLY[cause]
    if cause in ENGINE_ONLY and code[0] != "P":
        cause = ENGINE_ONLY[cause]
    return cause


def load_yaml(path):
    import yaml
    return yaml.load(open(path, encoding="utf-8"), Loader=getattr(yaml, "CSafeLoader", yaml.SafeLoader))


def load_obdex(src):
    paths = sorted(glob.glob(os.path.join(src, "data/generic/*.yaml")))
    assert paths, f"no OBDex files under {src}"
    with cf.ProcessPoolExecutor() as ex:
        parts = list(ex.map(load_yaml, paths))
    out = {}
    for part in parts:
        for rec in (part if isinstance(part, list) else part.get("codes") or list(part.values())[0]):
            out[str(rec["code"])] = rec
    return out


def load_makes(src, generic):
    """-> {family: {code: [titles]}} , {code: title} for standard codes that OBDex does not have"""
    db = sqlite3.connect(f"file:{os.path.join(src, 'data/dtc_codes.db')}?mode=ro", uri=True)
    fam_of = {m: f for f, ms in FAMILIES.items() for m in ms}
    table, extra_std = {f: collections.defaultdict(list) for f in FAMILIES}, {}
    for code, make, text, is_generic in db.execute("select code, manufacturer, description, is_generic from dtc_definitions where locale='en' order by code, manufacturer, description"):
        if not re.fullmatch(r"[PBCU][0-9A-F]{4}", code):
            continue
        text = " ".join(text.split())
        if is_generic:
            if code not in generic:
                extra_std.setdefault(code, text)
        elif code not in generic and make in fam_of and text not in table[fam_of[make]][code]:
            table[fam_of[make]][code].append(text)
    return table, extra_std


def expand(token):
    """P3011+18 -> [(P3011, 1), (P3012, 2) ...]"""
    code, _, more = token.partition("+")
    return [(code[0] + format(int(code[1:], 16 if re.search("[A-F]", code[1:]) else 10) + k,
                              "04X" if re.search("[A-F]", code[1:]) else "04d"), k + 1) for k in range(int(more or 0) + 1)]


def read_table(name):
    for line in open(os.path.join(HERE, name), encoding="utf-8"):
        line = line.strip()
        if line and line[0] != "#":
            yield [x.strip() for x in line.split("|")]


def load_curated():
    out = {}
    for codes, sev, why, check in read_table("kb/curated.txt"):
        for tok in codes.split():
            for code, _ in expand(tok):
                assert ("*", code) not in out, f"{code} twice in curated.txt"
                out[("*", code)] = (int(sev), why, check)
    for codes, sev, why, check in read_table("kb/curated_makes.txt"):
        fam, *toks = codes.split()
        assert fam in FAMILIES, fam
        for tok in toks:
            for code, _ in expand(tok):
                assert (fam, code) not in out, f"{fam} {code} twice in curated_makes.txt"
                out[(fam, code)] = (int(sev), why, check)
    return out


OUTPUT_DRIVER = re.compile(r"(?:injector|pump|output|control|heater|plug|lighting|module|fan|relay|solenoid|lamp|coil|motor|valve|circuit|bulb|indicator) driver\b(?!'?s? (?:side|door|seat))|^driver \d (?:input|line)|driver (?:circuit|error|fault|performance)", re.I)


def polish(code, ar, en=""):
    if code[:3] in ("P06", "P25") or code[:2] in ("P2", "U0", "U1"):
        if "مولّد النبضات" not in ar and "إنفرتر" not in ar:
            ar = re.sub(r"(ال)?مولّد(?!ة)", lambda m: "الدينمو" if m[1] else "دينمو", ar)
    ar = ar.replace("التحكم بالتحكم بالموضع", "التحكم بالموضع").replace("مكيف التكييف", "المكيف")
    if "السائق" in ar and OUTPUT_DRIVER.search(en):          # "driver" = the output stage inside the module, not a person
        ar = re.sub(r"وحدة تحكم الإضاءة (\w)\s*\(جهة السائق\)", r"وحدة تشغيل الإضاءة \1", ar)
        ar = re.sub(r"جهة السائق(?: (\d))?", lambda m: "دائرة التشغيل" + (f" {m[1]}" if m[1] else "") + " داخل الكمبيوتر", ar)
    return ar


# Entries that only report a state: borrowed causes would be nonsense here. (pattern on the English title, causes, symptoms)
INFO = [(re.compile(rx, re.I), causes, symptoms) for rx, causes, symptoms in [
    (r"readiness test|test(?:ing)? (?:not|cannot)", [("cleared", 0)], ["none", "ready_no"]),
    (r"^system pass|interactive codes|see manufacturer|not documented|\( open \)|engine intervention", [], []),
    (r"check dtc memory|mil request|requested mil|request signal active|transmission system problems|continuous codes|multi-?faults", [("follow", 0)], []),
    (r"battery disconnect", [("cleared", 0), ("low_volt", 1), ("conn", 1)], ["none"]),
    (r"during (?:the )?(?:self|koe)|self.?test range|during ko", [("usage", 0), ("conn", 1)], ["none"]),
    (r"snapshot data|transaxle not in drive", [("usage", 0)], ["none"]),
    (r"already programmed", [("coding", 0)], []),
]]
# for parts nobody can name, only faults that fit any electric part are offered
UNIVERSAL = set("conn open_wire harness ground fuse supply software ecu short_gnd short_pos low_volt prev_repair follow coding can".split())


class Tables:
    """Most frequent causes and symptoms per part and fault, learned from the reviewed generic codes."""

    def __init__(self):
        self.c = collections.defaultdict(collections.Counter)
        self.s = collections.defaultdict(collections.Counter)
        self.n = collections.Counter()
        self.seen = collections.defaultdict(collections.Counter)     # number of codes that name the symptom

    def keys(self, comp, fault):
        kind, group = ALL[comp][1], faults.GROUP.get(fault, "any")
        return [(comp, fault), (comp, group), (kind, fault), (kind, group), (comp,), (kind,), ("", fault), ("", group)]

    def add(self, comp, fault, causes, symptoms):
        for k in self.keys(comp, fault):
            self.n[k] += 1
            for c, lv in causes:
                self.c[k][c] += 3 - lv
            for i, s in enumerate(symptoms):
                self.s[k][s] += 3 if i == 0 else 2 if i == 1 else 1
                self.seen[k][s] += 1

    def _ranked(self, table, comp, fault, floor):
        seen = {}
        for k in self.keys(comp, fault):
            n = self.n[k]
            if n < 2 and k[0]:
                continue
            for item, w in table[k].most_common(14):
                if w / n >= floor and item not in seen:
                    seen[item] = w / n
            if len(seen) >= 5:
                break
        return seen

    def causes(self, code, comp, fault):
        out = {}
        for c, w in self._ranked(self.c, comp, fault, .45).items():
            c = filter_cause(c, code, comp)
            if c and c not in out:
                out[c] = w
        rows = sorted(out.items(), key=lambda kv: -kv[1])[:6]
        return [(c, 0 if i == 0 or w >= 2.2 else 1 if w >= 1 or i < 3 else 2) for i, (c, w) in enumerate(rows)]

    def symptoms(self, comp, fault):
        """What the part does to the car depends on the part more than on the kind of fault."""
        kind, group = ALL[comp][1], faults.GROUP.get(fault, "any")
        out = {}
        for k in [(comp, fault), (comp, group), (comp,)] + [(kind,)] * (self.n[(comp,)] < 3):
            n = self.n[k]
            if n < 3:
                continue
            for item, w in self.s[k].most_common():
                if item not in out and self.seen[k][item] >= max(2, .2 * n):
                    out[item] = w / n
            if len(out) >= 3:
                break
        return [s for s, _ in sorted(out.items(), key=lambda kv: -kv[1])][:5]


def prepare(item):
    """One reviewed standard code -> (code, record, English title, Arabic title, fault, part, causes, symptoms)"""
    code, rec = item
    en = " ".join(rec["title"]["en"].split())
    t = T.translate(en)
    fault = t.fault or "generic"
    comp = match(code, en, fault)
    causes, symptoms = {}, []
    for c in rec.get("common_causes") or []:
        for cid in map_cause(c["label"]["en"]):
            cid = filter_cause(cid, code, comp)
            if cid and cid not in causes:
                causes[cid] = LEVEL.get(c.get("likelihood"), 1)
    for s in rec.get("symptoms") or []:
        for sid in map_symptom(s["en"]):
            sid = place_symptom(sid, comp)
            if sid and sid not in symptoms:
                symptoms.append(sid)
    return code, rec, en, polish(code, t.ar, en), fault, comp, sorted(causes.items(), key=lambda kv: kv[1]), symptoms


# A communication code is as serious as the module that went silent.
NET_HIGH = re.compile(r"ecm|pcm|tcm|engine control|powertrain|transmission|gear shift|abs\b|anti-?lock|brake|steering|stability|dynamics|yaw|throttle|fuel|inject"
                      r"|restraint|airbag|air bag|occupant|side impact|battery|drive motor|inverter|hybrid|high voltage|contactor|dc/dc|clutch|immobili|coolant pump"
                      r"|cooling fan|thermal|ignition|glow|high speed can|flexray|propulsion|\bev\b|differential|transfer case|torque|starter", re.I)
NET_LOW = re.compile(r"seat|radio|audio|amplifier|speaker|display|entertain|navigat|phone|telematic|mirror|window|door|sun ?roof|roof|trunk|tailgate|liftgate|hood|wiper|washer|light"
                     r"|lamp|hvac|climate|air condition|a/c|tire|camera|image|park(?:ing)? assist|parking aid|remote|antenna|garage|compass|heater|running board|chime|clock|keypad|switch"
                     r"|rain|humidity|sensor cleaning|gateway [b-z]|rear (?:control|entertain)|voice|card reader|usb|media|digital|disc|cd ", re.I)


def severity(comp, fault, flags, en=""):
    sev = SEV.get(comp, ALL[comp][2])
    group = faults.GROUP.get(fault, "any")
    if comp == "network":
        sev = 3 if NET_HIGH.search(en) else 1 if NET_LOW.search(en) else 2
        return max(sev - (fault in ("invalid", "incompat")), 1)
    if fault in ("calib", "generic") and sev > 2:
        sev -= 1
    if flags and flags.get("limp_mode_possible") and ALL[comp][1] not in ("comfort", "lamp", "info"):
        sev = max(sev, 2)
    if group == "elec" and (sev == 4 or comp == "alt_fuel"):
        sev -= 1                                         # a wiring fault of the sensor, not the dangerous condition itself
    return sev


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--src", default=os.path.join(HERE, "../.sources"))
    ap.add_argument("--out", default=os.path.join(HERE, "../assets/db"))
    a = ap.parse_args()
    src = lambda *names: next(p for p in (os.path.join(a.src, n) for n in names) if os.path.isdir(p))
    generic = load_obdex(src("OBDex", "foerbsnavi_OBDex"))
    makes, extra_std = load_makes(src("dtc-database", "Wal33D_dtc-database"), generic)
    curated = load_curated()
    used_curated = set()
    cause_ids = [c[0] for c in CAUSES]
    sym_ids = [s[0] for s in SYMPTOMS]
    step_ids = list(checks.STEP)
    comp_ids = list(ALL)
    fault_ids = list(faults.FAULTS)
    problems, tables, stats = [], Tables(), collections.Counter()

    # ---- standard codes: own causes and symptoms
    prepared = {}
    with cf.ProcessPoolExecutor() as ex:
        for code, *item in ex.map(prepare, sorted(generic.items()), chunksize=200):
            prepared[code] = item
            if not item[2]:
                problems.append(f"no Arabic title: {code} {item[1]}")
            tables.add(item[4], item[3], item[5], item[6])

    whys, why_index = [], {}

    def why_ref(key):
        if key not in curated:
            return -1, None
        used_curated.add(key)
        sev, why, check = curated[key]
        pair = (why, check)
        if pair not in why_index:
            why_index[pair] = len(whys)
            whys.append(list(pair))
        return why_index[pair], sev

    def make_row(code, en, ar, fault, comp, causes, symptoms, flags, repair, related, key, variants=()):
        own = 1 if len(causes) >= MIN_CAUSES else 0
        info = next((x for x in INFO if x[0].search(en)), None) if not own else None
        if info:
            causes = causes or info[1]
            symptoms = symptoms or info[2] or ["none"]
        elif not own:
            have = dict(causes)
            for c, lv in tables.causes(code, comp, fault):
                if ALL[comp][1] != "info" or c in UNIVERSAL:
                    have.setdefault(c, max(lv, 1) if causes else lv)
            causes = sorted(have.items(), key=lambda kv: kv[1])
            stats["borrowed causes"] += 1
        if len(symptoms) < 2 and not info:
            symptoms = symptoms + [s for s in tables.symptoms(comp, fault) if s not in symptoms]
        why, sev = why_ref(key)
        sev = sev or severity(comp, fault, flags, en)
        bits = sum(b for b, name in ((1, "mil"), (2, "emissions_relevant"), (4, "drive_cycle_required"), (8, "limp_mode_possible")) if flags and flags.get(name)) + (16 if flags is not None else 0)
        diff = {"easy": 1, "medium": 2, "hard": 3, "shop_only": 4}.get((repair or {}).get("difficulty"), 0)
        if diff and (repair or {}).get("diy_possible"):
            diff += 10
        steps = checks.steps_for(comp, ALL[comp][1], faults.GROUP.get(fault, "any"))
        if not causes and not info:
            problems.append(f"no causes: {key} {en}")
        stats[f"severity {sev}"] += 1
        return [code, ar, en, comp_ids.index(comp), fault_ids.index(fault), faults.part_class(ALL[comp][1], en), sev, bits, diff,
                [cause_ids.index(c) * 3 + lv for c, lv in causes[:MAX_CAUSES]], own,
                [sym_ids.index(s) for s in symptoms[:MAX_SYMPTOMS]], [step_ids.index(s) for s in steps], why, related, list(variants)]

    rows = {"generic": []}
    for code, (rec, en, ar, fault, comp, causes, symptoms) in prepared.items():
        related = [str(c) for c in rec.get("related_codes") or [] if str(c) in generic and str(c) != code][:8]
        rows["generic"].append(make_row(code, en, ar, fault, comp, causes, symptoms, rec.get("flags") or {}, rec.get("repair"), related, ("*", code)))
    for code, en in sorted(extra_std.items()):
        t = T.translate(en)
        fault = t.fault or "generic"
        if not t.ar:
            problems.append(f"no Arabic title: {code} {en}")
        rows["generic"].append(make_row(code, en, polish(code, t.ar, en), fault, match(code, en, fault), [], [], None, None, [], ("*", code)))
        stats["standard codes from dtc-database"] += 1
    rows["generic"].sort(key=lambda r: r[0])

    # ---- make-specific codes
    hand = collections.defaultdict(list)
    for fam, tok, en, fault, comp, ar in read_table("extra_makes.txt"):
        replace, en = en.startswith("!"), en.lstrip("! ")
        assert fault in faults.FAULTS and comp in ALL and fam in FAMILIES, (fam, tok, fault, comp)
        for code, n in expand(tok):
            assert replace or code not in generic, f"{code} is a standard code"
            hand[(fam, code)].append((en.replace("{n}", str(n)), ar.replace("{n}", str(n)), fault, comp, replace))
    for fam, table in makes.items():
        out = {}
        for code in sorted(set(table) | {c for f, c in hand if f == fam}):
            entries = []
            for en, ar, fault, comp, _ in hand.get((fam, code), []):
                entries.append((en, ar, fault, comp))
            if not any(h[4] for h in hand.get((fam, code), [])):
                titles = [(en, T.translate(en)) for en in sorted(table.get(code, []), key=len)]
                titles = [x for x in titles if x[1].ar] or titles
                for en, t in titles:
                    if not t.ar:
                        problems.append(f"no Arabic title: {fam} {code} {en}")
                    ar = polish(code, t.ar, en)
                    if all(ar != e[1] for e in entries):
                        fault = t.fault or "generic"
                        entries.append((en, ar, fault, match(code, en, fault)))
            en, ar, fault, comp = entries[0]
            # other wordings of the same code matter only when they name another part
            variants = [[v[1], v[0]] for v in entries[1:] if v[3] != comp][:3]
            out[code] = make_row(code, en, ar, fault, comp, [], [], None, None, [], (fam, code), variants)
            stats["make codes with variants"] += bool(variants)
        rows[fam.lower()] = list(out.values())

    for key in curated:
        if key not in used_curated:
            problems.append(f"hand-written explanation for a code that does not exist: {key}")

    # ---- write
    os.makedirs(a.out, exist_ok=True)
    for f in glob.glob(os.path.join(a.out, "**/*.json"), recursive=True):
        os.remove(f)
    os.makedirs(os.path.join(a.out, "en"), exist_ok=True)

    def dump(name, obj):
        with open(os.path.join(a.out, name), "w", encoding="utf-8") as fh:
            json.dump(obj, fh, ensure_ascii=False, separators=(",", ":"))

    shards = collections.defaultdict(dict)
    for code, rec in generic.items():
        shards[code[:3]][code] = " ".join((rec.get("description") or {}).get("en", "").split())
    for k, v in shards.items():
        dump(f"en/{k}.json", v)
    for name, rs in rows.items():
        dump(f"codes_{name}.json", rs)
    counts = {name: len(rs) for name, rs in rows.items()}
    all_codes = {r[0] for rs in rows.values() for r in rs}
    dump("kb.json", {
        "version": VERSION, "row": ROW, "counts": counts, "uniqueCodes": len(all_codes),
        "comps": [[c[0], c[1], c[4], NAME.get(c[0], c[4]), c[5]] for c in (ALL[i] for i in comp_ids)],
        "faults": [[f, *faults.FAULTS[f]] for f in fault_ids],
        "causes": [[c[1], c[2]] for c in CAUSES], "symptoms": [s[1] for s in SYMPTOMS],
        "steps": [checks.STEP[s] for s in step_ids], "typical": {comp_ids.index(k): v for k, v in checks.TYPICAL.items() if k in ALL},
        "whys": whys,
        "families": {f.lower(): FAMILY_AR[f] for f in FAMILIES},
        "makes": [[i, ar, en, (fam or "").lower(), g] for i, ar, en, fam, g in MAKES], "popular": POPULAR, "groups": GROUPS,
    })
    total = sum(len(rs) for rs in rows.values())
    print("codes per table:", counts)
    print("rows", total, "| unique codes", len(all_codes), "| hand-written", len(used_curated), "| texts", len(whys))
    print(dict(stats))
    print(f"{len(problems)} problems")
    for p in problems[:60]:
        print("  -", p)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
