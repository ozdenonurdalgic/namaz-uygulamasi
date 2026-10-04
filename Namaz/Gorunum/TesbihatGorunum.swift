import SwiftUI

private struct Tesbih {
    let arapca, okunus, meal: String
}

private let tesbihler = [
    Tesbih(arapca: "سُبْحَانَ اللّٰهِ", okunus: "Sübhânallah", meal: "Allah'ı tesbih ederim"),
    Tesbih(arapca: "اَلْحَمْدُ لِلّٰهِ", okunus: "Elhamdülillâh", meal: "Hamd Allah'adır"),
    Tesbih(arapca: "اَللّٰهُ اَكْبَرُ", okunus: "Allâhü ekber", meal: "Allah en büyüktür"),
]

/// Namaz tesbihatı: 33'erli sayaç ve serbest zikir sayacı.
struct TesbihatGorunum: View {
    private enum Kip: String, CaseIterable { case tesbihat = "Tesbihat", serbest = "Serbest" }
    @AppStorage("tesbihKip") private var kip = Kip.tesbihat
    @Environment(\.tema) private var tema

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Kip", selection: $kip) {
                    ForEach(Kip.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.bottom, 8)
                switch kip {
                case .tesbihat: NamazTesbihati()
                case .serbest: SerbestSayac()
                }
            }
            .background(tema.zemin.ignoresSafeArea())
            .navigationTitle("Tesbihat")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                NavigationLink { TesbihatRehberi() } label: { Image(systemName: "list.bullet.rectangle") }
            }
        }
    }
}

private struct NamazTesbihati: View {
    @AppStorage("tesbihSira") private var sira = 0
    @AppStorage("tesbihSayi") private var sayi = 0
    @State private var bitti = 0
    @Environment(\.tema) private var tema
    private let hedef = 33

    var body: some View {
        VStack(spacing: 18) {
            HStack(spacing: 8) {
                ForEach(0..<3) { i in
                    Capsule().fill(tema.vurgu.opacity(seritOpakligi(i))).frame(height: 6)
                }
            }
            .padding(.horizontal)

            if sira < 3 {
                let t = tesbihler[sira]
                Spacer(minLength: 0)
                SayacDugmesi(sayi: sayi, hedef: hedef) {
                    Text(t.arapca).arapcaYazi(34, ortala: true).lineLimit(1).minimumScaleFactor(0.5)
                    Text(t.okunus).metinYazi(18, .semibold).foregroundStyle(tema.vurgu)
                    Text(t.meal).metinYazi(13).foregroundStyle(.secondary)
                } artir: { artir() }
                Spacer(minLength: 0)
            } else {
                ScrollView {
                    VStack(spacing: 14) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 54))
                            .foregroundStyle(tema.vurgu)
                        Text("Tesbihat tamam").metinYazi(22, .bold)
                        Kart {
                            Text("Ardından okunur").metinYazi(13, .semibold).foregroundStyle(.secondary)
                            let s = Veri.tesbihat.sonu
                            MetinBlogu(arapca: s.arapca, okunus: s.okunus, meal: s.meal, arapcaBoyut: 24)
                        }
                        Text("Sonra eller açılıp dua edilir.").metinYazi(14).foregroundStyle(.secondary)
                    }
                    .padding()
                }
            }

            Button(role: .destructive) { sifirla() } label: {
                Label("Baştan başla", systemImage: "arrow.counterclockwise")
            }
            .buttonStyle(.bordered)
            .metinYazi(15, .medium)
            .padding(.bottom, 12)
        }
        .sensoryFeedback(.success, trigger: bitti)
    }

    private func seritOpakligi(_ i: Int) -> Double {
        if i < sira { return 1 }
        return i == sira ? 0.45 : 0.15
    }

    private func artir() {
        sayi += 1
        if sayi >= hedef {
            bitti += 1
            withAnimation(.easeInOut.delay(0.35)) {
                sira += 1
                sayi = 0
            }
        }
    }

    private func sifirla() {
        withAnimation { sira = 0; sayi = 0 }
    }
}

private struct SerbestSayac: View {
    @AppStorage("serbestSayi") private var sayi = 0
    @AppStorage("serbestHedef") private var hedef = 33
    @AppStorage("serbestTur") private var tur = 0
    @State private var bitti = 0
    @State private var sifirSor = false
    @Environment(\.tema) private var tema
    private let hedefler = [33, 99, 100, 500, 1000, 0]

