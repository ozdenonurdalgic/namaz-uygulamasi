#!/usr/bin/env python3
"""Namaz/Veri altındaki sureler, namaz_dualari ve tesbihat json dosyalarını üretir.

Sûreler (Fâtiha + Amme cüzü) Ezber uygulamasının verisinden alınır; meal
orada Claude'un kendi çevirisidir. Okunuş, transliterasyondaki özel harfler
sadeleştirilerek düz Türkçe harflere çevrilir.
"""
import json
import pathlib

KOK = pathlib.Path(__file__).resolve().parent.parent
EZBER = KOK.parent / "ezber-uygulamasi"
CIKTI = KOK / "Namaz" / "Veri"

HARF = str.maketrans({
    "ḥ": "h", "ḫ": "h", "ḳ": "k", "ṣ": "s", "ŝ": "s", "ṭ": "t",
    "ẕ": "z", "ż": "z", "ḍ": "d", "`": "'",
})


def sade(okunus: str) -> str:
    s = okunus.translate(HARF).replace("-", "").strip()
    if not s:
        return s
    ilk = {"i": "İ", "ı": "I"}.get(s[0], s[0].upper())
    return ilk + s[1:]


def sureler():
    hepsi = json.loads((EZBER / "Ezber/Veri/sureler.json").read_text())
    secilen = [s for s in hepsi if s["no"] == 1 or s["no"] >= 78]
    for s in secilen:
        for a in s["ayetler"]:
            a["okunus"] = sade(a["okunus"])
    return secilen


def arapca(sure, ayet):
    for satir in (EZBER / "arac/arapca.txt").read_text().splitlines():
        s, a, metin = satir.split("|", 2)
        if int(s) == sure and int(a) == ayet:
            return metin
    raise KeyError((sure, ayet))


def meal(sure, ayet):
    for satir in (EZBER / f"arac/meal/{sure:03d}.txt").read_text().splitlines():
        s, a, metin = satir.split("|", 2)
        if int(s) == sure and int(a) == ayet:
            return metin
    raise KeyError((sure, ayet))


