"""Maps the English cause and symptom wordings of the source data to the canonical Arabic ones."""
import re
from kb.causes import CAUSES
from kb.symptoms import SYMPTOMS

CAUSE = {c[0]: c for c in CAUSES}
SYMPTOM = {s[0]: s for s in SYMPTOMS}
_c = [(c[0], re.compile(rf"(?<![a-z])(?:{c[3]})", re.I)) for c in CAUSES]
_s = [(s[0], re.compile(rf"(?<![a-z])(?:{s[2]})", re.I)) for s in SYMPTOMS]

# A wording that speaks about a wire, a plug or a short to ground / supply is an electrical fault,
# even when it also names the part the wire belongs to.
_ELEC = re.compile(
    r"\b(?:wires?|wiring|harness|connectors?|terminals?|pins?|leads?|splice|fusible)\b|plug connection"
    r"|(?:signal|control|supply|reference|ground|sensor|data|trigger|feed) (?:line|circuit)"
    r"|short\w* (?:circuit )?to (?:the |a |an |its )?(?:ground|battery|positive|voltage|suppl|5|power|plus|12|reference|sensor supply)"
    r"|contact resistance|ground (?:connection|point|strap|cable)", re.I)
_NOT_ELEC = re.compile(
    r"vacuum|(?:fuel|brake|oil|return|injector|refrigerant|coolant|air) line|pilot|charg(?:e|ing) (?:port|inlet|cable|plug|connector|station|socket)"
    r"|\bseats?\b|clock ?spring|spiral|high-voltage|\bhv\b|orange|(?:shift|selector|brake|charging|parking brake) cable|internal|winding|lead frame"
    r"|leads? to (?!the)|software|programm|steering wheel", re.I)
_ELEC_IDS = ("vref", "short_gnd", "short_pos", "emi", "low_volt", "fuse", "conn", "ground", "open_wire", "supply", "harness")
_e = [(i, rx) for want in _ELEC_IDS for i, rx in _c if i == want]
# very general entries: only used when the same label gives nothing better
_WEAK_C = {"harness", "ecu", "sensor_any", "stuck", "motor", "supply"}
_WEAK_S = {"lamp", "func", "none", "body"}
# "tone wheel damaged or dirty": the second half says nothing on its own
_BARE = re.compile(r"(?:(?:is|are|partly|partially|very|too|badly|just|slightly|heavily|not|now|has|with|even|both|come|came|gone)\s+)*"
                   r"(?:dirty|worn|broken|damaged|faulty|defective|failed|loose|corroded|sticking|stuck|clogged|blocked|cracked|kinked|leaking|leaky|off|bent"
                   r"|seized|jammed|contaminated|aged|old|wet|weak|slow|sluggish|burnt|burned|chafed|pinched|restricted|torn|porous|swollen|open|shorted|disconnected"
                   r"|missing|wrong|misaligned|incorrect|stiff|frozen|mechanical)(?:\s+(?:out|off|through|up|internally|closed|open|itself))?", re.I)
_split = re.compile(r"\s*(?:,|;|/(?!c\b|t\b|d\b)| or | and |–| - |:)\s*", re.I)


def _find(table, text):
    for i, rx in table:
        if rx.search(text):
            return i
    return None


def _find_cause(text):
    if _ELEC.search(text) and not _NOT_ELEC.search(text):
        i = _find(_e, text)
        if i:
            return i
    return _find(_c, text)


def _map(find, weak, label, limit):
    out = []
    for part in _split.split(label):
        i = find(part) if len(part) > 2 and not _BARE.fullmatch(part.strip()) else None
        if i and i not in out:
            out.append(i)
    if not out:
        i = find(label)
        return [i] if i else []
    strong = [i for i in out if i not in weak]
    return (strong or out)[:limit]


def map_cause(label):
    label = re.sub(r"\([^)]*\)", " ", label)
    return _map(_find_cause, _WEAK_C, label, 2)


def map_symptom(label):
    if label.lower().startswith("safety note"):
        return []
    label = re.sub(r"\([^)]*\)", " ", label)
    return [i for i in _map(lambda t: _find(_s, t), _WEAK_S, label, 3) if SYMPTOM[i][1]]
