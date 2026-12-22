<p align="center">
  <img src="assets/icon/app_icon.png" alt="Ikon Tembung Adventure Mobile" width="96" />
</p>

<h1 align="center">Tembung Adventure Mobile</h1>

<p align="center">
  Game aksi 2D pixel art untuk satu pemain di perangkat seluler, 100% offline dengan Flutter dan Flame.
</p>

<p align="center">
  <a href="#cara-main">Cara main</a> ·
  <a href="#pilih-jagoan">Pilih jagoan</a> ·
  <a href="#rute-cerita">Sepuluh stage</a> ·
  <a href="#kontrol-dan-kombo">Kontrol & kombo</a> ·
  <a href="#penyimpanan-lokal">Penyimpanan lokal</a> ·
  <a href="#jalankan-lokal">Jalankan lokal</a> ·
  <a href="https://tembungadventure.vercel.app/">Versi web</a>
</p>

Sore di Simpang Beo, suara peluit dari dekat tugu bikin orang putar balik. Pilih satu dari lima jagoan dan ikuti petunjuk sampai ke Kualanamu. Di sana, surat kiriman membuka jalan ke Kopdes Merah Putih dan lima stage Musim 2.

Tembung Adventure Mobile membawa penuh cerita dan sistem pertarungan [Tembung Adventure](https://github.com/AhmadSyahLubis/Tembung-Adventure) ke aplikasi seluler berbasis **Flutter** dan **Flame**. Seluruh simulasi pertarungan, gambar arena, musik stage, efek jurus, dan penyimpanan progres berjalan lokal di HP tanpa koneksi internet maupun backend.

[![Sampul Tembung Adventure dengan para jagoan di depan tugu burung beo](assets/game/home/simpang-beo-cover.png)](https://tembungadventure.vercel.app/)

## Cara main

1. Tekan **Mulai Cerita**, pilih jagoan, lalu atur tingkat kesulitan di **Peta Cerita**. Petualangan mulai di Simpang Beo.
2. Bereskan **tiga gelombang anak buah** di setiap stage. Tiap kru punya cara menyerang sendiri. Kalau lengah, bocil usil atau kurir bisa mencuri meter ultimate lalu kabur. Di sela gelombang, HP pulih sedikit dan warga memberi petunjuk cerita.
3. Hadapi **mini-bos** di gelombang keempat. Tiap stage punya satu mini-bos dengan jurus khas.
4. **Kalahkan bos utama** di gelombang kelima untuk membuka tempat berikutnya. Pilih **Lanjut Musim 2** setelah menang di Kualanamu. Ending jagoan yang dipilih tampil setelah Seno Rantai tumbang di Gudang Rantai. Kedua musim bisa dibuka dari Peta Cerita untuk mengulang stage yang sudah terbuka.

Pukul, tendang, dan ketuk tombol jurus di busur kanan saat cincinnya penuh. Serangan yang mengenai preman atau bos mengisi meter ultimate. Saat ada tanda di tanah, lihat area mana yang menyala. Jauhi bagian itu, lompati serangan rendah, atau tangkis pakai **Tahan**. Kalau bos sedang menangkis dari depan, tunggu tangannya turun atau tembus dengan ultimate.

Pukulan dan tendangan bergantian antara tangan atau kaki depan dan belakang. Ahmad dan Guntur Kabel punya tendangan tinggi. Fatih dan Bang Peluit memutar badan pada salah satu tendangannya. Arah serangan terkunci sejak ancang-ancang, jadi kamu punya ruang untuk menghindar atau menangkis serangan bos.

## Pilih jagoan

![Ahmad dengan elemen api, Yoga petir, Anggi tanah, Dinda air, dan Fatih angin](docs/media/pilihan-jagoan.jpg)

| Jagoan | Elemen | Gaya bertarung | Skill 1 · 2 · 3 | Ultimate |
| --- | --- | --- | --- | --- |
| **Ahmad** | Api | Maju dekat dengan tinju dan serbuan api. | Tinju Bara · Luncur Pijar · Sembur Bara | Lingkar Bara |
| **Yoga** | Petir | Menyambar dari jauh dan berpindah cepat dengan dash. | Sambar Garis · Langkah Tegangan · Sambar Langit | Jaring Kilat |
| **Anggi** | Tanah | Punya HP paling banyak. Bisa memulihkan sedikit HP dan mendorong musuh. | Retak Tanah · Teguh · Dorong Batu | Gempa Gambir |
| **Dinda** | Air | Menyerang dari jarak menengah, berlindung dengan tirai air, dan menarik musuh. | Arus Datar · Tirai Air · Pusaran Parit | Arus Balik |
| **Fatih** | Angin | Cepat mengatur jarak dengan hembusan, dorongan ke dua arah, dan pusaran. | Hembus Samping · Putar Angin · Tarik Pusaran | Langit Berputar |

## Rute cerita

![Latar arena kanal Lau Dendang dan lapak pasar Pajak Gambir](docs/media/latar-arena.jpg)

### Musim 1

| Stage | Mini-bos & jurusnya | Bos utama | Yang perlu diperhatikan |
| --- | --- | --- | --- |
| [Simpang Beo](assets/game/stages/simpang-beo.png) | **Jali Palang** · Sapu Palang | **Bang Peluit** | Tiupan anginnya mendorongmu keluar dari jarak serang. |
| [Lau Dendang](assets/game/stages/lau-dendang.png) | **Murni Katup** · Sembur Katup | **Si Rawa** | Pusaran Kanal bikin langkahmu melambat. |
| [Tembung](assets/game/stages/tembung.png) | **Rizal Sekring** · Jepit Sekring | **Guntur Kabel** | Sengat Kabel bisa menguras meter ultimate. |
| [Pajak Gambir](assets/game/stages/pajak-gambir.png) | **Udin Timbang** · Banting Bandul | **Damar Peti** | Hantam Peti masih bisa mengurangi HP saat ditangkis. |
| [Kualanamu](assets/game/stages/kualanamu.png) | **Bram Frekuensi** · Sela Frekuensi | **Arga Gema** | Gelombang Gema memberi serangan susulan. |

### Musim 2

| Stage | Mini-bos & jurusnya | Bos utama | Yang perlu diperhatikan |
| --- | --- | --- | --- |
| [Kopdes Merah Putih](assets/game/stages/kopdes-merah-putih.png) | **Siska Meterai** · Stempel Silang | **Raksa Segel** | Cap Kembar menandai dua titik. Sela di tengah bisa dipakai untuk menghindar. |
| [Penggilingan Padi](assets/game/stages/penggilingan-padi.png) | **Rojali Ayak** · Ayak Balik | **Rudi Giling** | Lompati Sabuk Sekam dan jauhi tepi Pusaran Gilingan. |
| [Bengkel Angkutan](assets/game/stages/bengkel-angkutan.png) | **Maya Kompresor** · Tekan Piston | **Jaka Dinamo** | Kutub Ganda menguras meter di dua titik sambaran. |
| [Dermaga Sungai](assets/game/stages/dermaga-sungai.png) | **Sabar Tali** · Simpul Balik | **Nurdin Arus** | Jauhi cincin Pasang Sungai. Bagian tengahnya aman. |
| [Gudang Rantai](assets/game/stages/gudang-rantai.png) | **Vera Palet** · Pantul Rak | **Seno Rantai** | Gema Antarrak meninggalkan dentuman susulan jika mengenai jagoan. |

Lagu lobi **Maju Lagi** (`maju-lagi.mp3`), sepuluh musik latar stage, dan 69 efek suara dibundel di dalam aplikasi dan bisa diputar dalam mode pesawat.

## Tingkat kesulitan

| Mode | Bedanya |
| --- | --- |
| **Pecundang** | Musuh lebih cepat tumbang, bos lebih jarang pakai jurus, dan HP pulih lebih banyak antar gelombang. |
| **Jagoan** | Tingkat normal dan pilihan awal saat pertama main. |
| **Pentolan** | Preman dan bos punya 50% HP lebih banyak dari Jagoan. Bos lebih sering pakai skill dan ultimate. |
| **Abang Abangan Koncet** | Musuh paling tebal, bos paling agresif, dan pemulihan HP paling sedikit. Terbuka untuk semua jagoan setelah kamu menang di Kualanamu. |

## Kontrol dan kombo

Aplikasi berjalan dalam orientasi **landscape** penuh dengan kontrol layar sentuh multi-touch berbasis `Listener`, sehingga kamu bisa menahan tombol gerak sambil menekan serangan secara bersamaan tanpa jeda gestur.

- **Kiri bawah (D-pad):** Jalan kiri/kanan, lompat, dan merunduk.
- **Kanan bawah (Aksi):** Tombol `Pukul`, `Tendang`, dan `Tahan` berada di sudut kanan bawah dengan getar sentuh (*haptic feedback*) opsional saat pukulan masuk.
- **Kanan bawah (Busur Jurus):** Tombol melingkar `Skill 1` (`S1`), `Skill 2` (`S2`), `Skill 3` (`S3`), dan `Ultimate` (`ULT`) melingkari tombol aksi dalam busur jempol kanan agar mudah dijangkau ibu jari kanan tanpa menutupi bagian tengah arena.

Sambung tiga serangan berurutan sebelum animasi selesai untuk mengeluarkan penutup kombo:

| Urutan sentuh | Penutup | Efek |
| --- | --- | --- |
| `Pukul · Pukul · Tendang` | **Tendang Dorong** | Mendorong lawan menjauh. |
| `Pukul · Tendang · Pukul` | **Tinju Susulan** | Bikin lawan oleng lebih lama. |
| `Tendang · Pukul · Tendang` | **Sapu Balik** | Mengenai beberapa musuh di depan sekaligus. |

Bos juga bisa menyambung kombo tiga serangan. Area bahaya jurus bos muncul di arena supaya kamu sempat mundur atau menangkis.

## Penyimpanan lokal

Seluruh progres dan preferensi disimpan langsung di perangkat menggunakan `shared_preferences` tanpa akun atau server:

| Data yang disimpan | Key lokal | Keterangan |
| --- | --- | --- |
| Progres stage tiap jagoan | `gema-progress-<id>` | Tersimpan terpisah untuk `raka`, `sari` (Yoga), `bima` (Anggi), `nala` (Dinda), dan `fatih`. Simpanan yang sudah tamat Kualanamu membuka Kopdes Merah Putih untuk jagoan yang sama. |
| Tingkat kesulitan | `tembung-difficulty` | Menyimpan pilihan terakhir dan membuka mode `Abang Abangan Koncet` setelah Kualanamu tamat. |
| Status audio | `gema-muted` | Mengingat kondisi suara nyala atau mati. |
| Getar sentuh | `tembung-haptics` | Mengaktifkan atau mematikan *haptic feedback* saat bertarung. |

Kamu dapat mereset seluruh progres stage per jagoan kapan saja lewat tombol **Reset Progres Lokal** di menu **Pengaturan**.

## Jalankan lokal

Siapkan **Flutter SDK** (3.50+), **Dart SDK**, dan **Android SDK** (untuk target Android), lalu jalankan dari terminal:

```bash
git clone https://github.com/AhmadSyahLubis/tembung-adventure-mobile.git
cd tembung-adventure-mobile
flutter pub get
flutter run
```

### Perintah tes, build, dan utilitas aset

| Perintah | Hasil |
| --- | --- |
| `flutter analyze` | Memeriksa analisis statis kode Dart/Flutter. |
| `flutter test` | Menjalankan unit test simulasi pertarungan, cerita, penyimpanan lokal, integritas aset, dan widget test UI landscape. |
| `flutter build apk --debug` | Membangun APK debug universal di `build/app/outputs/flutter-apk/app-debug.apk`. |
| `flutter build apk --release --split-per-abi` | Membangun APK release terpisah per arsitektur CPU (`armeabi-v7a`, `arm64-v8a`, `x86_64`) dengan ukuran lebih ramping. |
| `dart run flutter_launcher_icons` | Menghasilkan ulang ikon Adaptive Android dan ikon iOS dari [assets/icon/app_icon.png](assets/icon/app_icon.png). |
| `node tool/sync_assets.mjs` | Menyalin aset visual dan font dari web ke Flutter, serta audio WAV dari Flutter ke web. |
| `node tool/sync_assets.mjs --check` | Memeriksa kecocokan aset aktif di kedua repositori tanpa mengubah file. |
| `node tool/generate_audio.mjs` | Merender ulang 10 musik stage dan 69 SFX berformat WAV ke `assets/game/audio/`. |

## Struktur proyek

| Lokasi | Isi |
| --- | --- |
| [`lib/game/engine/`](lib/game/engine/) | Logika pertarungan murni Dart (`brawl.dart`), data jagoan/bos/stage (`data.dart`), skrip cerita (`story.dart`), kombo, dan `InputHub`. |
| [`lib/game/flame/`](lib/game/flame/) | Scene arena 2D Flame (`arena_game.dart`) yang merender spritesheet, efek jurus, bayangan, dan indikator serangan bos. |
| [`lib/services/`](lib/services/) | Layanan penyimpanan lokal (`storage_service.dart`) dan pemutar BGM/SFX offline (`audio_service.dart`). |
| [`lib/ui/`](lib/ui/) | Tema, shape vektor (`arcade_shapes.dart`), dan seluruh 8 layar aplikasi (Beranda, Pilih Pahlawan, Peta, Cerita, Arena, Hasil, Ending, Pengaturan). |
| [`assets/`](assets/) | Ikon aplikasi, font `BarlowCondensed`, spritesheet jagoan/bos/preman/efek, latar stage, dan audio WAV/MP3 offline. |
| [`tool/`](tool/) | Skrip Node.js untuk sinkronisasi aset dan sintesis audio WAV offline. |
| [`test/`](test/) | Rangkaian tes engine, skrip cerita & aset, `StorageService`, dan navigasi UI landscape. |

## Kredit

Dibuat oleh **Ahmad Syah Lubis**. Kredit lengkap juga tampil di akhir mode cerita.

- [Versi web Tembung Adventure](https://tembungadventure.vercel.app/)
- [Repositori web (Next.js + Phaser)](https://github.com/AhmadSyahLubis/Tembung-Adventure)
- [GitHub Ahmad Syah Lubis](https://github.com/AhmadSyahLubis)
