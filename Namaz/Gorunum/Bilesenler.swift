import SwiftUI

/// Tema renginde yuvarlak köşeli kart.
struct Kart<Icerik: View>: View {
    @Environment(\.tema) private var tema
    @ViewBuilder let icerik: Icerik
    var body: some View {
        VStack(alignment: .leading, spacing: 10) { icerik }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(tema.kart, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

/// Arapça + okunuş + meal üçlüsü. Okunuş ve meal ayarlardan gizlenebilir.
struct MetinBlogu: View {
    let arapca: String
    let okunus: String
    let meal: String
    var numara: Int? = nil
    var arapcaBoyut: CGFloat = 28

    @Environment(\.tema) private var tema
    @AppStorage(Anahtar.okunusGoster) private var okunusGoster = true
    @AppStorage(Anahtar.mealGoster) private var mealGoster = true
    @AppStorage(Anahtar.arapcaFont) private var arapcaFont = ArapcaFont.amiriQuran

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if !arapca.isEmpty {
                HStack(alignment: .top) {
                    if let numara {
                        Text("\(numara)")
                            .metinYazi(12, .semibold)
                            .foregroundStyle(tema.vurgu)
                            .frame(width: 26, height: 26)
                            .background(tema.vurgu.opacity(0.12), in: Circle())
                    }
                    Text(arapcaFont.metin(arapca)).arapcaYazi(arapcaBoyut)
                }
            }
            if okunusGoster, !okunus.isEmpty {
                Text(okunus)
                    .metinYazi(16, .medium)
                    .italic()
                    .foregroundStyle(tema.vurgu)
            }
            if mealGoster, !meal.isEmpty {
                Text(meal)
                    .metinYazi(16)
                    .foregroundStyle(.primary.opacity(0.85))
            }
        }
        .textSelection(.enabled)
    }
}

/// Namaz duası kartı: başlık, nerede okunduğu ve metin.
struct DuaKarti: View {
    let dua: NamazDuasi
    @Environment(\.tema) private var tema
    var body: some View {
        Kart {
            Text(dua.ad).metinYazi(19, .bold)
            Text(dua.nerede)
                .metinYazi(13)
                .foregroundStyle(.secondary)
            MetinBlogu(arapca: dua.arapca, okunus: dua.okunus, meal: dua.meal)
            if let not = dua.not {
                Label(not, systemImage: "info.circle")
                    .metinYazi(13)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

/// Bölüm başlığı.
struct BolumBasligi: View {
    let metin: String
    var body: some View {
        Text(metin.uppercased(with: Locale(identifier: "tr")))
            .metinYazi(13, .semibold)
            .foregroundStyle(.secondary)
            .padding(.horizontal, 4)
            .padding(.top, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

extension View {
    /// Kaydırma ekranlarının zeminini temaya boyar.
    func temaZemini(_ tema: Tema) -> some View {
        scrollContentBackground(.hidden).background(tema.zemin.ignoresSafeArea())
    }
}
