# Spec: Oynanabilir temel (onaylandı, 2027-01-02)

Jam sonu hâli: `jam-final` etiketi ve `archive/jam-final` dalı. Geliştirme `master` üzerinde yürür.

## Amaç
Jam'de ayrı ayrı yapılmış parçaları (intro, oyuncu, bıçak, 5 bulmaca) baştan sona oynanabilen tek bir akışa bağlamak:
intro → bulmaca 1-5 → bitiş ekranı.

## Mevcut durum
Godot 4.6.1'de, `jam-final` kopyasında tüm sahneler headless yüklenerek ve kod okunarak çıkarıldı.

| # | Sorun | Yer |
|---|---|---|
| 1 | Ana sahne tanımlı değil, oyun F5 ile başlamıyor | `project.godot` |
| 2 | `space` girdisi tanımlı değil; intro ve metin kutusu ilerlemiyor | `project.godot`, `intro.gd`, `textbox.gd` |
| 3 | `misc/` içinde ikinci bir `project.godot` var, Godot klasörü yok sayıyor; intro görselleri ve font yüklenmiyor | `misc/` |
| 4 | Bulmaca sahneleri (`wave_1`-`wave_5`) `world.tscn`'e hiç eklenmiyor; `randomizer.gd` ürettiği sayıyı kullanmıyor | `world.tscn`, `randomizer.gd` |
| 5 | Hedef hücre bir kez dolunca blok kaldırılsa da dolu sayılıyor (`names` hiç temizlenmiyor) | `puzzle.gd` |
| 6 | Yazım hatası: `$CollisionShape2Dvar` düğümü yok, her hedef hücrede hata basıyor | `puzzle.gd:2` |
| 7 | Hücre sinyalleri var olmayan `_on_body_entered/exited` fonksiyonlarına bağlı | `puzzle.tscn` |
| 8 | Bulmaca çözülünce (`resolved`) hiçbir şey olmuyor | `big_puzzle.gd` |
| 9 | Blok, duvarın ya da başka bloğun üstüne bırakılabiliyor; bırakmada denetim yok | `player.gd` `grab_release` |
| 10 | `TEXTBOX.tscn` ve `textbox.tscn` aynı dosya; Windows'ta çakışır, UID'leri de aynı | kök klasör |
| 11 | `misc/` asset'lerin kopyalarını ve 76 MB'lık Godot zip'ini taşıyor | `misc/` |

## Kapsam dışı
Yeni bulmaca ve mekanik, yeni görsel, ses, kayıt sistemi, git geçmişini küçültme (zip geçmişte kalır).

## Görevler (her biri ayrı commit)
1. **Temizlik:** gerekli dosyaları `misc/`'ten `assets/`'e taşı, kopyaları ve zip'i sil, tek `textbox.tscn` bırak; klasörleri düzenle (`scenes/`, `scripts/`, `assets/`). [3, 10, 11]
2. **Açılış:** ana sahne, `space` girdisi, intro'dan oyuna geçiş. [1, 2]
3. **Kontrol altyapısı:** kısa `CLAUDE.md` ve `./agent-check` (import + tüm sahneleri headless yükleme + bulmaca testi).
4. **Bulmaca mantığı:** hücre doluluğunu anlık hesapla, `resolved` sinyali yay. [5, 6, 7, 8]
5. **Bırakma kuralı:** dolu hücreye ya da duvara bırakmayı engelle. [9]
6. **Bölüm akışı:** 1-5 sırayla, çözülünce sonraki; yeniden başlatma tuşu; bitiş ekranı. [4]

## Kabul ölçütü
- Oyun F5 ile açılır, intro boşluk tuşuyla geçilir, 5 bulmaca sırayla oynanır ve bitiş ekranına ulaşılır.
- Blok hedeften kaldırılınca hücre yeniden boş sayılır.
- 5 bulmacanın her birinin çözülebildiği elle oynanarak doğrulanır.
- `./agent-check` hatasız geçer; sahneler yüklenirken hata basılmaz.

## Kararlar
- Bölüm sırası sabit, 1→5 (Semih, 2027-01-02).
- Hedef: jam oyununu cilalayıp oynanabilir hâlini görmek (Semih, 2027-01-02).

## Uygulama notları
- Kurallar fizik çakışması yerine kare (hücre) tablosuyla işler: `scripts/wave.gd`. Böylece testler bulmacaları oyuncunun hamleleriyle çözebiliyor.
- Yeni kural: hedefteki parçanın dışarı taşan, kesilmemiş bir bağlantısı varsa bulmaca çözülmüş sayılmaz. Bu olmadan 1. bulmaca hiç kesmeden geçiliyordu.
- Oyuncu blokların içinden yürüyebilir (jam sürümündeki gibi).
- Oyuncu ve bıçak her bulmacada hedefin dışında, 6. satırda başlar; jam'deki yer 3-5. bulmacaların hedefinin içindeydi.
