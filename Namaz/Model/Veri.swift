import Foundation

struct Ayet: Codable, Identifiable {
    let no: Int
    let arapca, okunus, meal: String
    var id: Int { no }
}

struct Sure: Codable, Identifiable {
    let no: Int
    let ad, anlam, yer: String
    let ayetler: [Ayet]
    var id: Int { no }
}

struct NamazDuasi: Codable, Identifiable {
    let id, ad, nerede, arapca, okunus, meal: String
    let not: String?
}

struct Metin: Codable {
    let arapca, okunus, meal: String
}

struct TesbihatMetni: Codable {
    let basi, ayetelkursi, sonu: Metin
}

/// Paketteki salt okunur veri (arac/veri_uret.py üretir).
enum Veri {
    static let sureler: [Sure] = yukle("sureler")
    static let dualar: [NamazDuasi] = yukle("namaz_dualari")
    static let tesbihat: TesbihatMetni = yukle("tesbihat")

    static func dua(_ id: String) -> NamazDuasi? { dualar.first { $0.id == id } }
    static func sure(_ no: Int) -> Sure? { sureler.first { $0.no == no } }

    private static func yukle<T: Decodable>(_ ad: String) -> T {
        let url = Bundle(for: DuaDepo.self).url(forResource: ad, withExtension: "json")!
        return try! JSONDecoder().decode(T.self, from: Data(contentsOf: url))
    }
}
