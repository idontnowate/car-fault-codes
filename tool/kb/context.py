"""Keeps a cause only where it makes sense.

The source texts are short ("clogged filter", "regulator faulty", "valve sticking"), so the same words mean a fuel
part on a fuel code and a gearbox part on a gearbox code. `place` turns the first guess of kb.mapping into the
cause that fits the part the code is about, or drops it.
"""
from kb.match import ALL

KIND = {i: t[1] for i, t in ALL.items()}


def kinds(*names):
    return {i for i, k in KIND.items() if k in names}


HV = kinds("hv")
AIRBAG = kinds("airbag") | {"seat", "seat_heat"}
SPEED = kinds("speed")
TRANS = set("gear_ratio dct cvt trans trans_press tft tcc shift_sol press_sol trans_level trans_pump input_speed output_speed shift_lock range_switch".split())
BRAKE = set("brake_press brakes abs abs_valve abs_pump stability brake_fluid park_brake".split())
FUEL = set("fuel_reg rail_press rail_sensor inj_pump fuel_pump icp mixture misfire injector fuel_temp fuel_cut idle o2 o2_down catalyst "
           "fuel_comp water_fuel fuel_level compression knock evap purge evap_leak evap_pressure fuel_heater other".split())
SCR = set("scr scr_level nox_sensor".split())
EVAP = set("evap evap_leak purge evap_pressure".split())
AIR = set("maf boost_sensor map baro throttle humidity air_filter intake_flap diesel_flap turbo turbo_sens intake_leak iat cac_temp".split())
COOL = set("coolant_pump hv_batt_cool coolant_valve ect overheat thermostat fan coolant_level".split())
STARTING = set("starter network ignition immobilizer batt12 main_relay keyless".split())
KEY = set("immobilizer keyless door_lock alarm network ignition main_relay g_module coding starter".split())
KEEP = "="


def _r(*pairs, default=KEEP):
    return pairs, default


