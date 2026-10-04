import Foundation
import CoreGraphics

/// Namazın bir hareketi: duruş, kısa açıklama ve o anda okunan dualar.
struct Hareket: Identifiable {
    let id: String
    let ad: String
    let poz: PozAdi
    let ozet: String
    let aciklama: [String]
    var dualar: [String] = []
    var sureler: [Int] = []
}

enum Hareketler {
    static let hepsi: [Hareket] = [
        Hareket(id: "niyet", ad: "Niyet", poz: .ayakta,
                ozet: "Kıbleye dönüp ayakta durmak",
                aciklama: ["Kıbleye dön, ayakların arasında dört parmak kadar açıklık olsun.",
                           "Hangi namazı kılacağını kalbinden belirle. Dille söylemek güzeldir: “Niyet ettim Allah rızası için bugünkü sabah namazının farzını kılmaya.”",
                           "Gözler secde yerine bakar."]),
        Hareket(id: "tekbir", ad: "İftitah Tekbiri", poz: .tekbir,
                ozet: "“Allâhü ekber” diyerek namaza başlamak",
                aciklama: ["Erkekler ellerini kaldırıp başparmaklarını kulak yumuşaklarına değdirir, avuçlar kıbleye bakar.",
                           "Kadınlar ellerini omuz hizasına kaldırır.",
                           "“Allâhü ekber” (Allah en büyüktür) denir; artık namazdasın."]),
        Hareket(id: "kiyam", ad: "Kıyam", poz: .kiyam,
                ozet: "Ayakta durup okumak",
                aciklama: ["Erkekler sağ eli sol elin üstüne koyup göbek altında bağlar.",
                           "Kadınlar ellerini göğüs üzerinde bağlar.",
                           "İlk rekâtta Sübhaneke, Eûzü–Besmele, Fâtiha ve bir sûre okunur. Diğer rekâtlarda Sübhaneke ve Eûzü okunmaz."],
                dualar: ["subhaneke", "euzu"], sureler: [1, 108, 112]),
        Hareket(id: "ruku", ad: "Rükû", poz: .ruku,
                ozet: "Eğilip elleri dizlere koymak",
                aciklama: ["“Allâhü ekber” diyerek eğil; sırt ve baş düz bir çizgide olsun.",
                           "Eller parmaklar açık olarak diz kapaklarını tutar.",
                           "En az üç kez rükû tesbihi okunur."],
                dualar: ["ruku"]),
        Hareket(id: "kavme", ad: "Kavme", poz: .ayakta,
                ozet: "Rükûdan doğrulup bir an durmak",
                aciklama: ["“Semiallâhü limen hamideh” diyerek doğrul.",
                           "Tam dikilince “Rabbenâ lekel hamd” de.",
                           "Eller yanlara salınır; bir tesbih süresi kadar durulur."],
                dualar: ["kavme"]),
        Hareket(id: "secde", ad: "Secde", poz: .secde,
                ozet: "Alın, burun, eller, dizler ve ayak parmakları yerde",
                aciklama: ["“Allâhü ekber” diyerek önce dizler, sonra eller, sonra burun ve alın yere konur.",
                           "Ayak parmakları kıbleye doğru bükülür, dirsekler yerden kalkık durur.",
                           "En az üç kez secde tesbihi okunur. Her rekâtta iki secde vardır."],
                dualar: ["secde"]),
        Hareket(id: "celse", ad: "Celse", poz: .oturus,
                ozet: "İki secde arasında kısa oturuş",
                aciklama: ["“Allâhü ekber” diyerek secdeden kalkıp otur.",
                           "Bir tesbih süresi kadar oturduktan sonra yine tekbirle ikinci secdeye git."]),
        Hareket(id: "kade", ad: "Ka'de (Oturuş)", poz: .oturus,
                ozet: "İkinci ve son rekâtta oturup okumak",
                aciklama: ["Erkekler sol ayağı yere yatırıp üzerine oturur, sağ ayak dik durur.",
                           "Kadınlar ayaklarını sağ tarafa çıkarıp yere oturur.",
                           "Eller uyluklar üzerindedir. İlk oturuşta yalnız Ettehiyyâtü, son oturuşta Ettehiyyâtü, Salli, Bârik ve Rabbenâ duaları okunur."],
                dualar: ["tahiyyat", "salli", "barik", "rabbena"]),
        Hareket(id: "selam", ad: "Selam", poz: .selam,
                ozet: "Başı sağa ve sola çevirerek namazı bitirmek",
                aciklama: ["Önce başını sağa çevirip “Esselâmü aleyküm ve rahmetullâh” de, gözler sağ omuza baksın.",
                           "Sonra aynı şekilde sola çevir.",
                           "Namaz bitmiştir; ardından tesbihat yapılır."],
                dualar: ["selam"]),
    ]

