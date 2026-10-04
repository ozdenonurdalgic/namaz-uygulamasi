import SwiftUI

/// Pozun noktalarını SwiftUI animasyonuna açan vektör; duruşlar arasında yumuşak geçiş sağlar.
struct PozVektoru: VectorArithmetic {
    var d: [Double]

    static var zero: PozVektoru { PozVektoru(d: []) }

    private static func birlestir(_ a: PozVektoru, _ b: PozVektoru, _ f: (Double, Double) -> Double) -> PozVektoru {
        if a.d.isEmpty { return PozVektoru(d: b.d.map { f(0, $0) }) }
        if b.d.isEmpty { return a }
        return PozVektoru(d: zip(a.d, b.d).map(f))
    }

    static func + (a: PozVektoru, b: PozVektoru) -> PozVektoru { birlestir(a, b, +) }
    static func - (a: PozVektoru, b: PozVektoru) -> PozVektoru { birlestir(a, b, -) }
    mutating func scale(by rhs: Double) { d = d.map { $0 * rhs } }
    var magnitudeSquared: Double { d.reduce(0) { $0 + $1 * $1 } }
}

/// Namaz duruşunu seccade üzerinde gösteren figür. Birden çok poz verilirse
/// (ör. selamda sağ–sol) aralarında sürekli gidip gelir.
struct Figur: View {
    let pozlar: [Poz]
    var onden = false
    var kadin = false
    var vurgu: Set<Bolge> = []

    @Environment(\.tema) private var tema
    @State private var sira = 0

    private var gecerli: Poz { pozlar[sira % pozlar.count] }

    var body: some View {
        FigurCizimi(animatableData: PozVektoru(d: gecerli.vektor), onden: onden, kadin: kadin, vurgu: vurgu, tema: tema)
            .animation(.spring(duration: 0.7), value: gecerli)
            .aspectRatio(1, contentMode: .fit)
            .overlay(alignment: .top) {
                if let e = gecerli.etiket {
                    Text(e)
                        .metinYazi(13, .semibold)
                        .foregroundStyle(tema.vurgu)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(tema.vurgu.opacity(0.12), in: Capsule())
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.3), value: gecerli.etiket)
            .accessibilityHidden(true)
            .task(id: pozlar) {
                sira = 0
                guard pozlar.count > 1 else { return }
                while !Task.isCancelled {
                    // Yana bakış daha uzun tutulur, kıbleye dönüş kısa.
                    try? await Task.sleep(for: .seconds(gecerli.etiket == nil ? 1.0 : 1.8))
                    sira += 1
                }
            }
    }
}

/// Bir hareketin figürü; erkek/kadın ve yandan/karşıdan ayarını kendisi okur.
struct HareketFiguru: View {
    let poz: PozAdi
    @AppStorage(Anahtar.kadin) private var kadin = false
    @AppStorage(Anahtar.onden) private var onden = false
    var body: some View {
        Figur(pozlar: PozKutuphanesi.pozlar(poz, kadin: kadin, onden: onden), onden: onden, kadin: kadin)
    }
}

/// Erkek/kadın ve yandan/karşıdan seçicisi.
struct FigurSecici: View {
    var gorunusSec = true
    @AppStorage(Anahtar.kadin) private var kadin = false
    @AppStorage(Anahtar.onden) private var onden = false
    var body: some View {
        HStack(spacing: 10) {
            Picker("Kişi", selection: $kadin) {
                Text("Erkek").tag(false)
                Text("Kadın").tag(true)
            }
            if gorunusSec {
                Picker("Görünüş", selection: $onden) {
                    Text("Yandan").tag(false)
                    Text("Karşıdan").tag(true)
                }
            }
        }
        .pickerStyle(.segmented)
    }
}

private struct FigurCizimi: View, Animatable {
    var animatableData: PozVektoru
    let onden: Bool
    let kadin: Bool
    let vurgu: Set<Bolge>
    let tema: Tema

    var body: some View {
        Canvas { ctx, boyut in
            guard animatableData.d.count == Poz.noktaSayisi * 2 + 2 else { return }
            Cizici(ctx: ctx, boyut: boyut, poz: Poz(animatableData.d), onden: onden, kadin: kadin, vurgu: vurgu, tema: tema).ciz()
        }
    }
}

/// Figürü Canvas'a çizer. Yandan görünüşte uzak kol ve bacak soluk çizilir.
private struct Cizici {
    let ctx: GraphicsContext
    let boyut: CGSize
    let poz: Poz
    let onden: Bool
    let kadin: Bool
    let vurgu: Set<Bolge>
    let tema: Tema

