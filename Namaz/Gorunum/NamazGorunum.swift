import SwiftUI

/// Namaz sekmesi: abdest, adım adım kılınış, hareketler ve vakitler.
struct NamazGorunum: View {
    @Environment(\.tema) private var tema

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    NavigationLink { AbdestGorunum() } label: { abdestKarti }
                        .buttonStyle(.plain)
                    NavigationLink { AdimAdimGorunum() } label: { adimAdimKarti }
                        .buttonStyle(.plain)

                    BolumBasligi(metin: "Hareketler")
                    FigurSecici()
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(Hareketler.hepsi) { h in
                            NavigationLink { HareketDetay(hareket: h) } label: { HareketHucresi(hareket: h) }
                                .buttonStyle(.plain)
                        }
                    }

                    BolumBasligi(metin: "Vakitler ve rekâtlar")
                    VakitTablosu()
                }
                .padding()
            }
            .temaZemini(tema)
            .navigationTitle("Namaz")
        }
    }

    private var abdestKarti: some View {
        girisKarti("Abdest", "Namazdan önce abdest nasıl alınır, adım adım.") {
            Image(systemName: "drop.fill")
                .font(.system(size: 34))
                .foregroundStyle(Color(hex: 0x2E9BDB))
                .frame(width: 84, height: 70)
        }
    }

    private var adimAdimKarti: some View {
        girisKarti("Adım adım namaz", "İki rekâtlı bir namazı baştan sona, hareket hareket öğren.") {
            HareketFiguru(poz: .tekbir).frame(width: 84)
        }
    }

    private func girisKarti<G: View>(_ baslik: String, _ alt: String, @ViewBuilder gorsel: () -> G) -> some View {
        Kart {
            HStack(spacing: 16) {
                gorsel()
                VStack(alignment: .leading, spacing: 6) {
                    Text(baslik).metinYazi(20, .bold)
                    Text(alt)
                        .metinYazi(14)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").foregroundStyle(tema.vurgu)
            }
        }
    }
}

