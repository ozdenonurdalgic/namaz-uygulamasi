import SwiftUI
import UIKit
import CoreText

// MARK: - Tema

/// Uygulama teması: renk şeması, vurgu, zemin ve kart rengi.
enum Tema: String, CaseIterable, Identifiable {
    case sistem, kagit, zumrut, iznik, gul, gece, lacivert, kahve
    var id: String { rawValue }

    var ad: String {
        switch self {
        case .sistem: "Sistem"
        case .kagit: "Kâğıt"
        case .zumrut: "Zümrüt"
        case .iznik: "İznik"
        case .gul: "Gül"
        case .gece: "Gece"
        case .lacivert: "Lacivert"
        case .kahve: "Kahve"
        }
    }

    /// nil: telefonun açık/koyu ayarına uyar.
    var sema: ColorScheme? {
        switch self {
        case .sistem: nil
        case .gece, .lacivert, .kahve: .dark
        default: .light
        }
    }

    var vurgu: Color {
        switch self {
        case .sistem: Color(hex: 0x1E7A5A)
        case .kagit: Color(hex: 0x8A5A2B)
        case .zumrut: Color(hex: 0x1E7A5A)
        case .iznik: Color(hex: 0x1F6F8B)
        case .gul: Color(hex: 0xB0476A)
        case .gece: Color(hex: 0xD9B45A)
        case .lacivert: Color(hex: 0x7FB3E6)
        case .kahve: Color(hex: 0xE0A458)
        }
    }

    /// Figürdeki başörtüsü rengi; vurgudan ayrışsın diye farklı bir ton.
    var ortu: Color {
        switch self {
        case .sistem, .zumrut: Color(hex: 0x8E5BA8)
        case .kagit: Color(hex: 0x3F6E8C)
        case .iznik: Color(hex: 0xB5533C)
        case .gul: Color(hex: 0x5B6FA8)
        case .gece: Color(hex: 0x9C7CC8)
        case .lacivert: Color(hex: 0xD98BA0)
        case .kahve: Color(hex: 0x8FB8A0)
        }
    }

    var zemin: Color {
        switch self {
        case .sistem: Color(uiColor: .systemGroupedBackground)
        case .kagit: Color(hex: 0xF5EEDC)
        case .zumrut: Color(hex: 0xEAF4EE)
        case .iznik: Color(hex: 0xEAF4F6)
        case .gul: Color(hex: 0xFAEFF1)
        case .gece: Color(hex: 0x0E1117)
        case .lacivert: Color(hex: 0x0F1B2E)
        case .kahve: Color(hex: 0x1E1612)
        }
    }

    var kart: Color {
        switch self {
        case .sistem: Color(uiColor: .secondarySystemGroupedBackground)
        case .kagit: Color(hex: 0xFFFAEE)
        case .gece: Color(hex: 0x1A1F2B)
        case .lacivert: Color(hex: 0x18284A)
        case .kahve: Color(hex: 0x2B201A)
        default: .white
        }
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
}

private struct TemaAnahtari: EnvironmentKey { static let defaultValue = Tema.sistem }

extension EnvironmentValues {
    var tema: Tema {
        get { self[TemaAnahtari.self] }
        set { self[TemaAnahtari.self] = newValue }
    }
}

/// Bağ uygulamasının içinde çalışırken Ayarlar'daki "İleri seviyeyi aç" düğmesi buna bağlanır.
/// Tek başına Namaz uygulamasında nil'dir ve düğme görünmez.
struct IleriSeviyeEylemi {
    let ac: () -> Void
}

private struct IleriSeviyeAnahtari: EnvironmentKey { static let defaultValue: IleriSeviyeEylemi? = nil }

extension EnvironmentValues {
    var ileriSeviye: IleriSeviyeEylemi? {
        get { self[IleriSeviyeAnahtari.self] }
        set { self[IleriSeviyeAnahtari.self] = newValue }
    }
}

// MARK: - Fontlar

/// Arapça metin fontu. Sistem fontu dışındakiler Fontlar/ klasöründen yüklenir (OFL lisanslı).
enum ArapcaFont: String, CaseIterable, Identifiable {
    case amiriQuran, amiri, scheherazade, noto, lateef, reemKufi, geeza
    var id: String { rawValue }

    var ad: String {
        switch self {
        case .amiriQuran: "Amiri Kur'an"
        case .amiri: "Amiri"
        case .scheherazade: "Scheherazade"
        case .noto: "Noto Nesih"
        case .lateef: "Lateef"
        case .reemKufi: "Reem Kûfî"
        case .geeza: "Geeza (sistem)"
        }
    }

