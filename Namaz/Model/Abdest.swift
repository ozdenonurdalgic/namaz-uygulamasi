import Foundation

/// Abdestte yıkanan ya da mesh edilen yer; figürde vurgulanır.
enum Bolge: Hashable {
    case eller, agiz, burun, yuz, sagKol, solKol, bas, kulakBoyun, sagAyak, solAyak
}

struct AbdestAdimi: Identifiable {
    let id = UUID()
    let baslik: String
    let metin: String
    var bolgeler: Set<Bolge> = []
    var kez: Int? = nil
    var farz = false
}

/// Hanefî mezhebine göre abdest.
enum Abdest {
    static let adimlar: [AbdestAdimi] = [
        AbdestAdimi(baslik: "Niyet ve besmele",
                    metin: "Kalbinden niyet et: “Niyet ettim Allah rızası için abdest almaya.” Eûzü–Besmele çekip başla."),
        AbdestAdimi(baslik: "Eller", metin: "Ellerini bileklere kadar yıka. Parmak aralarını ovuştur, yüzük varsa oynat.",
                    bolgeler: [.eller], kez: 3),
        AbdestAdimi(baslik: "Ağız", metin: "Sağ avucunla ağzına su alıp iyice çalkala.",
                    bolgeler: [.agiz], kez: 3),
        AbdestAdimi(baslik: "Burun", metin: "Sağ avucunla burnuna su çek, sol elinle temizle.",
                    bolgeler: [.burun], kez: 3),
        AbdestAdimi(baslik: "Yüz", metin: "Alında saçın bittiği yerden çene altına, bir kulak yumuşağından ötekine kadar yüzünü yıka.",
                    bolgeler: [.yuz], kez: 3, farz: true),
        AbdestAdimi(baslik: "Sağ kol", metin: "Sağ kolunu dirseğinle birlikte yıka; kuru yer kalmasın.",
                    bolgeler: [.sagKol], kez: 3, farz: true),
        AbdestAdimi(baslik: "Sol kol", metin: "Sol kolunu dirseğinle birlikte yıka.",
                    bolgeler: [.solKol], kez: 3, farz: true),
        AbdestAdimi(baslik: "Baş", metin: "Ellerini ıslatıp sağ elinin içiyle başının en az dörtte birini mesh et (ıslak elle sıvazla).",
                    bolgeler: [.bas], kez: 1, farz: true),
        AbdestAdimi(baslik: "Kulaklar ve boyun", metin: "Şehadet parmaklarınla kulakların içini, başparmaklarınla arkasını; ellerinin dışıyla boynunu mesh et.",
                    bolgeler: [.kulakBoyun], kez: 1),
        AbdestAdimi(baslik: "Sağ ayak", metin: "Sağ ayağını topuğunla birlikte yıka. Sol elinin serçe parmağıyla parmak aralarını ov.",
                    bolgeler: [.sagAyak], kez: 3, farz: true),
        AbdestAdimi(baslik: "Sol ayak", metin: "Sol ayağını topuğunla birlikte aynı şekilde yıka.",
                    bolgeler: [.solAyak], kez: 3, farz: true),
        AbdestAdimi(baslik: "Kelime-i şehadet",
                    metin: "Abdest bitti. Kıbleye dönüp “Eşhedü en lâ ilâhe illallâh ve eşhedü enne Muhammeden abdühû ve rasûlüh” demek güzeldir."),
    ]

    static let farzlar = [
        "Yüzü bir kez yıkamak",
        "Kolları dirseklerle birlikte bir kez yıkamak",
        "Başın dörtte birini mesh etmek",
        "Ayakları topuklarla birlikte bir kez yıkamak",
    ]

    static let bozanlar = [
        "Tuvalet ihtiyacı gidermek; önden ya da arkadan herhangi bir şey çıkması (yel dahil)",
        "Vücuttan kan, irin gibi bir şeyin çıkıp akması",
        "Ağız dolusu kusmak",
        "Uyumak (yaslanarak ya da uzanarak)",
        "Bayılmak, aklın gitmesi, sarhoşluk",
        "Rükûlu, secdeli bir namazda yanındakilerin duyacağı kadar gülmek",
    ]
}
