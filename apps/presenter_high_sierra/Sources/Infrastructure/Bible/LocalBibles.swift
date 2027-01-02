import Core

public let localBibles: [(file: String, version: BibleVersion)] = [
  ("rv1909.json", BibleVersion(id: "RVR1909", abbreviation: "RVR1909", title: "Reina-Valera 1909", publisher: "Dominio público")),
  (
    "RVR1960.json",
    BibleVersion(
      id: "RVR1960", abbreviation: "RVR1960", title: "Reina-Valera 1960", publisher: "Sociedades Bíblicas Unidas",
      copyright: "Reina-Valera 1960® © Sociedades Bíblicas en América Latina, 1960. "
        + "Renovado © Sociedades Bíblicas Unidas, 1988.")
  ),
  (
    "ntv.json",
    BibleVersion(
      id: "NTV", abbreviation: "NTV", title: "Nueva Traducción Viviente", publisher: "Tyndale House Publishers",
      copyright: "NTV © Tyndale House Foundation, 2010.")
  ),
  (
    "nvi.json",
    BibleVersion(
      id: "NVI-ES", abbreviation: "NVI", title: "Nueva Versión Internacional (Castellano)", publisher: "Biblica",
      copyright: "NVI® © Biblica, Inc.®, 1999, 2005, 2017.")
  ),
]