    var body: some View {
        VStack(spacing: 18) {
            HStack {
                Menu {
                    Picker("Hedef", selection: $hedef) {
                        ForEach(hedefler, id: \.self) { Text($0 == 0 ? "Sınırsız" : "\($0)").tag($0) }
                    }
                } label: {
                    Label(hedef == 0 ? "Hedef: sınırsız" : "Hedef: \(hedef)", systemImage: "target")
                }
                Spacer()
                if tur > 0 { Text("\(tur) tur").foregroundStyle(.secondary) }
            }
            .metinYazi(15, .medium)
            .padding(.horizontal)

            Spacer(minLength: 0)
            SayacDugmesi(sayi: sayi, hedef: hedef) {
                Text("Dokun ve say").metinYazi(15).foregroundStyle(.secondary)
            } artir: {
                sayi += 1
                if hedef > 0, sayi >= hedef {
                    bitti += 1
                    tur += 1
                    withAnimation(.easeInOut.delay(0.35)) { sayi = 0 }
                }
            }
            Spacer(minLength: 0)

            Button(role: .destructive) { sifirSor = true } label: {
                Label("Sıfırla", systemImage: "arrow.counterclockwise")
            }
            .buttonStyle(.bordered)
            .metinYazi(15, .medium)
            .padding(.bottom, 12)
            .confirmationDialog("Sayaç sıfırlansın mı?", isPresented: $sifirSor, titleVisibility: .visible) {
                Button("Sıfırla", role: .destructive) { withAnimation { sayi = 0; tur = 0 } }
            }
        }
        .sensoryFeedback(.success, trigger: bitti)
    }
}

/// Büyük dokunma alanlı, ilerleme halkalı sayaç.
private struct SayacDugmesi<Etiket: View>: View {
    let sayi: Int
    let hedef: Int
    @ViewBuilder let etiket: Etiket
    let artir: () -> Void
    @Environment(\.tema) private var tema

    var body: some View {
        Button(action: artir) {
            ZStack {
                Circle().fill(tema.kart)
                Circle().stroke(tema.vurgu.opacity(0.15), lineWidth: 14)
                if hedef > 0 {
                    Circle()
                        .trim(from: 0, to: CGFloat(sayi) / CGFloat(hedef))
                        .stroke(tema.vurgu, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .animation(.easeOut(duration: 0.2), value: sayi)
                }
                VStack(spacing: 8) {
                    etiket
                    Text("\(sayi)")
                        .font(.system(size: 64, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .contentTransition(.numericText())
                        .animation(.snappy, value: sayi)
                    if hedef > 0 {
                        Text("/ \(hedef)").metinYazi(15).foregroundStyle(.secondary)
                    }
                }
                .padding(36)
            }
            .frame(maxWidth: 320)
            .aspectRatio(1, contentMode: .fit)
            .padding(.horizontal, 24)
        }
        .buttonStyle(SayacBasma())
        .sensoryFeedback(.impact(weight: .light), trigger: sayi) { _, yeni in yeni > 0 }
        .accessibilityLabel("Sayaç \(sayi)")
        .accessibilityHint("Saymak için dokun")
    }
}

private struct SayacBasma: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

/// Farzdan sonra okunan tesbihatın sırası ve metinleri.
private struct TesbihatRehberi: View {
    @Environment(\.tema) private var tema
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                adim(1, "Farzdan sonra") {
                    let m = Veri.tesbihat.basi
                    MetinBlogu(arapca: m.arapca, okunus: m.okunus, meal: m.meal, arapcaBoyut: 24)
                }
                adim(2, "Varsa son sünnet kılınır, ardından Âyetel Kürsî (Bakara 2:255)") {
                    let m = Veri.tesbihat.ayetelkursi
                    MetinBlogu(arapca: m.arapca, okunus: m.okunus, meal: m.meal, arapcaBoyut: 24)
                }
                adim(3, "33'er kez") {
                    ForEach(tesbihler, id: \.okunus) { t in
                        MetinBlogu(arapca: t.arapca, okunus: t.okunus, meal: t.meal, arapcaBoyut: 24)
                    }
                }
                adim(4, "Ardından") {
                    let m = Veri.tesbihat.sonu
                    MetinBlogu(arapca: m.arapca, okunus: m.okunus, meal: m.meal, arapcaBoyut: 24)
                }
                adim(5, "Eller açılıp dua edilir") {
                    Text("Dua, “Sübhâne rabbike” âyetleriyle (Sâffât 37:180–182) bitirilip eller yüze sürülür.")
                        .metinYazi(15)
                }
            }
            .padding()
        }
        .temaZemini(tema)
        .navigationTitle("Tesbihat sırası")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func adim<I: View>(_ no: Int, _ baslik: String, @ViewBuilder _ icerik: () -> I) -> some View {
        Kart {
            HStack(alignment: .firstTextBaseline) {
                Text("\(no)")
                    .metinYazi(13, .bold)
                    .foregroundStyle(tema.vurgu)
                    .frame(width: 24, height: 24)
                    .background(tema.vurgu.opacity(0.12), in: Circle())
                Text(baslik).metinYazi(15, .semibold)
            }
            icerik()
        }
    }
}
