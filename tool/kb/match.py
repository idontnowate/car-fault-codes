"""Finds which part (components.py / components_body.py) a trouble code is about."""
import re, sys, os
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from ar_titles import normalize
from kb.components import COMPONENTS
from kb.components_body import BODY, NETWORK, OTHER

ALL = {c[0]: c for c in COMPONENTS + BODY + [NETWORK, OTHER]}
_rx = {c[0]: re.compile(rf"(?<![a-z])(?:{c[3]})", re.I) for c in COMPONENTS + BODY}
ids = lambda table: [c[0] for c in table]
AIRBAG = [c[0] for c in COMPONENTS if c[1] == "airbag"]
_c = ids(COMPONENTS)
CHASSIS = _c[_c.index("wheel_speed"):_c.index("vss")]
_b = ids(BODY)
BODY_FIRST = _b[_b.index("blower"):_b.index("g_temp")]
ORDER = {
    "P": _c + _b,
    "U": _c + _b,
    "C": CHASSIS + [i for i in _c if i not in CHASSIS] + _b,
    "B": AIRBAG + BODY_FIRST + [i for i in _b if i not in BODY_FIRST and not i.startswith("g_")] + [i for i in _c if i not in AIRBAG]
         + [i for i in _b if i.startswith("g_")],
}
# decided before the general patterns
PRE = [(re.compile(rx, re.I), i) for rx, i in [
    (r"throttle/pedal position sensor/switch (?:[def]\b|[def]/[def])", "app"),
    (r"requested mil", "mil"),
    (r"(?:control unit|module|ecm|ecu|pcm) locked", "immobilizer"),
    (r"memory (?:set|off|#?\d) (?:switch|output)", "seat"),
    (r"reverse engagement|neutral/drive fault", "trans"),
    (r"digital trs", "range_switch"),
    (r"gyroscope", "yaw"),
    (r"satellite communication", "crash_sensor"),
    (r"synchronization fault", "crank_cam_corr"),
    (r"fuel restriction", "rail_press"),
    (r"seat.*(?:heat|vent)|heated seat", "seat_heat"),
    (r"\bgps\b", "display"),
    (r"column (?:tilt|reach)|steering column", "column"),
    (r"(?:air/fuel ratio|a/f) sensor.*heat", "o2_heater"),
    (r"air/fuel ratio sensor|a/f sensor", "o2"),
    (r"insufficient coolant temp|coolant temperature.*closed loop", "thermostat"),
    (r"fuel system leak|fuel leak", "rail_press"),
    (r"too (?:rich|lean)|system (?:rich|lean)|rich (?:limit|mixture)|lean (?:limit|mixture)", "mixture"),
    (r"clutch interlock|clutch.*safety", "clutch_sw"),
    (r"tumble", "intake_flap"),
    (r"module.*internal temp|internal (?:control )?module temp|(?:ecu|ecm|pcm|tcm|module) temperature", "ecu_temp"),
    (r"(?:in-?vehicle|in-?car|internal|external|interior|outside) (?:air )?temp|air temperature (?:internal|external)", "cabin_temp"),
    (r"(?:inlet|intake) air temp", "iat"),
    (r"etcs|ects|electronic throttle", "throttle"),
    (r"ignition [12] (?:power|voltage|signal)|ignition cylinder", "main_relay"),
    (r"control module (?:input power|ground|power)|(?:module|ecu|ecm|pcm) (?:system )?voltage", "batt12"),
    (r"transmission fluid thermostat", "tft"),
    (r"autolamp", "headlamp"),
    (r"illuminated entry|accessory delay|parklamp", "int_light"),
    (r"sounder", "horn"),
    (r"engine sound", "audio"),
    (r"stuck in|gears? engaged|neutral drive|not in p or n|winter mode|intermediate shaft selection", "trans"),
    (r"ignitor|igniter", "coil"),
    (r"dc/ac converter", "hybrid_sys"),
    (r"\bevr\b", "egr"),
    (r"\bipr\b", "icp"),
    (r"\btp\b", "tps"),
    (r"intake air volume|\baai\b", "maf"),
    (r"air bypass", "idle"),
    (r"load (?:calculation|control)", "maf"),
    (r"battery pack coolant pump", "hv_batt_cool"),
    (r"coolant pump", "coolant_pump"),
    (r"air system pump", "sec_air"),
    (r"transmission fluid pump(?!.*module)", "trans_pump"),
    (r"(?:drive motor|generator).*overspeed", "motor_pos"),
    (r"(?:turbo|super)charger.*overspeed", "turbo"),
    (r"overspeed|maximum engine speed", "ckp"),
    (r"ion current", "ignition"),
    (r"fluid reservoir level", "driver_assist"),
    (r"stop[-/ ]start|start[-/ ]stop", "starter"),
    (r"power input signal", "main_relay"),
    (r"fuel presence", "fuel_comp"),
    (r"regeneration torque", "drive_motor"),
    (r"\bnvm\b|snapshot", "ecu_mem"),
    (r"vehicle identification", "coding"),
    (r"misfire", "misfire"),
    (r"communication bus|can bus|data bus|can link|can communication|j1850|\bccd\b|flexray|lin bus|serial (?:data|communicati)|data (?:output )?link|\bscp\b|ethernet|\bupb\b", "network"),
    (r"alternative fuel", "alt_fuel"),
    (r"voltage stabilization", "batt12"),
    (r"(?:a/c|air condition\w*)(?!.*(?:temp|pressure)).*(?:clutch|compressor|relay|phase)|a/c compressor", "ac_comp"),
    (r"evaporator", "evap_temp"),
    (r"(?:ambient|outside)(?: air)? temp", "cabin_temp"),
    (r"fuel trim", "mixture"),
    (r"secondary air", "sec_air"),
    (r"axle ratio", "coding"),
    (r"sensor cleaning|camera washer|a/v sensor", "driver_assist"),
    (r"clutch pedal|clutch (?:start|switch)", "clutch_sw"),
    (r"clutch [ab] motor|shift motor", "dct"),
    (r"^driver \d", "ecu_out"),
    (r"intake air (?:temperature|temp).*(?:ambient)", "iat"),
]]
STRIP = re.compile(r"(?:open|grounded|circuit)?\s?(?:open |/)?short(?:ed)? (?:to )?(?:battery|ground|b\+|vbatt)|(?:intermittent )?(?:high|low) voltage(?: input)?$|battery short", re.I)


def match(code: str, title_en: str, fault: str) -> str:
    if fault in ("lost", "bus") or (code[0] == "U" and fault in ("invalid", "incompat")):
        return "network"
    if re.match(r"U35[4-7]", code):
        return "fuel_cell"
    t = STRIP.sub(" ", normalize(title_en))
    for rx, i in PRE:
        if rx.search(t):
            return i
    for i in ORDER[code[0]]:
        if _rx[i].search(t):
            return i
    return "other"