# cause: (set of parts, cause to use there), ... ; default = everywhere else ("=" keeps it, None drops it)
RULES = {
    "fuel_reg": _r((TRANS, "valve_body"), ({"alternator", "batt12"}, "alternator"), (SCR, "scr_pump"), (BRAKE, "abs_unit"),
                   ({"oil_pressure", "oil"}, "oil_pressure"), ({"window"}, "motor"), ({"alt_fuel"}, "gas_sys"),
                   ({"turbo", "wastegate", "boost_sensor", "turbo_sens"}, "turbo"), ({"vvt", "cyl_deact"}, "ocv"), (FUEL, KEEP), default="ecu"),
    "scr_pump": _r((SCR | {"o2_down", "mil"}, KEEP), ({"injector", "mixture", "fuel_reg", "rail_press", "inj_pump"}, "fuel_reg"), default="motor"),
    "dp_hose": _r((TRANS, "valve_body"), (BRAKE, "brake_fluid"), (HV | COOL, "coolant_low"), (SCR, "obstruct"),
                  (set("dpf_sensor dpf exh_flap boost_sensor turbo_sens map baro evap_pressure egr rail_sensor".split()), KEEP), default="hose"),
    "hose": _r((TRANS, "valve_body"), (BRAKE, "brake_fluid"), (HV | COOL, "coolant_low")),
    "motor": _r(({"network"}, "ecu"), (SCR, "scr_pump"), (set("gear_ratio trans_press press_sol shift_sol ckp cmp ect mixture misfire compression".split()), None)),
    "obstruct": _r(({"trans_press", "press_sol", "shift_sol", "gear_ratio"}, "valve_body"), (SPEED, "tone_ring")),
    "atf": _r((BRAKE | {"yaw"}, "brake_fluid"), ({"eps", "steer_angle"}, "ps_fluid"), (SCR, "def"), ({"driver_assist", "wiper"}, "washer"),
              (TRANS | {"transfer", "ecu_temp", "vss", "g_speed"}, KEEP), (HV | COOL, "coolant_low"), default=None),
    "valve_body": _r((BRAKE | {"yaw", "wheel_speed"}, "abs_unit"), ({"vvt", "cyl_deact"}, "ocv"), ({"alt_fuel"}, "gas_sys"),
                     (TRANS | {"transfer", "ecu_temp", "network"}, KEEP), default="stuck"),
    "runner": _r((set("intake_flap mixture map maf idle o2".split()), KEEP), ({"throttle", "diesel_flap"}, "throttle_dirty"),
                 (set("egr_cooler egr egr_temp".split()), "egr"), (set("turbo turbo_sens wastegate boost_sensor".split()), "turbo"), default="stuck"),
    "alternator": _r((set("motor_phase motor_pos inverter hybrid_gen drive_motor".split()), "e_motor")),
    "coolant_low": _r((BRAKE, "brake_fluid"), (SCR, "def"), ({"network"}, "ecu")),
    "compression": _r((TRANS, "clutch_pack"), (BRAKE | HV | {"network"}, None), ({"sec_air"}, "sec_air"), (SPEED, "tone_ring"), ({"batt12"}, "conn")),
    "clockspring": _r((AIRBAG | TRANS | set("cruise steer_angle horn audio network eps column".split()), KEEP), default=None),
    "drive_belt": _r((AIRBAG, "belt_buckle"), (TRANS, "cvt_belt"), ({"crank_cam_corr", "cmp", "vvt", "ckp"}, "timing_chain"),
                     ({"park_brake", "window", "seat", "trunk", "sliding"}, "motor")),
    "susp": _r((set("air_susp yaw g_pos stability headlamp steer_angle wheel_speed network g_speed eps abs abs_pump".split()), KEEP), default="sensor_int"),
    "sec_air": _r((BRAKE, "vac_hose"), (EVAP, "vent_valve"), ({"alt_fuel"}, "gas_sys"), ({"rail_press", "fuel_cut", "fuel_pump", "fuel_reg"}, "fuel_pump"),
                  (set("sec_air mixture o2 o2_down catalyst".split()), KEEP), default="stuck"),
    "trans_pump": _r((COOL, "water_pump"), ({"oil_pressure", "oil", "icp"}, "oil_pressure"), (BRAKE, "abs_unit")),
    "water_pump": _r(({"turbo", "trans_pump"}, "motor")),
    "pedal": _r((BRAKE | {"brake_sw"}, "brake_switch"), (TRANS | {"clutch_sw"}, "clutch_ped"),
                (set("app tps throttle cruise torque idle network".split()), KEEP), default=None),
    "gear_mech": _r(({"transfer"}, "transfer"), ({"network"}, "ecu"), (SCR | HV, "e_motor")),
    "brake_wear": _r((HV | COOL | {"trans_pump", "turbo", "alternator"}, "motor"), (TRANS, None), ({"rain"}, "sensor_mount")),
    "fuel_filter": _r((TRANS, "atf"), (AIR, "air_filter"), (HV, "hv_cooling"), (SCR, "obstruct"), (FUEL | {"alt_fuel", "cabin_temp"}, KEEP), default="obstruct"),
    "seat_plug": _r((kinds("airbag"), KEEP), ({"compression", "glow", "egr"}, "compression"), default="harness"),
    "plugs": _r(({"glow"}, "glow"), ({"injector", "mixture", "o2", "catalyst", "misfire", "ignition", "coil", "knock", "idle", "compression"}, KEEP), default=None),
    "coils": _r((set("coil ignition misfire idle ckp torque catalyst".split()), KEEP), default="part_coil"),
    "starter": _r((HV, "e_motor"), (STARTING, KEEP), default="low_volt"),
    "bearing": _r((set("wheel_speed abs stability vss yaw".split()), KEEP), ({"display", "network", "audio"}, "ecu"),
                  ({"vvt", "cmp", "oil_pressure"}, "oil_quality"), default="motor"),
    "speed_sensor": _r((set("turbo_sens turbo fan coolant_pump hv_batt_cool hybrid_gen tft intake_leak".split()), "sensor_int"),
                       (set("injector mixture ckp inj_pump misfire".split()), "crank_cam"), ({"wheel_speed", "abs", "stability"}, "wheel_speed")),
    "switch": _r(({"hv_cell", "hv_batt"}, "hv_bms"), ({"vvt", "cyl_deact"}, "oil_pressure"), ({"network"}, "ecu")),
    "hv_cells": _r(({"network"}, "ecu"), ({"batt12"}, "low_volt"), (HV | {"ac_comp"}, KEEP), default="sensor_int"),
    "fuel_float": _r((set("fuel_level alt_fuel evap_leak evap_pressure fuel_temp fuel_comp fuel_door".split()), KEEP), ({"network", "torque", "headlamp", "mil"}, None),
                     default="sensor_int"),
    "abs_unit": _r((TRANS, "valve_body"), (BRAKE | set("wheel_speed yaw eps steer_angle brake_sw rough_road vss network tpms coding g_sol g_press".split()), KEEP), default="ecu"),
    "purge": _r((SCR, "obstruct"), ({"network"}, None)),
    "cat": _r((HV, "dcdc"), ({"tcc"}, "converter"), ({"network", "injector"}, None)),
    "dpf": _r((HV | {"ac_comp"}, None)),
    "egr": _r(({"blend", "hvac", "blower"}, "blend"), (HV | {"network"}, None)),
    "pcv": _r(({"transfer"}, "obstruct"), ({"network"}, None)),
    "key": _r((KEY, KEEP), default=None),
    "glow": _r((set("glow compression".split()), KEEP), (SCR | {"fuel_heater", "o2", "o2_heater", "cabin_temp", "coolant_valve"}, "heater_el"), default=None),
    "steer_cal": _r((set("steer_angle eps yaw stability abs abs_pump network cruise coding driver_assist brake_press".split()), KEEP), default="relearn"),
    "transfer": _r((set("transfer network g_switch g_speed range_switch vss trans".split()), KEEP), default=None),
    "ac_comp": _r(({"air_susp"}, "susp"), (set("turbo boost_sensor turbo_sens".split()), "turbo"), ({"scr", "purge", "driver_assist", "park_brake"}, "motor")),
    "hv_contactor": _r((set("starter turbo ac_comp ac_press batt12 main_relay".split()), "fuse")),
    "part_coil": _r(({"coil", "ignition", "misfire"}, "coils")),
    "crank_cam": _r((HV, "resolver")),
    "inj": _r((SCR, "scr_pump"), ({"g_sensor", "egt", "dpf", "catalyst", "o2_down"}, KEEP)),
    "air_filter": _r((HV, "hv_cooling")),
    "vent_valve": _r((EVAP | {"fuel_door", "network"}, KEEP), default=None),
    "blend": _r((HV | SCR, None)),
    "inj_code": _r(({"network"}, "coding")),
    "vac_leak": _r((HV | {"network"}, None)),
    "timing_chain": _r((HV | {"alternator", "charge_port"}, None)),
    "converter": _r((HV, "dcdc")),
    "clutch_pack": _r((BRAKE | {"coolant_pump", "coolant_valve", "turbo", "exh_flap", "sec_air", "ignition"}, "motor"), ({"ac_comp"}, "ac_comp")),
    "radiator": _r(({"network"}, None)),
    "fan_fault": _r(({"turbo", "ckp"}, "hot")),
    "occupant": _r((AIRBAG | {"network"}, KEEP), default=None),
    "relearn": _r(({"network"}, "coding")),
}


