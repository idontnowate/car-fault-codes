"""Car makes shown in the app.  (id, Arabic name, English name, code family or None, group in the picker)

A family is a set of makes that share one code table in the open data.
None = the data has no make-specific table: the app shows the standard codes only, and says so.
"""
FAMILIES = {
    "TOYOTA": ["TOYOTA", "LEXUS"], "NISSAN": ["NISSAN", "INFINITI"], "HYUNDAI": ["KIA"],
    "GM": ["GM", "CHEVY", "GMC", "CADILLAC", "BUICK", "PONTIAC", "OLDSMOBILE", "SATURN"],
    "FORD": ["FORD", "LINCOLN", "MERCURY"], "CHRYSLER": ["CHRYSLER", "DODGE", "JEEP", "PLYMOUTH"],
    "VOLKSWAGEN": ["VOLKSWAGEN"], "BMW": ["BMW"], "MERCEDES": ["MERCEDES"], "HONDA": ["HONDA", "ACURA"],
    "MITSUBISHI": ["MITSUBISHI"], "MAZDA": ["MAZDA"], "SUBARU": ["SUBARU"], "SUZUKI": ["SUZUKI"],
    "JAGUAR": ["JAGUAR"], "GEO": ["GEO"], "OTHER": ["OTHER"],
}
FAMILY_AR = {
    "TOYOTA": "تويوتا / لكزس", "NISSAN": "نيسان / إنفينيتي", "HYUNDAI": "هيونداي / كيا / جينيسيس",
    "GM": "جنرال موتورز (شوفروليه، GMC، كاديلاك...)", "FORD": "فورد / لينكولن / ميركوري",
    "CHRYSLER": "كرايسلر / دودج / جيب / رام", "VOLKSWAGEN": "مجموعة فولكس واگن (أودي، سكودا، سيات)",
    "BMW": "بي إم دبليو / ميني", "MERCEDES": "مرسيدس", "HONDA": "هوندا / أكورا", "MITSUBISHI": "ميتسوبيشي",
    "MAZDA": "مازدا", "SUBARU": "سوبارو", "SUZUKI": "سوزوكي", "JAGUAR": "جاگوار", "GEO": "جيو (Geo)",
    "OTHER": "ماركة غير محددة بالمصدر",
}
MAKES = [
    # asia
    ("toyota", "تويوتا", "Toyota", "TOYOTA", "asia"), ("lexus", "لكزس", "Lexus", "TOYOTA", "asia"),
    ("hyundai", "هيونداي", "Hyundai", "HYUNDAI", "asia"), ("kia", "كيا", "Kia", "HYUNDAI", "asia"),
    ("genesis", "جينيسيس", "Genesis", "HYUNDAI", "asia"), ("nissan", "نيسان", "Nissan", "NISSAN", "asia"),
    ("infiniti", "إنفينيتي", "Infiniti", "NISSAN", "asia"), ("honda", "هوندا", "Honda", "HONDA", "asia"),
    ("acura", "أكورا", "Acura", "HONDA", "asia"), ("mitsubishi", "ميتسوبيشي", "Mitsubishi", "MITSUBISHI", "asia"),
    ("mazda", "مازدا", "Mazda", "MAZDA", "asia"), ("suzuki", "سوزوكي", "Suzuki", "SUZUKI", "asia"),
    ("subaru", "سوبارو", "Subaru", "SUBARU", "asia"), ("isuzu", "إيسوزو", "Isuzu", None, "asia"),
    ("daihatsu", "دايهاتسو", "Daihatsu", None, "asia"), ("daewoo", "دايو", "Daewoo", None, "asia"),
    ("ssangyong", "سانگ يونگ", "SsangYong", None, "asia"),
    # usa
    ("chevrolet", "شوفروليه", "Chevrolet", "GM", "usa"), ("gmc", "جي إم سي", "GMC", "GM", "usa"),
    ("cadillac", "كاديلاك", "Cadillac", "GM", "usa"), ("buick", "بيوك", "Buick", "GM", "usa"),
    ("pontiac", "بونتياك", "Pontiac", "GM", "usa"), ("hummer", "همر", "Hummer", "GM", "usa"),
    ("ford", "فورد", "Ford", "FORD", "usa"), ("lincoln", "لينكولن", "Lincoln", "FORD", "usa"),
    ("mercury", "ميركوري", "Mercury", "FORD", "usa"), ("dodge", "دودج", "Dodge", "CHRYSLER", "usa"),
    ("chrysler", "كرايسلر", "Chrysler", "CHRYSLER", "usa"), ("jeep", "جيب", "Jeep", "CHRYSLER", "usa"),
    ("ram", "رام", "RAM", "CHRYSLER", "usa"), ("tesla", "تسلا", "Tesla", None, "usa"),
    # europe
    ("mercedes", "مرسيدس", "Mercedes-Benz", "MERCEDES", "europe"), ("bmw", "بي إم دبليو", "BMW", "BMW", "europe"),
    ("mini", "ميني", "MINI", "BMW", "europe"), ("volkswagen", "فولكس واگن", "Volkswagen", "VOLKSWAGEN", "europe"),
    ("audi", "أودي", "Audi", "VOLKSWAGEN", "europe"), ("skoda", "سكودا", "Skoda", "VOLKSWAGEN", "europe"),
    ("seat", "سيات", "SEAT", "VOLKSWAGEN", "europe"), ("porsche", "بورش", "Porsche", None, "europe"),
    ("peugeot", "بيجو", "Peugeot", None, "europe"), ("citroen", "سيتروين", "Citroën", None, "europe"),
    ("renault", "رينو", "Renault", None, "europe"), ("opel", "أوبل", "Opel", None, "europe"),
    ("fiat", "فيات", "Fiat", None, "europe"), ("volvo", "فولفو", "Volvo", None, "europe"),
    ("landrover", "لاند روفر", "Land Rover", None, "europe"), ("jaguar", "جاگوار", "Jaguar", "JAGUAR", "europe"),
    ("lada", "لادا", "Lada", None, "europe"),
    # china
    ("chery", "شيري", "Chery", None, "china"), ("geely", "جيلي", "Geely", None, "china"), ("mg", "إم جي", "MG", None, "china"),
    ("haval", "هافال / گريت وول", "Haval / GWM", None, "china"), ("changan", "شانجان", "Changan", None, "china"),
    ("jetour", "جيتور", "Jetour", None, "china"), ("jac", "جاك", "JAC", None, "china"), ("byd", "بي واي دي", "BYD", None, "china"),
    ("gac", "جي أي سي", "GAC", None, "china"), ("dongfeng", "دونگ فنگ", "Dongfeng", None, "china"),
    ("baic", "بايك", "BAIC", None, "china"), ("exeed", "إكسيد", "Exeed", None, "china"), ("hongqi", "هونشي", "Hongqi", None, "china"),
    ("faw", "فاو", "FAW", None, "china"),
    # iran
    ("saipa", "سايبا", "SAIPA", None, "iran"), ("ikco", "إيران خودرو (سمند / بيجو بارس)", "Iran Khodro", None, "iran"),
]
POPULAR = ["toyota", "hyundai", "kia", "nissan", "chevrolet", "ford", "dodge", "mercedes", "bmw", "volkswagen", "mitsubishi", "honda"]
GROUPS = [("asia", "ياباني وكوري"), ("usa", "أمريكي"), ("europe", "أوروبي"), ("china", "صيني"), ("iran", "إيراني")]