def dualar():
    rabbena_atina = arapca(2, 201)
    rabbena_atina = " ".join(rabbena_atina.split()[3:])  # "ve minhüm men yekûlü" atılır
    return [
        {
            "id": "subhaneke", "ad": "Sübhaneke",
            "nerede": "Her namazın ilk rekâtında, iftitah tekbirinden sonra.",
            "arapca": "سُبْحَانَكَ اللّٰهُمَّ وَبِحَمْدِكَ وَتَبَارَكَ اسْمُكَ وَتَعَالٰى جَدُّكَ وَلَا اِلٰهَ غَيْرُكَ",
            "okunus": "Sübhânekellâhümme ve bihamdik. Ve tebârakesmük. Ve teâlâ ceddük. Ve lâ ilâhe ğayrük.",
            "meal": "Allah'ım! Seni hamdinle tesbih ederim (eksikliklerden uzak tutarım). Adın mübarektir. Şanın yücedir. Senden başka ilâh yoktur.",
            "not": "Cenaze namazında “ve teâlâ ceddük”ten sonra “ve celle senâük” (övgün yücedir) eklenir.",
        },
        {
            "id": "euzu", "ad": "Eûzü – Besmele",
            "nerede": "Kıyamda Fâtiha'dan önce. Eûzü yalnız ilk rekâtta, besmele her rekâtta okunur.",
            "arapca": "اَعُوذُ بِاللّٰهِ مِنَ الشَّيْطَانِ الرَّجِيمِ ۝ بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيمِ",
            "okunus": "Eûzü billâhi mineşşeytânirracîm. Bismillâhirrahmânirrahîm.",
            "meal": "Kovulmuş şeytandan Allah'a sığınırım. Rahmân, Rahîm Allah'ın adıyla.",
        },
        {
            "id": "ruku", "ad": "Rükû tesbihi",
            "nerede": "Rükûda en az üç kez.",
            "arapca": "سُبْحَانَ رَبِّيَ الْعَظِيمِ",
            "okunus": "Sübhâne rabbiyel azîm.",
            "meal": "Yüce Rabbimi tesbih ederim.",
        },
        {
            "id": "kavme", "ad": "Rükûdan doğrulurken",
            "nerede": "Rükûdan kalkarken birincisi, ayakta dikilince ikincisi söylenir.",
            "arapca": "سَمِعَ اللّٰهُ لِمَنْ حَمِدَهُ ۝ رَبَّنَا لَكَ الْحَمْدُ",
            "okunus": "Semiallâhü limen hamideh. Rabbenâ lekel hamd.",
            "meal": "Allah, Kendisine hamd edeni işitti. Rabbimiz, hamd Sana'dır.",
        },
        {
            "id": "secde", "ad": "Secde tesbihi",
            "nerede": "Her secdede en az üç kez.",
            "arapca": "سُبْحَانَ رَبِّيَ الْاَعْلٰى",
            "okunus": "Sübhâne rabbiyel a'lâ.",
            "meal": "En yüce Rabbimi tesbih ederim.",
        },
        {
            "id": "tahiyyat", "ad": "Ettehiyyâtü",
            "nerede": "Her oturuşta (ka'de) okunur.",
            "arapca": "اَلتَّحِيَّاتُ لِلّٰهِ وَالصَّلَوَاتُ وَالطَّيِّبَاتُ اَلسَّلَامُ عَلَيْكَ اَيُّهَا النَّبِيُّ وَرَحْمَةُ اللّٰهِ وَبَرَكَاتُهُ اَلسَّلَامُ عَلَيْنَا وَعَلٰى عِبَادِ اللّٰهِ الصَّالِحِينَ اَشْهَدُ اَنْ لَا اِلٰهَ اِلَّا اللّٰهُ وَاَشْهَدُ اَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ",
            "okunus": "Ettehiyyâtü lillâhi vessalavâtü vettayyibât. Esselâmü aleyke eyyühen nebiyyü ve rahmetullâhi ve berekâtüh. Esselâmü aleynâ ve alâ ibâdillâhis sâlihîn. Eşhedü en lâ ilâhe illallâh ve eşhedü enne Muhammeden abdühû ve rasûlüh.",
            "meal": "Selamlar, dualar ve güzel sözler Allah içindir. Ey Peygamber! Selam, Allah'ın rahmeti ve bereketleri senin üzerine olsun. Selam bizim ve Allah'ın salih kullarının üzerine olsun. Şahitlik ederim ki Allah'tan başka ilâh yoktur ve şahitlik ederim ki Muhammed O'nun kulu ve elçisidir.",
        },
        {
            "id": "salli", "ad": "Allâhümme salli",
            "nerede": "Son oturuşta Ettehiyyâtü'den sonra.",
            "arapca": "اَللّٰهُمَّ صَلِّ عَلٰى مُحَمَّدٍ وَعَلٰى اٰلِ مُحَمَّدٍ كَمَا صَلَّيْتَ عَلٰى اِبْرَاهِيمَ وَعَلٰى اٰلِ اِبْرَاهِيمَ اِنَّكَ حَمِيدٌ مَجِيدٌ",
            "okunus": "Allâhümme salli alâ Muhammedin ve alâ âli Muhammed. Kemâ salleyte alâ İbrâhîme ve alâ âli İbrâhîm. İnneke hamîdün mecîd.",
            "meal": "Allah'ım! İbrahim'e ve İbrahim'in ailesine salât ettiğin gibi Muhammed'e ve Muhammed'in ailesine de salât et. Şüphesiz Sen övülmeye layıksın, şanı yücesin.",
        },
        {
            "id": "barik", "ad": "Allâhümme bârik",
            "nerede": "Son oturuşta Allâhümme salli'den sonra.",
            "arapca": "اَللّٰهُمَّ بَارِكْ عَلٰى مُحَمَّدٍ وَعَلٰى اٰلِ مُحَمَّدٍ كَمَا بَارَكْتَ عَلٰى اِبْرَاهِيمَ وَعَلٰى اٰلِ اِبْرَاهِيمَ اِنَّكَ حَمِيدٌ مَجِيدٌ",
            "okunus": "Allâhümme bârik alâ Muhammedin ve alâ âli Muhammed. Kemâ bârakte alâ İbrâhîme ve alâ âli İbrâhîm. İnneke hamîdün mecîd.",
            "meal": "Allah'ım! İbrahim'e ve İbrahim'in ailesine bereket verdiğin gibi Muhammed'e ve Muhammed'in ailesine de bereket ver. Şüphesiz Sen övülmeye layıksın, şanı yücesin.",
        },
        {
            "id": "rabbena", "ad": "Rabbenâ duaları",
            "nerede": "Son oturuşta salli-bârik'ten sonra, selamdan önce.",
            "arapca": rabbena_atina + " ۝ " + arapca(14, 41),
            "okunus": "Rabbenâ âtinâ fid dünyâ haseneten ve fil âhirati haseneten ve kınâ azâben nâr. Rabbenağfirlî ve li vâlideyye ve lil mü'minîne yevme yekûmül hisâb.",
            "meal": "Rabbimiz, bize dünyada da iyilik ver, âhirette de iyilik ver ve bizi ateşin azabından koru. " + meal(14, 41).strip('"'),
            "not": "Bakara 2:201 ve İbrâhîm 14:41.",
        },
        {
            "id": "kunut1", "ad": "Kunut duası 1",
            "nerede": "Vitir namazının üçüncü rekâtında, kıraatten sonra tekbir alınıp okunur.",
            "arapca": "اَللّٰهُمَّ اِنَّا نَسْتَعِينُكَ وَنَسْتَغْفِرُكَ وَنَسْتَهْدِيكَ وَنُؤْمِنُ بِكَ وَنَتُوبُ اِلَيْكَ وَنَتَوَكَّلُ عَلَيْكَ وَنُثْنِي عَلَيْكَ الْخَيْرَ كُلَّهُ نَشْكُرُكَ وَلَا نَكْفُرُكَ وَنَخْلَعُ وَنَتْرُكُ مَنْ يَفْجُرُكَ",
            "okunus": "Allâhümme innâ nesteînüke ve nestağfirüke ve nestehdîk. Ve nü'minü bike ve netûbü ileyk. Ve netevekkelü aleyk. Ve nüsnî aleykel hayra küllehû neşkürük. Ve lâ nekfürük. Ve nahleu ve netrükü men yefcürük.",
            "meal": "Allah'ım! Senden yardım isteriz, bağışlanma dileriz, doğru yolu isteriz. Sana inanırız, Sana tövbe ederiz, Sana dayanırız. Bütün iyiliklerle Seni överiz. Sana şükrederiz, nankörlük etmeyiz. Sana karşı geleni bırakır, ondan uzak dururuz.",
        },
        {
            "id": "kunut2", "ad": "Kunut duası 2",
            "nerede": "Kunut duası 1'den hemen sonra.",
            "arapca": "اَللّٰهُمَّ اِيَّاكَ نَعْبُدُ وَلَكَ نُصَلِّي وَنَسْجُدُ وَاِلَيْكَ نَسْعٰى وَنَحْفِدُ نَرْجُو رَحْمَتَكَ وَنَخْشٰى عَذَابَكَ اِنَّ عَذَابَكَ بِالْكُفَّارِ مُلْحِقٌ",
            "okunus": "Allâhümme iyyâke na'büdü ve leke nusallî ve nescüdü ve ileyke nes'â ve nahfid. Nercû rahmeteke ve nahşâ azâbek. İnne azâbeke bil küffâri mülhık.",
            "meal": "Allah'ım! Yalnız Sana kulluk ederiz, yalnız Senin için namaz kılar, secde ederiz. Sana koşar, Sana yöneliriz. Rahmetini umar, azabından korkarız. Şüphesiz Senin azabın inkâr edenlere ulaşacaktır.",
        },
        {
            "id": "selam", "ad": "Selam",
            "nerede": "Namazın sonunda önce sağa, sonra sola.",
            "arapca": "اَلسَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللّٰهِ",
            "okunus": "Esselâmü aleyküm ve rahmetullâh.",
            "meal": "Selam ve Allah'ın rahmeti üzerinize olsun.",
        },
    ]