private struct HareketHucresi: View {
    let hareket: Hareket
    @Environment(\.tema) private var tema
    var body: some View {
        VStack(spacing: 6) {
            HareketFiguru(poz: hareket.poz).frame(height: 96)
            Text(hareket.ad).metinYazi(15, .semibold)
            Text(hareket.ozet)
                .metinYazi(12)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(tema.kart, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

/// Bir hareketin büyük figürü, açıklaması ve okunanları.
struct HareketDetay: View {
    let hareket: Hareket
    @Environment(\.tema) private var tema

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                Kart {
                    HareketFiguru(poz: hareket.poz)
                        .frame(maxWidth: 240)
                        .frame(maxWidth: .infinity)
                    FigurSecici()
                    if hareket.id == "selam" {
                        Label("Baş önce sağa, sonra sola çevrilir; gözler omuza bakar", systemImage: "arrow.left.and.right")
                            .metinYazi(14)
                            .foregroundStyle(tema.vurgu)
                            .frame(maxWidth: .infinity)
                    }
                }
                Kart {
                    ForEach(Array(hareket.aciklama.enumerated()), id: \.offset) { _, satir in
                        HStack(alignment: .firstTextBaseline, spacing: 10) {
                            Circle().fill(tema.vurgu).frame(width: 6, height: 6)
                            Text(satir).metinYazi(16)
                        }
                    }
                }
                if !hareket.dualar.isEmpty || !hareket.sureler.isEmpty {
                    BolumBasligi(metin: "Okunanlar")
                    ForEach(hareket.dualar, id: \.self) { id in
                        if let d = Veri.dua(id) { DuaKarti(dua: d) }
                    }
                    ForEach(hareket.sureler, id: \.self) { no in
                        if let s = Veri.sure(no) {
                            NavigationLink { SureDetay(sure: s) } label: { SureSatiri(sure: s) }
                                .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding()
        }
        .temaZemini(tema)
        .navigationTitle(hareket.ad)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// İki rekâtlı namazı sayfa sayfa gösterir; figür adımlar arasında hareket eder.
struct AdimAdimGorunum: View {
    @State private var sira = 0
    @Environment(\.tema) private var tema
    private let adimlar = Adimlar.ikiRekat

    var body: some View {
        let adim = adimlar[sira]
        ScrollView {
            VStack(spacing: 16) {
                ProgressView(value: Double(sira + 1), total: Double(adimlar.count))
                    .tint(tema.vurgu)
                Text("\(sira + 1) / \(adimlar.count)")
                    .metinYazi(13)
                    .foregroundStyle(.secondary)

                HareketFiguru(poz: adim.poz)
                    .frame(maxWidth: 280)
                FigurSecici()

                Kart {
                    Text(adim.baslik).metinYazi(22, .bold)
                    Text(adim.metin)
                        .metinYazi(17)
                        .fixedSize(horizontal: false, vertical: true)
                    if let id = adim.hareket {
                        NavigationLink { HareketDetay(hareket: Hareketler.bul(id)) } label: {
                            Label("Ayrıntı ve okunanlar", systemImage: "book")
                                .metinYazi(15, .semibold)
                        }
                    }
                }
                .id(sira)
                .transition(.opacity)
            }
            .padding()
        }
        // Düğmeler alta sabit; içerik uzarsa kaydırılır, yazı kesilmez.
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 12) {
                Button { git(-1) } label: {
                    Label("Geri", systemImage: "chevron.left").frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .disabled(sira == 0)
                Button { sira == adimlar.count - 1 ? withAnimation { sira = 0 } : git(1) } label: {
                    Label(sira == adimlar.count - 1 ? "Baştan" : "İleri",
                          systemImage: sira == adimlar.count - 1 ? "arrow.counterclockwise" : "chevron.right")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
            .controlSize(.large)
            .metinYazi(17, .semibold)
            .padding(.horizontal)
            .padding(.vertical, 10)
            .background(tema.zemin)
        }
        .background(tema.zemin.ignoresSafeArea())
        .simultaneousGesture(DragGesture(minimumDistance: 30).onEnded { d in
            guard abs(d.translation.width) > abs(d.translation.height) else { return }
            if d.translation.width < -40 { git(1) } else if d.translation.width > 40 { git(-1) }
        })
        .sensoryFeedback(.selection, trigger: sira)
        .navigationTitle("Adım adım")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func git(_ fark: Int) {
        let yeni = sira + fark
        guard adimlar.indices.contains(yeni) else { return }
        withAnimation(.spring(duration: 0.6)) { sira = yeni }
    }
}

private struct VakitTablosu: View {
    @Environment(\.tema) private var tema
    var body: some View {
        Kart {
            ForEach(Vakitler.hepsi) { v in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(v.ad).metinYazi(17, .bold)
                        Spacer()
                        Text("\(v.toplam) rekât")
                            .metinYazi(13, .semibold)
                            .foregroundStyle(tema.vurgu)
                    }
                    FlowRow(bolumler: v.bolumler)
                }
                if v.id != Vakitler.hepsi.last?.id { Divider() }
            }
        }
        Kart {
            ForEach(Array(Vakitler.notlar.enumerated()), id: \.offset) { _, not in
                Label(not, systemImage: "lightbulb")
                    .metinYazi(14)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

private struct FlowRow: View {
    let bolumler: [(ad: String, rekat: Int)]
    @Environment(\.tema) private var tema
    var body: some View {
        ViewThatFits {
            HStack(spacing: 6) { hapler }
            VStack(alignment: .leading, spacing: 6) { hapler }
        }
    }
    @ViewBuilder private var hapler: some View {
        ForEach(Array(bolumler.enumerated()), id: \.offset) { _, b in
            Text("\(b.ad) \(b.rekat)")
                .metinYazi(13, .medium)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(tema.vurgu.opacity(b.ad == "Farz" ? 0.25 : 0.1), in: Capsule())
        }
    }
}