    static func bul(_ id: String) -> Hareket { hepsi.first { $0.id == id }! }
}

/// İki rekâtlı bir namazın (ör. sabah farzı) adım adım akışı.
struct Adim: Identifiable {
    let id = UUID()
    let baslik: String
    let poz: PozAdi
    let metin: String
    var hareket: String? = nil
}

enum Adimlar {
    static let ikiRekat: [Adim] = [
        Adim(baslik: "Niyet", poz: .ayakta, metin: "Kıbleye dön ve niyet et.", hareket: "niyet"),
        Adim(baslik: "İftitah tekbiri", poz: .tekbir, metin: "Ellerini kaldırıp “Allâhü ekber” de.", hareket: "tekbir"),
        Adim(baslik: "1. rekât – Kıyam", poz: .kiyam, metin: "Ellerini bağla. Sübhaneke, Eûzü–Besmele, Fâtiha ve bir sûre oku.", hareket: "kiyam"),
        Adim(baslik: "Rükû", poz: .ruku, metin: "Tekbirle eğil, 3 kez “Sübhâne rabbiyel azîm” de.", hareket: "ruku"),
        Adim(baslik: "Kavme", poz: .ayakta, metin: "“Semiallâhü limen hamideh” diyerek doğrul, “Rabbenâ lekel hamd” de.", hareket: "kavme"),
        Adim(baslik: "1. secde", poz: .secde, metin: "Tekbirle secdeye var, 3 kez “Sübhâne rabbiyel a'lâ” de.", hareket: "secde"),
        Adim(baslik: "Celse", poz: .oturus, metin: "Tekbirle kalkıp kısa bir an otur.", hareket: "celse"),
        Adim(baslik: "2. secde", poz: .secde, metin: "Tekbirle tekrar secdeye var, 3 kez secde tesbihi.", hareket: "secde"),
        Adim(baslik: "2. rekât – Kıyam", poz: .kiyam, metin: "Tekbirle ayağa kalk. Besmele, Fâtiha ve bir sûre oku.", hareket: "kiyam"),
        Adim(baslik: "Rükû", poz: .ruku, metin: "Tekbirle eğil, 3 kez rükû tesbihi.", hareket: "ruku"),
        Adim(baslik: "Kavme", poz: .ayakta, metin: "Doğrul: “Semiallâhü limen hamideh – Rabbenâ lekel hamd.”", hareket: "kavme"),
        Adim(baslik: "1. secde", poz: .secde, metin: "Tekbirle secde, 3 kez secde tesbihi.", hareket: "secde"),
        Adim(baslik: "Celse", poz: .oturus, metin: "Kısa oturuş.", hareket: "celse"),
        Adim(baslik: "2. secde", poz: .secde, metin: "İkinci secde, 3 kez secde tesbihi.", hareket: "secde"),
        Adim(baslik: "Son oturuş", poz: .oturus, metin: "Otur; Ettehiyyâtü, Salli, Bârik ve Rabbenâ dualarını oku.", hareket: "kade"),
        Adim(baslik: "Selam", poz: .selam, metin: "Önce sağa, sonra sola selam ver. Namaz tamam.", hareket: "selam"),
    ]
}

/// Beş vakit namazın rekât sayıları (Hanefî mezhebi).
struct Vakit: Identifiable {
    let ad: String
    let bolumler: [(ad: String, rekat: Int)]
    var id: String { ad }
    var toplam: Int { bolumler.reduce(0) { $0 + $1.rekat } }
}

enum Vakitler {
    static let hepsi: [Vakit] = [
        Vakit(ad: "Sabah", bolumler: [("Sünnet", 2), ("Farz", 2)]),
        Vakit(ad: "Öğle", bolumler: [("İlk sünnet", 4), ("Farz", 4), ("Son sünnet", 2)]),
        Vakit(ad: "İkindi", bolumler: [("Sünnet", 4), ("Farz", 4)]),
        Vakit(ad: "Akşam", bolumler: [("Farz", 3), ("Sünnet", 2)]),
        Vakit(ad: "Yatsı", bolumler: [("İlk sünnet", 4), ("Farz", 4), ("Son sünnet", 2), ("Vitir", 3)]),
    ]

    static let notlar: [String] = [
        "3 ve 4 rekâtlı namazlarda 2. rekâttan sonra ilk oturuş yapılır, yalnız Ettehiyyâtü okunup tekbirle kalkılır.",
        "Farzların 3. ve 4. rekâtlarında yalnız Fâtiha okunur; sünnetlerde Fâtiha'ya bir sûre eklenir.",
        "İkindi ve yatsının ilk sünnetlerinde ilk oturuşta Salli ve Bârik de okunur; 3. rekâtta Sübhaneke ile başlanır.",
        "Vitir namazının 3. rekâtında Fâtiha ve sûreden sonra tekbir alınır, eller bağlanıp Kunut duaları okunur.",
    ]
}