def tesbihat():
    return {
        "basi": {
            "arapca": "اَللّٰهُمَّ اَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْاِكْرَامِ",
            "okunus": "Allâhümme entesselâmü ve minkesselâm. Tebârakte yâ zel celâli vel ikrâm.",
            "meal": "Allah'ım! Sen Selâm'sın, esenlik Sendendir. Ey celâl ve ikram sahibi, Sen mübareksin.",
        },
        "ayetelkursi": {
            "arapca": arapca(2, 255),
            "okunus": "Allâhü lâ ilâhe illâ hû. Elhayyül kayyûm. Lâ te'huzühû sinetün ve lâ nevm. Lehû mâ fis semâvâti ve mâ fil ard. Men zellezî yeşfeu indehû illâ bi iznih. Ya'lemü mâ beyne eydîhim ve mâ halfehüm. Ve lâ yühîtûne bi şey'in min ilmihî illâ bimâ şâ'. Vesia kürsiyyühüs semâvâti vel ard. Ve lâ yeûdühû hıfzuhümâ. Ve hüvel aliyyül azîm.",
            "meal": meal(2, 255),
        },
        "sonu": {
            "arapca": "لَا اِلٰهَ اِلَّا اللّٰهُ وَحْدَهُ لَا شَرِيكَ لَهُ لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلٰى كُلِّ شَيْءٍ قَدِيرٌ",
            "okunus": "Lâ ilâhe illallâhü vahdehû lâ şerîke leh. Lehül mülkü ve lehül hamdü ve hüve alâ külli şey'in kadîr.",
            "meal": "Allah'tan başka ilâh yoktur; O tektir, ortağı yoktur. Mülk O'nundur, hamd O'nadır ve O her şeye gücü yetendir.",
        },
    }


ANDROID = KOK.parent / "namaz-android" / "app" / "src" / "main" / "assets"


def yaz(ad, veri):
    metin = json.dumps(veri, ensure_ascii=False, indent=1)
    (CIKTI / ad).write_text(metin)
    if ANDROID.is_dir():  # Android sürümü aynı veriyi kullanır
        (ANDROID / ad).write_text(metin)


if __name__ == "__main__":
    CIKTI.mkdir(parents=True, exist_ok=True)
    yaz("sureler.json", sureler())
    yaz("namaz_dualari.json", dualar())
    yaz("tesbihat.json", tesbihat())
    print("tamam")
