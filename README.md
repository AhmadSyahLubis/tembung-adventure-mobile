# Tembung Adventure Mobile

Versi mobile offline dari **Tembung Adventure** yang dibangun dengan **Flutter** dan **Flame**. Seluruh logika pertarungan, cerita 5 stage, audio BGM/SFX, dan penyimpanan progres berjalan **100% offline** di perangkat tanpa backend.

## Fitur Utama

- **5 Jagoan dengan Elemen & Jurus Unik**: Ahmad (Api), Yoga (Petir), Anggi (Tanah), Dinda (Air), dan Fatih (Angin) — masing-masing punya 3 skill dan 1 ultimate.
- **5 Stage & Bos (Simpang Beo → Kualanamu)**: Bang Peluit, Si Rawa, Guntur Kabel, Damar Peti, dan Arga Gema, lengkap dengan 3 gelombang anak buah + Bocil Usil + dialog cerita di sela gelombang.
- **4 Tingkat Kesulitan**: Pecundang, Jagoan, Pentolan, dan Abang Abangan Koncet (terbuka setelah menamatkan Kualanamu).
- **3 Kombo Melee Beruntun**:
  - `Pukul · Pukul · Tendang` → **Tendang Dorong**
  - `Pukul · Tendang · Pukul` → **Tinju Susulan**
  - `Tendang · Pukul · Tendang` → **Sapu Balik**
- **Kontrol Layar Sentuh Multi-Touch Landscape**: D-pad di kiri, kartu jurus di tengah bawah, serta tombol `Tahan`, `Pukul`, dan `Tendang` di kanan dengan dukungan input simultan (`Listener`).
- **Penyimpanan Lokal Perangkat**: Progres stage per jagoan, tingkat kesulitan, status mute audio, dan pengaturan getar sentuh disimpan lokal lewat `shared_preferences`.
- **Audio 100% Offline**: Lagu lobi `hei-tembung.mp3`, 5 BGM stage, dan 69 SFX elemen berformat WAV yang dibundel di dalam aplikasi.

## Struktur Proyek

| Lokasi | Isi |
| --- | --- |
| `lib/game/engine/` | Simulasi pertarungan (`brawl.dart`), data jagoan/bos/stage (`data.dart`), cerita (`story.dart`), kombo, dan input hub dalam Dart murni. |
| `lib/game/flame/` | Renderer arena 2D (`arena_game.dart`) menggunakan Flame. |
| `lib/services/` | Penyimpanan lokal (`storage_service.dart`) dan pengelola BGM + pool SFX offline (`audio_service.dart`). |
| `lib/ui/` | Tema, komponen shape vektor (`arcade_shapes.dart`), dan seluruh 8 layar aplikasi (`home`, `select`, `map`, `story`, `fight`, `result`, `ending`, `settings`). |
| `tool/` | Skrip utilitas `sync_assets.mjs` (sinkronisasi aset visual/font) dan `generate_audio.mjs` (generator WAV BGM & SFX). |
| `test/` | Unit test engine pertarungan, validasi cerita & aset, penyimpanan lokal, dan widget test UI landscape. |

## Menjalankan Lokal

Pastikan Flutter SDK dan Android SDK sudah terpasang:

```bash
flutter pub get
flutter test
flutter run
```

Untuk membangun APK release yang lebih ramping per arsitektur CPU:

```bash
flutter build apk --release --split-per-abi
```
