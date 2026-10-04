import SwiftUI

/// Sûreler ve dualar sekmesi: namaz duaları, Fâtiha ve Amme cüzü.
struct SurelerGorunum: View {
    @State private var arama = ""
    @Environment(\.tema) private var tema

    private var sureler: [Sure] {
        let a = arama.trimmingCharacters(in: .whitespaces)
        guard !a.isEmpty else { return Veri.sureler }
        return Veri.sureler.filter {
            $0.ad.localizedCaseInsensitiveContains(a) || $0.anlam.localizedCaseInsensitiveContains(a) || "\($0.no)" == a
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 10) {
                    if arama.isEmpty {
                        BolumBasligi(metin: "Namaz duaları")
                        ForEach(Veri.dualar) { d in
                            NavigationLink { DuaDetay(dua: d) } label: { DuaSatiri(dua: d) }
                                .buttonStyle(.plain)
                        }
                        BolumBasligi(metin: "Fâtiha ve Amme cüzü")
                    }
                    ForEach(sureler) { s in
                        NavigationLink { SureDetay(sure: s) } label: { SureSatiri(sure: s) }
                            .buttonStyle(.plain)
                    }
                }
                .padding()
            }
            .temaZemini(tema)
            .navigationTitle("Sûreler")
            .searchable(text: $arama, prompt: "Sûre ara")
        }
    }
}

struct SureSatiri: View {
    let sure: Sure
    @Environment(\.tema) private var tema
    var body: some View {
        HStack(spacing: 14) {
            Text("\(sure.no)")
                .metinYazi(14, .bold)
                .foregroundStyle(tema.vurgu)
                .frame(width: 40, height: 40)
                .background(tema.vurgu.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 2) {
                Text(sure.ad).metinYazi(17, .semibold)
                Text("\(sure.anlam) · \(sure.ayetler.count) âyet · \(sure.yer)")
                    .metinYazi(12)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.footnote).foregroundStyle(.tertiary)
        }
        .padding(12)
        .background(tema.kart, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .contentShape(Rectangle())
    }
}

private struct DuaSatiri: View {
    let dua: NamazDuasi
    @Environment(\.tema) private var tema
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "hands.and.sparkles")
                .foregroundStyle(tema.vurgu)
                .frame(width: 40, height: 40)
                .background(tema.vurgu.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 2) {
                Text(dua.ad).metinYazi(17, .semibold)
                Text(dua.nerede)
                    .metinYazi(12)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.footnote).foregroundStyle(.tertiary)
        }
        .padding(12)
        .background(tema.kart, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .contentShape(Rectangle())
    }
}

struct DuaDetay: View {
    let dua: NamazDuasi
    @Environment(\.tema) private var tema
    var body: some View {
        ScrollView {
            DuaKarti(dua: dua).padding()
        }
        .temaZemini(tema)
        .navigationTitle(dua.ad)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { GorunumMenusu() }
    }
}

struct SureDetay: View {
    let sure: Sure
    @Environment(\.tema) private var tema
    private let besmele = Veri.sure(1)!.ayetler[0]

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                Kart {
                    Text(sure.ad).metinYazi(26, .bold).frame(maxWidth: .infinity)
                    Text("\(sure.anlam) · \(sure.yer) · \(sure.ayetler.count) âyet")
                        .metinYazi(13)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                    if sure.no != 1 {
                        Divider()
                        MetinBlogu(arapca: besmele.arapca, okunus: besmele.okunus, meal: besmele.meal, arapcaBoyut: 26)
                    }
                }
                ForEach(sure.ayetler) { a in
                    Kart { MetinBlogu(arapca: a.arapca, okunus: a.okunus, meal: a.meal, numara: a.no) }
                }
            }
            .padding()
        }
        .temaZemini(tema)
        .navigationTitle(sure.ad)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { GorunumMenusu() }
    }
}

/// Okuma ekranlarında okunuş/meal gösterimi ve yazı boyutu için hızlı menü.
struct GorunumMenusu: View {
    @AppStorage(Anahtar.okunusGoster) private var okunusGoster = true
    @AppStorage(Anahtar.mealGoster) private var mealGoster = true
    @AppStorage(Anahtar.arapcaOlcek) private var arapcaOlcek = 1.0
    var body: some View {
        Menu {
            Toggle("Okunuşu göster", isOn: $okunusGoster)
            Toggle("Meali göster", isOn: $mealGoster)
            Divider()
            Button("Arapçayı büyüt", systemImage: "plus.magnifyingglass") { arapcaOlcek = min(arapcaOlcek + 0.1, 2) }
            Button("Arapçayı küçült", systemImage: "minus.magnifyingglass") { arapcaOlcek = max(arapcaOlcek - 0.1, 0.6) }
        } label: { Image(systemName: "textformat.size") }
    }
}