    private static let su = Color(hex: 0x2E9BDB)
    private let kolK: CGFloat = 6.5

    private var o: CGFloat { min(boyut.width, boyut.height) / 100 }
    private var ana: Color { vurgu.isEmpty ? tema.vurgu : tema.vurgu.mix(with: tema.kart, by: 0.7) }
    private var uzak: Color { tema.vurgu.mix(with: tema.kart, by: vurgu.isEmpty ? 0.5 : 0.82) }
    private var govdeK: CGFloat { kadin ? 17 : 12 }
    private var bacakK: CGFloat { kadin ? 14 : 8.5 }
    private var r: CGFloat { 8 * o }

    private func m(_ q: CGPoint) -> CGPoint {
        CGPoint(x: boyut.width / 2 + (q.x - 50) * o, y: boyut.height / 2 + (q.y - 50) * o)
    }
    private func m(_ e: Eklem) -> CGPoint { m(poz(e)) }
    private func ara(_ a: Eklem, _ b: Eklem, _ t: CGFloat) -> CGPoint {
        let (p, q) = (poz(a), poz(b))
        return m(CGPoint(x: p.x + (q.x - p.x) * t, y: p.y + (q.y - p.y) * t))
    }

    private func cizgi(_ noktalar: [CGPoint], _ kalinlik: CGFloat, _ renk: Color) {
        var yol = Path()
        yol.addLines(noktalar)
        ctx.stroke(yol, with: .color(renk), style: StrokeStyle(lineWidth: kalinlik * o, lineCap: .round, lineJoin: .round))
    }
    private func cizgi(_ e: [Eklem], _ kalinlik: CGFloat, _ renk: Color) { cizgi(e.map(m), kalinlik, renk) }

    private func daire(_ merkez: CGPoint, _ yaricap: CGFloat, _ renk: Color) {
        ctx.fill(Path(ellipseIn: CGRect(x: merkez.x - yaricap, y: merkez.y - yaricap, width: 2 * yaricap, height: 2 * yaricap)),
                 with: .color(renk))
    }

    func ciz() {
        if vurgu.isEmpty {
            let z = m(CGPoint(x: 50, y: 97.5))
            ctx.fill(Path(roundedRect: CGRect(x: z.x - 38 * o, y: z.y - 2 * o, width: 76 * o, height: 4 * o), cornerRadius: 2 * o),
                     with: .color(tema.vurgu.opacity(0.22)))
        }
        if onden {
            bacak(a: true, renk: ana)
            bacak(a: false, renk: ana)
            govde()
            bas()
            kol(a: true, renk: ana, ayir: true)
            kol(a: false, renk: ana, ayir: true)
        } else {
            kol(a: false, renk: uzak, ayir: false)
            if !kadin { bacak(a: false, renk: uzak) }
            govde()
            bacak(a: true, renk: ana)
            bas()
            kol(a: true, renk: ana, ayir: true)
        }
        vurgulari()
        gozler()
    }

    private func kol(a: Bool, renk: Color, ayir: Bool) {
        let e: [Eklem] = a ? [.omuzA, .dirsekA, .elA] : [.omuzB, .dirsekB, .elB]
        if ayir { cizgi(e, kolK + 4, tema.kart) }
        cizgi(e, kolK, renk)
        daire(m(e[2]), 3.2 * o, renk)
    }

    private func bacak(a: Bool, renk: Color) {
        cizgi(a ? [.kalcaA, .dizA, .bilekA, .parmakA] : [.kalcaB, .dizB, .bilekB, .parmakB], bacakK, renk)
    }

    private func govde() {
        cizgi([.omuzA, .omuzB], kolK + 2, ana)
        cizgi([.kalcaA, .kalcaB], bacakK, ana)
        cizgi([.boyun, .kalca], govdeK, ana)
    }

    private var yonRad: Double { poz.yon * .pi / 180 }
    private var yuzGorunur: Bool { cos(yonRad) > -0.35 && poz.egim < 1.1 }
    private var yuzMerkezi: CGPoint {
        let b = m(.bas)
        return CGPoint(x: b.x + r * 0.5 * sin(yonRad), y: b.y + r * (0.05 + 0.25 * poz.egim))
    }

    /// Başörtüsünün içindeki yüz; profilde daralır ki tek büyük göz gibi görünmesin.
    private func yuzBoslugu(_ renk: Color, buyut: CGFloat = 0) {
        let g = r * (0.66 + buyut) * (0.42 + 0.58 * abs(cos(yonRad)))
        let y = r * (0.7 + buyut)
        let c = yuzMerkezi
        ctx.fill(Path(ellipseIn: CGRect(x: c.x - g, y: c.y - y, width: 2 * g, height: 2 * y)), with: .color(renk))
    }

