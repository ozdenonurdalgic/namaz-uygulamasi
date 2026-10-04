import SwiftUI

/// Kullanıcının kendi dua defteri: ekle, düzenle, sil, sırala.
struct DualarGorunum: View {
    @Environment(DuaDepo.self) private var depo
    @Environment(\.tema) private var tema
    @State private var yeni: Dua?
    @State private var arama = ""

    private var liste: [Dua] {
        let a = arama.trimmingCharacters(in: .whitespaces)
        guard !a.isEmpty else { return depo.dualar }
        return depo.dualar.filter {
            [$0.baslik, $0.okunus, $0.anlam, $0.not].contains { $0.localizedCaseInsensitiveContains(a) }
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if depo.dualar.isEmpty {
                    ContentUnavailableView {
                        Label("Henüz dua yok", systemImage: "book.closed")
                    } description: {
                        Text("Öğrenmek istediğin duaları buraya ekle. Arapça, okunuş ve anlamını yazabilirsin.")
                    } actions: {
                        Button("Dua ekle") { yeni = Dua() }.buttonStyle(.borderedProminent)
                    }
                } else {
                    List {
                        ForEach(liste) { d in
                            NavigationLink(value: d.id) { satir(d) }
                                .listRowBackground(tema.kart)
                        }
                        .onDelete { konum in
                            for i in konum { depo.sil(liste[i].id) }
                        }
                        .onMove(perform: arama.isEmpty ? { depo.tasi(from: $0, to: $1) } : nil)
                    }
                    .searchable(text: $arama, prompt: "Dualarda ara")
                }
            }
            .temaZemini(tema)
            .navigationTitle("Dualarım")
            .navigationDestination(for: UUID.self) { id in KullaniciDuaDetay(id: id) }
            .toolbar {
                if !depo.dualar.isEmpty {
                    ToolbarItem(placement: .topBarLeading) { EditButton() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { yeni = Dua() } label: { Image(systemName: "plus") }
                        .accessibilityLabel("Dua ekle")
                }
            }
            .sheet(item: $yeni) { d in DuaDuzenle(dua: d) }
        }
    }

    private func satir(_ d: Dua) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(d.baslik.isEmpty ? "Adsız dua" : d.baslik).metinYazi(17, .semibold)
            let ozet = d.anlam.isEmpty ? d.okunus : d.anlam
            if !ozet.isEmpty {
                Text(ozet).metinYazi(13).foregroundStyle(.secondary).lineLimit(2)
            }
        }
        .padding(.vertical, 4)
    }
}

private struct KullaniciDuaDetay: View {
    let id: UUID
    @Environment(DuaDepo.self) private var depo
    @Environment(\.tema) private var tema
    @Environment(\.dismiss) private var kapat
    @State private var duzenlenen: Dua?

    var body: some View {
        if let d = depo.dualar.first(where: { $0.id == id }) {
            ScrollView {
                VStack(spacing: 12) {
                    Kart {
                        Text(d.baslik.isEmpty ? "Adsız dua" : d.baslik).metinYazi(22, .bold)
                        MetinBlogu(arapca: d.arapca, okunus: d.okunus, meal: d.anlam)
                    }
                    if !d.not.isEmpty {
                        Kart {
                            Label("Not", systemImage: "note.text").metinYazi(13, .semibold).foregroundStyle(.secondary)
                            Text(d.not).metinYazi(15)
                        }
                    }
                }
                .padding()
            }
            .temaZemini(tema)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                GorunumMenusu()
                Button("Düzenle") { duzenlenen = d }
            }
            .sheet(item: $duzenlenen) { DuaDuzenle(dua: $0) }
        } else {
            ContentUnavailableView("Dua silindi", systemImage: "trash")
        }
    }
}

/// Yeni dua ekleme ve düzenleme formu.
private struct DuaDuzenle: View {
    @State var dua: Dua
    @Environment(DuaDepo.self) private var depo
    @Environment(\.dismiss) private var kapat
    @Environment(\.tema) private var tema
    @State private var silSor = false

    private var yeniMi: Bool { !depo.dualar.contains { $0.id == dua.id } }
    private var bos: Bool {
        [dua.baslik, dua.arapca, dua.okunus, dua.anlam].allSatisfy { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Başlık") {
                    TextField("Ör. Sabah duası", text: $dua.baslik)
                }
                Section("Arapça (isteğe bağlı)") {
                    TextField("Arapça metin", text: $dua.arapca, axis: .vertical)
                        .arapcaYazi(24)
                        .lineLimit(2...8)
                }
                Section("Okunuş") {
                    TextField("Türkçe okunuşu", text: $dua.okunus, axis: .vertical).lineLimit(2...8)
                }
                Section("Anlamı") {
                    TextField("Türkçe anlamı", text: $dua.anlam, axis: .vertical).lineLimit(2...10)
                }
                Section("Not") {
                    TextField("Kaynak, ne zaman okunur…", text: $dua.not, axis: .vertical).lineLimit(1...5)
                }
                if !yeniMi {
                    Section {
                        Button("Duayı sil", role: .destructive) { silSor = true }
                    }
                }
            }
            .metinYazi(16)
            .scrollContentBackground(.hidden)
            .background(tema.zemin.ignoresSafeArea())
            .navigationTitle(yeniMi ? "Yeni dua" : "Düzenle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Vazgeç") { kapat() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Kaydet") { depo.kaydet(dua); kapat() }.disabled(bos)
                }
            }
            .confirmationDialog("Bu dua silinsin mi?", isPresented: $silSor, titleVisibility: .visible) {
                Button("Sil", role: .destructive) { depo.sil(dua.id); kapat() }
            }
        }
        .tint(tema.vurgu)
        .preferredColorScheme(tema.sema)
    }
}
