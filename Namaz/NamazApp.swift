import SwiftUI

@main
struct NamazApp: App {
    @State private var depo = DuaDepo()

    init() { Fontlar.kaydet() }

    var body: some Scene {
        WindowGroup {
            KokGorunum().environment(depo)
        }
    }
}

struct KokGorunum: View {
    @AppStorage(Anahtar.tema) private var tema = Tema.sistem
    @AppStorage("sekme") private var sekme = 0

    var body: some View {
        TabView(selection: $sekme) {
            Tab("Namaz", systemImage: "figure.stand", value: 0) { NamazGorunum() }
            Tab("Sûreler", systemImage: "book", value: 1) { SurelerGorunum() }
            Tab("Tesbihat", systemImage: "circle.dotted.circle", value: 2) { TesbihatGorunum() }
            Tab("Dualarım", systemImage: "hands.and.sparkles", value: 3) { DualarGorunum() }
            Tab("Ayarlar", systemImage: "paintpalette", value: 4) { AyarlarGorunum() }
        }
        .environment(\.tema, tema)
        .tint(tema.vurgu)
        .preferredColorScheme(tema.sema)
    }
}