    private func bas() {
        let b = m(.bas)
        if kadin {
            // Başörtüsü: baştan boyna inen yuvarlak uçlu kalın çizgi, içinde yüz.
            cizgi([.bas, .boyun], 17.5, vurgu.isEmpty ? tema.ortu : tema.ortu.mix(with: tema.kart, by: 0.7))
            if yuzGorunur { yuzBoslugu(tema.kart) }
        } else {
            daire(b, r, ana)
            if abs(sin(yonRad)) > 0.6, cos(yonRad) > -0.6 {
                daire(CGPoint(x: b.x + r * 0.92 * sin(yonRad), y: b.y + r * (0.15 + 0.45 * poz.egim)), r * 0.26, ana)
            }
        }
    }

    /// Gözler başın dönüşüne göre yerleşir: karşıdan iki, profilden bir, arkadan hiç.
    private func gozler() {
        guard poz.egim < 1.1 else { return }
        let b = m(.bas)
        let renk: Color = kadin ? (vurgu.contains(.yuz) ? .white : tema.vurgu) : tema.kart
        for fark in [-32.0, 32.0] {
            let a = (poz.yon + fark) * .pi / 180
            guard cos(a) > 0.05 else { continue }
            let x = b.x + r * (kadin ? 0.64 : 0.78) * sin(a)
            let y = b.y + r * (-0.02 + 0.5 * poz.egim)
            daire(CGPoint(x: x, y: y), r * 0.14, renk)
        }
    }

    private func vurgulari() {
        let su = Cizici.su
        let b = m(.bas)
        func parlat(_ n: [CGPoint], _ k: CGFloat) {
            cizgi(n, k + 5, su.opacity(0.25))
            cizgi(n, k, su)
        }
        for bolge in vurgu {
            switch bolge {
            case .eller:
                for (d, e) in [(Eklem.dirsekA, Eklem.elA), (.dirsekB, .elB)] {
                    parlat([ara(d, e, 0.65), m(e)], kolK + 1)
                    daire(m(e), 4.2 * o, su)
                }
            case .sagKol, .solKol:
                let (s, d, e): (Eklem, Eklem, Eklem) = bolge == .sagKol ? (.omuzA, .dirsekA, .elA) : (.omuzB, .dirsekB, .elB)
                parlat([ara(s, d, 0.8), m(d), m(e)], kolK + 1.5)
                daire(m(e), 4.2 * o, su)
            case .sagAyak, .solAyak:
                let (d, bi, p): (Eklem, Eklem, Eklem) = bolge == .sagAyak ? (.dizA, .bilekA, .parmakA) : (.dizB, .bilekB, .parmakB)
                parlat([ara(d, bi, 0.7), m(bi), m(p)], 7)
            case .yuz:
                if kadin { yuzBoslugu(su, buyut: 0.04) } else { daire(b, r * 0.95, su) }
            case .agiz:
                let y = b.y + r * 0.5
                parlat([CGPoint(x: yuzMerkezi.x - r * 0.3, y: y), CGPoint(x: yuzMerkezi.x + r * 0.3, y: y)], 2.2)
            case .burun:
                let c = CGPoint(x: yuzMerkezi.x, y: b.y + r * 0.22)
                daire(c, r * 0.45, su.opacity(0.3))
                daire(c, r * 0.24, su)
            case .bas:
                var yay = Path()
                yay.addArc(center: b, radius: r * (kadin ? 1.1 : 1.0), startAngle: .degrees(200), endAngle: .degrees(340), clockwise: false)
                ctx.stroke(yay, with: .color(su), style: StrokeStyle(lineWidth: 3.5 * o, lineCap: .round))
            case .kulakBoyun:
                let k = r * (kadin ? 1.1 : 1.0)
                daire(CGPoint(x: b.x - k, y: b.y + r * 0.1), r * 0.3, su)
                daire(CGPoint(x: b.x + k, y: b.y + r * 0.1), r * 0.3, su)
                parlat([ara(.bas, .boyun, 0.75), m(.boyun)], 5)
            }
        }
    }
}

#Preview {
    VStack {
        HStack {
            ForEach([PozAdi.kiyam, .ruku, .secde, .oturus], id: \.self) {
                Figur(pozlar: PozKutuphanesi.pozlar($0, kadin: false, onden: false))
            }
        }
        HStack {
            ForEach([PozAdi.tekbir, .ruku, .secde, .selam], id: \.self) {
                Figur(pozlar: PozKutuphanesi.pozlar($0, kadin: true, onden: true), onden: true, kadin: true)
            }
        }
    }
    .padding()
}
