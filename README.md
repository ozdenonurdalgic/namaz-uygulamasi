# Namaz — iOS namaz öğrenme

SwiftUI, çevrimdışı. iOS 18+.

| Sekme | İçerik |
|---|---|
| Namaz | Abdest (yıkanan yer figürde vurgulu), adım adım 2 rekâtlı namaz, 9 hareket; figür erkek/kadın ve yandan/karşıdan |
| Sûreler | 12 namaz duası + Fâtiha ve Amme cüzü (Arapça, Türkçe okunuş, meal) |
| Tesbihat | 33×3 tesbihat sayacı, serbest sayaç, tesbihat sırası (Âyetel Kürsî dahil) |
| Dualarım | Kendi dualarını ekle/düzenle/sil (Belgeler/dualar.json) |
| Ayarlar | 8 tema, 7 Arapça + 8 Türkçe font, yazı boyutu, okunuş/meal gizle |

## Derleme
`bash derle.sh` — derler, "Akşam"a yükler. `project.yml` değişince xcodegen kendisi çalışır.

## Veri
`python3 arac/veri_uret.py` → `Namaz/Veri/*.json`. Sûre metni ve meal `ezber-uygulamasi`ndan alınır;
okunuş transliterasyondan sadeleştirilir. Namaz duaları betiğin içinde.

Fontlar SIL Open Font License: Amiri, Scheherazade New, Noto Naskh Arabic, Lateef, Reem Kufi, Lora, Nunito.
