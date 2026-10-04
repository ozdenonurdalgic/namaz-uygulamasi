import Foundation
import SwiftUI

/// Kullanıcının kendi eklediği dua.
struct Dua: Codable, Identifiable, Hashable {
    var id = UUID()
    var baslik = ""
    var arapca = ""
    var okunus = ""
    var anlam = ""
    var not = ""
    var tarih = Date()
}

/// Kullanıcı dualarını Belgeler/dualar.json dosyasında saklar.
@Observable
final class DuaDepo {
    private(set) var dualar: [Dua] = []
    private let dosya = URL.documentsDirectory.appending(path: "dualar.json")

    init() {
        if let veri = try? Data(contentsOf: dosya),
           let liste = try? JSONDecoder().decode([Dua].self, from: veri) {
            dualar = liste
        }
    }

    func kaydet(_ dua: Dua) {
        if let i = dualar.firstIndex(where: { $0.id == dua.id }) {
            dualar[i] = dua
        } else {
            dualar.insert(dua, at: 0)
        }
        yaz()
    }

    func sil(_ id: UUID) {
        dualar.removeAll { $0.id == id }
        yaz()
    }

    func sil(at konum: IndexSet) {
        dualar.remove(atOffsets: konum)
        yaz()
    }

    func tasi(from: IndexSet, to: Int) {
        dualar.move(fromOffsets: from, toOffset: to)
        yaz()
    }

    private func yaz() {
        try? JSONEncoder().encode(dualar).write(to: dosya, options: .atomic)
    }
}
