import Foundation
import CoreGraphics

/// Figürün iskeleti. Noktalar 100×100'lük kutuda, y aşağı doğru; zemin y≈95.
///
/// A tarafı kişinin sağıdır: yandan görünüşte (yüz sağa, kıbleye) izleyiciye yakın taraf,
/// karşıdan görünüşte ekranın solu. `yon` başın dönüşüdür (derece): 0 izleyiciye bakar,
/// 90 ekranın sağına, -90 soluna, 180 arkasını döner. `egim` başın öne eğilmesidir (0…1.2).
struct Poz: Equatable {
    var p: [CGPoint]
    var yon: Double
    var egim: Double
    /// Figürün üstünde gösterilecek kısa yazı (ör. "Sağa").
    var etiket: String? = nil

    static let noktaSayisi = 17

    var vektor: [Double] { p.flatMap { [Double($0.x), Double($0.y)] } + [yon, egim] }

    init(p: [CGPoint], yon: Double, egim: Double) {
        (self.p, self.yon, self.egim) = (p, yon, egim)
    }

    func etiketli(_ e: String) -> Poz {
        var k = self
        k.etiket = e
        return k
    }

    init(_ v: [Double]) {
        let n = Poz.noktaSayisi
        p = (0..<n).map { CGPoint(x: v[2 * $0], y: v[2 * $0 + 1]) }
        yon = v[2 * n]
        egim = v[2 * n + 1]
    }

    func callAsFunction(_ e: Eklem) -> CGPoint { p[e.rawValue] }
}

enum Eklem: Int {
    case bas, boyun, kalca
    case omuzA, dirsekA, elA, kalcaA, dizA, bilekA, parmakA
    case omuzB, dirsekB, elB, kalcaB, dizB, bilekB, parmakB
}

/// Bir tarafın kol ve bacak noktaları.
struct Taraf {
    var omuz, dirsek, el, kalca, diz, bilek, parmak: CGPoint

    func kaydir(_ dx: CGFloat, _ dy: CGFloat = 0) -> Taraf {
        let k = { (q: CGPoint) in CGPoint(x: q.x + dx, y: q.y + dy) }
        return Taraf(omuz: k(omuz), dirsek: k(dirsek), el: k(el), kalca: k(kalca), diz: k(diz), bilek: k(bilek), parmak: k(parmak))
    }

    var aynali: Taraf {
        let a = { (q: CGPoint) in CGPoint(x: 100 - q.x, y: q.y) }
        return Taraf(omuz: a(omuz), dirsek: a(dirsek), el: a(el), kalca: a(kalca), diz: a(diz), bilek: a(bilek), parmak: a(parmak))
    }

    var noktalar: [CGPoint] { [omuz, dirsek, el, kalca, diz, bilek, parmak] }
}

private func n(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }

private func poz(_ bas: CGPoint, _ boyun: CGPoint, _ kalca: CGPoint, a: Taraf, b: Taraf, yon: Double, egim: Double = 0) -> Poz {
    Poz(p: [bas, boyun, kalca] + a.noktalar + b.noktalar, yon: yon, egim: egim)
}

/// Yandan: uzak taraf verilmezse yakın tarafın biraz gerisine konur.
private func yan(_ bas: CGPoint, _ boyun: CGPoint, _ kalca: CGPoint, _ a: Taraf, uzak: Taraf? = nil, yon: Double = 90, egim: Double = 0) -> Poz {
    poz(bas, boyun, kalca, a: a, b: uzak ?? a.kaydir(-2.5, -0.5), yon: yon, egim: egim)
}

/// Karşıdan: B tarafı verilmezse A'nın aynası olur.
private func on(_ bas: CGPoint, _ boyun: CGPoint, _ kalca: CGPoint, _ a: Taraf, b: Taraf? = nil, yon: Double = 0, egim: Double = 0) -> Poz {
    poz(bas, boyun, kalca, a: a, b: b ?? a.aynali, yon: yon, egim: egim)
}

