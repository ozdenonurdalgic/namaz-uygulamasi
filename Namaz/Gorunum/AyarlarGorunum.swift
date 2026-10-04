import SwiftUI

/// Tema, font ve yazı boyutu ayarları; canlı önizlemeli.
struct AyarlarGorunum: View {
    @AppStorage(Anahtar.tema) private var tema = Tema.sistem
    @AppStorage(Anahtar.arapcaFont) private var arapcaFont = ArapcaFont.amiriQuran
    @AppStorage(Anahtar.metinFont) private var metinFont = MetinFont.sistem
    @AppStorage(Anahtar.arapcaOlcek) private var arapcaOlcek = 1.0
    @AppStorage(Anahtar.metinOlcek) private var metinOlcek = 1.0
    @AppStorage(Anahtar.okunusGoster) private var okunusGoster = true
    @AppStorage(Anahtar.mealGoster) private var mealGoster = true

    private let ornek = Veri.sure(112)!.ayetler[0]
    @Environment(\.ileriSeviye) private var ileriSeviye

    var body: some View {
        NavigationStack {
            Form {
                if let ileriSeviye {
                    Section {
                        Button { ileriSeviye.ac() } label: {
                            Label("İleri seviyeyi aç", systemImage: "arrow.up.forward.circle")
                        }
                    } header: {
                        Text("Maneviyat seviyesi")
                    } footer: {
                        Text("İleri seviyede zikir, Kur'an meali ve ezber bölümleri açılır. İstediğin zaman temel seviyeye dönebilirsin.")
                    }
                    .listRowBackground(tema.kart)
                }

                Section("Önizleme") {
                    MetinBlogu(arapca: ornek.arapca, okunus: ornek.okunus, meal: ornek.meal)
                        .padding(.vertical, 6)
                }
                .listRowBackground(tema.kart)

                Section("Tema") {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 72))], spacing: 12) {
                        ForEach(Tema.allCases) { t in TemaKutusu(t: t, secili: t == tema) { withAnimation { tema = t } } }
                    }
                    .padding(.vertical, 6)
                }
                .listRowBackground(tema.kart)

                Section("Arapça yazı") {
                    ForEach(ArapcaFont.allCases) { f in
                        Button { arapcaFont = f } label: {
                            HStack {
                                Text(f.ad).metinYazi(15).foregroundStyle(.primary)
                                Spacer()
                                Text("بِسْمِ اللّٰهِ").font(f.font(24)).foregroundStyle(.primary)
                                Image(systemName: "checkmark").opacity(f == arapcaFont ? 1 : 0)
                            }
                        }
                    }
                    boyutSatiri("Arapça boyutu", $arapcaOlcek)
                }
                .listRowBackground(tema.kart)

                Section("Türkçe yazı") {
                    ForEach(MetinFont.allCases) { f in
                        Button { metinFont = f } label: {
                            HStack {
                                Text(f.ad).font(f.font(17, .regular)).foregroundStyle(.primary)
                                Spacer()
                                Image(systemName: "checkmark").opacity(f == metinFont ? 1 : 0)
                            }
                        }
                    }
                    boyutSatiri("Yazı boyutu", $metinOlcek)
                }
                .listRowBackground(tema.kart)

                Section("Gösterim") {
                    Toggle("Okunuşu göster", isOn: $okunusGoster)
                    Toggle("Meali göster", isOn: $mealGoster)
                }
                .listRowBackground(tema.kart)

                Section {
                    Text("Meal: Ezber uygulamasındaki lafzî çeviri. Fontlar: Amiri, Scheherazade New, Noto Naskh Arabic, Lateef, Reem Kufi, Lora, Nunito (SIL Open Font License).")
                        .metinYazi(12)
                        .foregroundStyle(.secondary)
                }
                .listRowBackground(Color.clear)
            }
            .metinYazi(16)
            .temaZemini(tema)
            .navigationTitle("Ayarlar")
        }
    }

    private func boyutSatiri(_ ad: String, _ deger: Binding<Double>) -> some View {
        VStack(alignment: .leading) {
            HStack {
                Text(ad)
                Spacer()
                Text("%\(Int(deger.wrappedValue * 100))").foregroundStyle(.secondary).monospacedDigit()
            }
            Slider(value: deger, in: 0.7...1.8, step: 0.05) {
                Text(ad)
            } minimumValueLabel: {
                Image(systemName: "textformat.size.smaller")
            } maximumValueLabel: {
                Image(systemName: "textformat.size.larger")
            }
        }
    }
}

private struct TemaKutusu: View {
    let t: Tema
    let secili: Bool
    let sec: () -> Void
    var body: some View {
        Button(action: sec) {
            VStack(spacing: 6) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12).fill(t.zemin)
                    RoundedRectangle(cornerRadius: 6).fill(t.kart).padding(10)
                    Circle().fill(t.vurgu).frame(width: 18, height: 18)
                }
                .frame(height: 56)
                .environment(\.colorScheme, t.sema ?? .light)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(secili ? t.vurgu : .secondary.opacity(0.3), lineWidth: secili ? 3 : 1))
                Text(t.ad).font(.caption).foregroundStyle(.primary)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(t.ad)
        .accessibilityAddTraits(secili ? .isSelected : [])
    }
}