    private var psAdi: String {
        switch self {
        case .amiriQuran: "AmiriQuran-Regular"
        case .amiri: "Amiri-Regular"
        case .scheherazade: "ScheherazadeNew-Regular"
        case .noto: "NotoNaskhArabic-Regular"
        case .lateef: "Lateef-Regular"
        case .reemKufi: "ReemKufi"
        case .geeza: "GeezaPro"
        }
    }

    /// Bazı fontlar aynı puntoda küçük görünür; göz boyutunu eşitler.
    private var olcek: CGFloat {
        switch self {
        case .lateef: 1.3
        case .scheherazade: 1.1
        case .reemKufi, .geeza: 0.9
        default: 1
        }
    }

    func font(_ boyut: CGFloat) -> Font { .custom(psAdi, size: boyut * olcek) }

    /// Açık tenvin (ٗ ٞ ٖ) işareti olmayan fontlarda bunlar standart tenvine çevrilir, yoksa kaybolur.
    func metin(_ s: String) -> String {
        switch self {
        case .amiri, .scheherazade, .noto, .lateef: s
        default: s.replacingOccurrences(of: "\u{0657}", with: "\u{064B}")
            .replacingOccurrences(of: "\u{065E}", with: "\u{064C}")
            .replacingOccurrences(of: "\u{0656}", with: "\u{064D}")
        }
    }
}

/// Türkçe metin (okunuş, meal, arayüz) fontu.
enum MetinFont: String, CaseIterable, Identifiable {
    case sistem, yuvarlak, serif, lora, nunito, georgia, avenir, palatino
    var id: String { rawValue }

    var ad: String {
        switch self {
        case .sistem: "Sistem"
        case .yuvarlak: "Yuvarlak"
        case .serif: "New York"
        case .lora: "Lora"
        case .nunito: "Nunito"
        case .georgia: "Georgia"
        case .avenir: "Avenir Next"
        case .palatino: "Palatino"
        }
    }

    func font(_ boyut: CGFloat, _ agirlik: Font.Weight) -> Font {
        switch self {
        case .sistem: .system(size: boyut, weight: agirlik)
        case .yuvarlak: .system(size: boyut, weight: agirlik, design: .rounded)
        case .serif: .system(size: boyut, weight: agirlik, design: .serif)
        case .lora: .custom("Lora-Regular", size: boyut).weight(agirlik)
        case .nunito: .custom("Nunito-Regular", size: boyut).weight(agirlik)
        case .georgia: .custom("Georgia", size: boyut).weight(agirlik)
        case .avenir: .custom("AvenirNext-Regular", size: boyut).weight(agirlik)
        case .palatino: .custom("Palatino-Roman", size: boyut).weight(agirlik)
        }
    }
}

enum Fontlar {
    /// Paketteki .ttf dosyalarını uygulama süreci için kaydeder.
    static func kaydet() {
        for url in Bundle(for: DuaDepo.self).urls(forResourcesWithExtension: "ttf", subdirectory: nil) ?? [] {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }
}

/// Ayar anahtarları tek yerde; @AppStorage her yerde aynı adla okunur.
enum Anahtar {
    static let tema = "tema"
    static let arapcaFont = "arapcaFont"
    static let metinFont = "metinFont"
    static let arapcaOlcek = "arapcaOlcek"
    static let metinOlcek = "metinOlcek"
    static let okunusGoster = "okunusGoster"
    static let mealGoster = "mealGoster"
    static let kadin = "kadin"
    static let onden = "onden"
}

private struct ArapcaYazi: ViewModifier {
    let boyut: CGFloat
    let ortala: Bool
    @AppStorage(Anahtar.arapcaFont) private var font = ArapcaFont.amiriQuran
    @AppStorage(Anahtar.arapcaOlcek) private var olcek = 1.0
    func body(content: Content) -> some View {
        content
            .font(font.font(boyut * olcek))
            .multilineTextAlignment(ortala ? .center : .trailing)
            .frame(maxWidth: .infinity, alignment: ortala ? .center : .trailing)
            .lineSpacing(boyut * olcek * 0.35)
    }
}

private struct MetinYazi: ViewModifier {
    let boyut: CGFloat
    let agirlik: Font.Weight
    @AppStorage(Anahtar.metinFont) private var font = MetinFont.sistem
    @AppStorage(Anahtar.metinOlcek) private var olcek = 1.0
    func body(content: Content) -> some View {
        content.font(font.font(boyut * olcek, agirlik))
    }
}

extension View {
    func arapcaYazi(_ boyut: CGFloat = 28, ortala: Bool = false) -> some View {
        modifier(ArapcaYazi(boyut: boyut, ortala: ortala))
    }
    func metinYazi(_ boyut: CGFloat = 17, _ agirlik: Font.Weight = .regular) -> some View {
        modifier(MetinYazi(boyut: boyut, agirlik: agirlik))
    }
}