DRIVE = TRANS | {"transfer", "network", "brake_sw", "clutch_sw", "ecu_mem", "torque", "vref", "batt12", "g_switch", "mount", "g_speed", "vss"}
ENGINE_NOISE = set("compression injector inj_pump vvt ignition cyl_deact knock glow egr iat fuel_reg network ckp mixture turbo rail_press cac_temp misfire coil "
                   "cmp crank_cam_corr intake_flap oil oil_pressure o2 throttle fuel_temp ect maf rail_sensor icp egt turbo_sens pcv".split())
SYMPTOM_RULES = {
    "tcc": _r((HV | {"batt12", "main_relay"}, "batt_drain"), ({"cyl_deact"}, "jerk"), (DRIVE, KEEP), default=None),
    "boost": _r(({"motor_phase", "ignition", "inverter", "alternator"}, "ev_power"),
                (set("turbo turbo_sens boost_sensor wastegate map baro maf exh_flap network cac_temp intake_leak throttle tps egr diesel_flap vvt".split()), KEEP), default=None),
    "dpf_full": _r((HV | BRAKE | {"brake_sw", "ignition", "vref", "dct", "alternator", "torque"}, "regen"), ({"mixture"}, "smoke_b")),
    "gear_fixed": _r((DRIVE | HV, KEEP), default="func"),
    "gear_none": _r((DRIVE | HV | {"starter", "shift_lock", "ignition"}, KEEP), ({"cruise", "evap"}, "cruise"), default="func"),
    "gear_harsh": _r(({"turbo"}, "power"), ({"cyl_deact"}, "jerk")),
    "batt_drain": _r(({"water_fuel"}, "lamp"), ({"glow"}, None)),
    "ac": _r(({"pcv", "fuel_cell", "air_susp"}, None)),
    "knock": _r((ENGINE_NOISE, KEEP), default="noise"),
    "rough": _r((HV, "ev_power")),
    "brake_bad": _r(({"exh_flap"}, None)),
    "idle_hi": _r(({"park_brake"}, "noauto")),
    "fan_on": _r(({"exh_flap"}, None)),
    "ev_power": _r(({"alt_fuel"}, "gas_mode")),
    "noready": _r((SCR | {"o2_down", "o2", "o2_heater", "catalyst", "evap", "purge"}, "ready_no")),
    "nostart": _r(({"obc", "charge_port"}, "nocharge"), ({"ac_comp"}, None)),
    "smell_e": _r((TRANS | BRAKE | {"fan", "glow", "batt12", "coolant_valve", "transfer"}, "smell_burn"), ({"blend"}, None)),
    "temp_g": _r(({"cabin_temp"}, "temp_out"), (HV | {"charge_port"}, None)),
    "awd_off": _r((HV, "hyb_lamp")),
    "srs_off": _r((AIRBAG | {"network"}, KEEP), default=None),
    "coldstart": _r((HV, None)),
    "steer_heavy": _r(({"wheel_speed"}, "comes")),
    "hot": _r(({"cluster"}, "lamp"), (HV, "cool_msg")),
}


def place(cause, comp, rules=RULES):
    for _ in range(3):                     # a replacement may itself need placing
        pairs, default = rules.get(cause, ((), KEEP))
        new = next((to for where, to in pairs if comp in where), default)
        if new == KEEP or new == cause:
            return cause
        if new is None:
            return None
        cause = new
    return cause


def place_symptom(symptom, comp):
    return place(symptom, comp, SYMPTOM_RULES)