private func t(_ omuz: CGPoint, _ dirsek: CGPoint, _ el: CGPoint, _ kalca: CGPoint, _ diz: CGPoint, _ bilek: CGPoint, _ parmak: CGPoint) -> Taraf {
    Taraf(omuz: omuz, dirsek: dirsek, el: el, kalca: kalca, diz: diz, bilek: bilek, parmak: parmak)
}

enum PozAdi: String {
    case ayakta, tekbir, kiyam, ruku, secde, oturus, selam, abdest
}

/// Bütün duruşlar: erkek/kadın × yandan/karşıdan. Selam iki pozdur (sağ, sol).
enum PozKutuphanesi {
    static func pozlar(_ ad: PozAdi, kadin: Bool, onden: Bool) -> [Poz] {
        switch (onden, kadin) {
        case (false, false): yanErkek(ad)
        case (false, true): yanKadin(ad)
        case (true, false): onErkek(ad)
        case (true, true): onKadin(ad)
        }
    }

    /// Selam döngüsü: kıble → sağ → kıble → sol. Baş her seferinde önden geçer.
    private static func selam(_ oturus: (Double) -> Poz, kible: Double, sag: Double, sol: Double) -> [Poz] {
        [oturus(kible), oturus(sag).etiketli("Sağa selam"), oturus(kible), oturus(sol).etiketli("Sola selam")]
    }

    // MARK: Yandan

    private static let ayakYan = t(n(50, 25), n(51, 40), n(52, 53), n(50, 56), n(50, 75), n(50, 92), n(58, 93))
    private static func ayaktaYan(_ dirsek: CGPoint, _ el: CGPoint, uzak: (CGPoint, CGPoint)? = nil) -> Poz {
        var a = ayakYan
        (a.dirsek, a.el) = (dirsek, el)
        var b = a.kaydir(-2.5, -0.5)
        if let uzak { (b.dirsek, b.el) = uzak }
        return yan(n(50, 13), n(50, 21), n(50, 55), a, uzak: b)
    }

    private static func yanErkek(_ ad: PozAdi) -> [Poz] {
        switch ad {
        case .ayakta, .abdest: [ayaktaYan(n(51, 40), n(52, 53))]
        case .tekbir: [ayaktaYan(n(56, 31), n(49, 16))]
        case .kiyam: [ayaktaYan(n(54, 39), n(57, 50), uzak: (n(52, 39), n(56, 49)))]
        case .ruku:
            [yan(n(84, 55), n(78, 54), n(44, 55),
                 t(n(74, 54), n(62, 63), n(50, 70), n(44, 56), n(46, 74), n(46, 92), n(54, 93)), egim: 0.8)]
        case .secde:
            [yan(n(67, 88), n(60, 88), n(32, 74),
                 t(n(56, 85), n(59, 91), n(63, 95), n(32, 75), n(38, 94), n(20, 93), n(15, 94)), egim: 1)]
        case .oturus: [oturusErkekYan(yon: 90)]
        case .selam: selam(oturusErkekYan, kible: 90, sag: 0, sol: 180)
        }
    }

    /// Sol ayak yatık, üstüne oturulur; sağ ayak dik, parmaklar kıbleye.
    private static func oturusErkekYan(yon: Double) -> Poz {
        yan(n(45, 43), n(44, 51), n(42, 85),
            t(n(44, 55), n(48, 70), n(57, 86), n(42, 86), n(60, 93), n(41, 88), n(43, 95)),
            uzak: t(n(42, 55), n(46, 70), n(55, 86), n(40, 86), n(58, 93), n(43, 94), n(35, 95)),
            yon: yon)
    }

    private static func yanKadin(_ ad: PozAdi) -> [Poz] {
        switch ad {
        case .ayakta, .abdest: [ayaktaYan(n(51, 40), n(52, 53))]
        case .tekbir: [ayaktaYan(n(57, 37), n(57, 26))]
        case .kiyam: [ayaktaYan(n(52, 42), n(56, 33), uzak: (n(50, 42), n(55, 34)))]
        case .ruku:
            [yan(n(80, 49), n(75, 50), n(46, 55),
                 t(n(72, 51), n(61, 60), n(51, 69), n(46, 56), n(48, 74), n(48, 92), n(56, 93)), egim: 0.7)]
        case .secde:
            [yan(n(64, 89), n(57, 89), n(30, 81),
                 t(n(53, 88), n(55, 94), n(61, 95), n(30, 82), n(37, 94), n(20, 93), n(15, 94)), egim: 1)]
        case .oturus: [oturusKadinYan(yon: 90)]
        case .selam: selam(oturusKadinYan, kible: 90, sag: 0, sol: 180)
        }
    }

