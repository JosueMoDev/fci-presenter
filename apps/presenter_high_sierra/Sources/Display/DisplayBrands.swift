private let brands: [Int: String] = [
  0x610: "Apple",
  0x6B3: "ASUS",
  0x9D1: "BenQ",
  0x10AC: "Dell",
  0x1E6D: "LG",
  0x4C2D: "Samsung",
  0x4CA3: "Epson",
]

func brandOf(_ vendor: Int) -> String? { brands[vendor] }
