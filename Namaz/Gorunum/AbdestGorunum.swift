import SwiftUI

/// Abdesti sayfa sayfa gösterir; yıkanan yer figürde su rengiyle vurgulanır.
struct AbdestGorunum: View {
    @State private var sira = 0
    @AppStorage(Anahtar.kadin) private var kadin = false
    @Environment(\.tema) private var tema
    private let adimlar = Abdest.adimlar

    var body: some View {
        let adim = adimlar[sira]
        ScrollView {
            VStack(spacing: 14) {
                    ProgressView(value: Double(sira + 1), total: Double(adimlar.count))
                        .tint(tema.vurgu)
                    Text("\(sira + 1) / \(adimlar.count)")
                        .metinYazi(13)
                        .foregroundStyle(.secondary)

                    ZStack(alignment: .topTrailing) {
                        Figur(pozlar: PozKutuphanesi.pozlar(.abdest, kadin: kadin, onden: true),
                              onden: true, kadin: kadin, vurgu: adim.bolgeler)
                            .animation(.easeInOut, value: adim.bolgeler)
                        if let kez = adim.kez {
                            Label("\(kez) kez", systemImage: "drop.fill")
                                .metinYazi(15, .bold)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color(hex: 0x2E9BDB), in: Capsule())
                        }
                    }
                    .frame(maxWidth: 260)
                    FigurSecici(gorunusSec: false)

                    Kart {
                        HStack {
                            Text(adim.baslik).metinYazi(22, .bold)
                            if adim.farz {
                                Text("FARZ")
                                    .metinYazi(11, .heavy)
                                    .foregroundStyle(tema.vurgu)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .overlay(Capsule().stroke(tema.vurgu, lineWidth: 1.5))
                            }
                        }
                        Text(adim.metin)
                            .metinYazi(17)
                            .fixedSize(horizontal: false, vertical: true)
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
        .navigationTitle("Abdest")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            NavigationLink { AbdestBilgi() } label: { Image(systemName: "info.circle") }
                .accessibilityLabel("Farzlar ve bozan şeyler")
        }
    }

    private func git(_ fark: Int) {
        let yeni = sira + fark
        guard adimlar.indices.contains(yeni) else { return }
        withAnimation(.easeInOut(duration: 0.3)) { sira = yeni }
    }
}

/// Abdestin farzları ve abdesti bozan başlıca şeyler.
private struct AbdestBilgi: View {
    @Environment(\.tema) private var tema
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                liste("Abdestin farzları", Abdest.farzlar, simge: "checkmark.circle.fill")
                liste("Abdesti bozan başlıca şeyler", Abdest.bozanlar, simge: "xmark.circle")
                Text("Farzlardan biri eksik kalırsa abdest olmaz. Diğer adımlar sünnettir; onları da yapmak abdesti tamamlar.")
                    .metinYazi(13)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 4)
            }
            .padding()
        }
        .temaZemini(tema)
        .navigationTitle("Abdest bilgisi")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func liste(_ baslik: String, _ maddeler: [String], simge: String) -> some View {
        Kart {
            Text(baslik).metinYazi(18, .bold)
            ForEach(maddeler, id: \.self) { madde in
                Label {
                    Text(madde).metinYazi(15)
                } icon: {
                    Image(systemName: simge).foregroundStyle(tema.vurgu)
                }
            }
        }
    }
}