    /// Ayaklar sağ yana çıkarılıp yere oturulur.
    private static func oturusKadinYan(yon: Double) -> Poz {
        yan(n(46, 48), n(45, 56), n(44, 88),
            t(n(45, 60), n(48, 75), n(57, 88), n(44, 89), n(62, 93), n(46, 95), n(39, 95)),
            yon: yon)
    }

    // MARK: Karşıdan

    private static let ayakOn = t(n(41, 25), n(39, 40), n(39, 54), n(44, 56), n(44, 75), n(44, 92), n(41, 95))
    private static func ayaktaOn(_ dirsek: CGPoint, _ el: CGPoint) -> Poz {
        var a = ayakOn
        (a.dirsek, a.el) = (dirsek, el)
        return on(n(50, 13), n(50, 21), n(50, 55), a)
    }

    private static func onErkek(_ ad: PozAdi) -> [Poz] {
        switch ad {
        case .ayakta: [ayaktaOn(n(39, 40), n(39, 54))]
        case .abdest: [ayaktaOn(n(35, 39), n(30, 52))]
        case .tekbir: [ayaktaOn(n(31, 31), n(37, 14))]
        case .kiyam: [ayaktaOn(n(39, 41), n(47, 51))]
        case .ruku:
            [on(n(50, 57), n(50, 51), n(50, 45),
                t(n(39, 50), n(38, 62), n(43, 73), n(45, 50), n(44, 74), n(44, 92), n(41, 95)), egim: 1.15)]
        case .secde:
            [on(n(50, 87), n(50, 81), n(50, 62),
                t(n(40, 79), n(30, 87), n(35, 95), n(45, 63), n(44, 82), n(45, 86), n(45, 88)), egim: 1.2)]
        case .oturus: [oturusErkekOn(yon: 0)]
        case .selam: selam(oturusErkekOn, kible: 0, sag: -80, sol: 80)
        }
    }

    private static func oturusErkekOn(yon: Double) -> Poz {
        on(n(50, 40), n(50, 48), n(50, 82),
           t(n(41, 52), n(38, 67), n(42, 85), n(45, 84), n(42, 93), n(44, 94), n(46, 94)), yon: yon)
    }

    private static func onKadin(_ ad: PozAdi) -> [Poz] {
        switch ad {
        case .ayakta: [ayaktaOn(n(39, 40), n(39, 54))]
        case .abdest: [ayaktaOn(n(35, 39), n(30, 52))]
        case .tekbir: [ayaktaOn(n(33, 36), n(38, 25))]
        case .kiyam: [ayaktaOn(n(40, 39), n(48, 34))]
        case .ruku:
            [on(n(50, 54), n(50, 48), n(50, 44),
                t(n(40, 48), n(39, 60), n(43, 71), n(45, 50), n(44, 74), n(44, 92), n(41, 95)), egim: 1.15)]
        case .secde:
            [on(n(50, 88), n(50, 82), n(50, 70),
                t(n(41, 82), n(35, 93), n(41, 95), n(45, 71), n(44, 85), n(45, 88), n(45, 90)), egim: 1.2)]
        case .oturus: [oturusKadinOn(yon: 0)]
        case .selam: selam(oturusKadinOn, kible: 0, sag: -80, sol: 80)
        }
    }

    /// Ayaklar kişinin sağına (ekranın soluna) çıkar.
    private static func oturusKadinOn(yon: Double) -> Poz {
        on(n(50, 44), n(50, 52), n(50, 86),
           t(n(41, 56), n(38, 71), n(42, 86), n(45, 88), n(37, 93), n(27, 94), n(21, 95)),
           b: t(n(59, 56), n(62, 71), n(58, 86), n(55, 88), n(62, 93), n(42, 95), n(34, 95)),
           yon: yon)
    }
}
