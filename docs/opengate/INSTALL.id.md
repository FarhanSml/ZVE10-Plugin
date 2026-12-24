# Panduan pasang: ZV-E10 Open Gate 3:2 (eksperimental)

> **Baca dulu**
> - Hanya untuk **Sony ZV-E10 generasi pertama dengan firmware 2.03**. Bukan untuk ZV-E10 II atau kamera lain.
> - Baru terbukti di **satu kamera**. Hasil di kameramu bisa berbeda.
> - Ini modifikasi tidak resmi. Kamera bisa macet, rekaman bisa rusak, dan garansi bisa terpengaruh. Risiko ditanggung sendiri.
> - Jangan dipakai untuk kerjaan penting sebelum kamu uji sendiri di kameramu.

## Yang dibutuhkan

- ZV-E10 generasi pertama, firmware 2.03. Cek di `Setup → Version`. Kalau lebih lama, perbarui dulu lewat alat resmi Sony.
- Baterai penuh, kartu SD terpasang, dan kabel USB data.
- Mac dengan [`git`](https://git-scm.com) dan [`uv`](https://docs.astral.sh/uv/) terpasang.
- Windows: didukung plugin aslinya, tapi versi ini belum diuji di sana. Kamu butuh driver `libusbK`, penjelasannya ada di [panduan pengembang](https://github.com/nolan2628/ZVE10-Plugin/blob/main/docs/developer-guide.en.md). Hilangkan `sudo -H` dari perintah di bawah.

Salin dulu semua isi penting dari kartu SD.

## 1. Unduh alat dan plugin

```bash
git clone --depth 1 -b opengate https://github.com/FarhanSml/ZVE10-Plugin.git
```

```bash
cd ZVE10-Plugin && git submodule update --init --depth 1 third_party/camtool third_party/pmca
```

Jangan pakai `--recursive`. Unduhannya jauh lebih besar dan bisa macet karena salah satu servernya sudah mati.

Taruh `libzve10plugin-opengate-full-en.so` dari halaman rilis ke folder `ZVE10-Plugin`, lalu cek filenya:

```bash
shasum -a 256 libzve10plugin-opengate-full-en.so
```

Hasilnya harus sama persis dengan ini:

```
a1a9e19c18938d2798c2254a8503835294d57e8a5c16895a61ff7a6160d07386
```

Kalau berbeda, berhenti dan unduh ulang.

## 2. Sambungkan kamera

1. Di kamera, pilih `Setup → USB Connection → Mass Storage`.
2. Colok kabel USB dan tunggu sekitar 30 detik.

Aturan untuk semua perintah di bawah:

- Jalankan **satu perintah dalam satu waktu**, dari dalam folder `ZVE10-Plugin`.
- Kamera bisa menampilkan "Please check the connected device" atau pindah ke Playback. Itu normal. Jangan cabut kabel selama perintah berjalan.
- Kalau perintah berikutnya tidak menemukan kamera, cabut-colok kabel USB. Jangan matikan kamera. Tunggu 30 detik, lalu coba lagi.

## 3. Cek kamera (hanya membaca)

```bash
sudo -H uv run python tools/probe_zve10_runtime.py --check
```

Lanjut hanya kalau versi firmware-nya `30110_06.2026060501` dan kedua pemeriksaan byte berakhir `OK`. Kalau muncul `MISMATCH`, **berhenti**.

## 4. Pasang

Kirim plugin:

```bash
sudo -H uv run python tools/probe_zve10_runtime.py --so libzve10plugin-opengate-full-en.so --stage-tmp
```

Lanjut hanya kalau baris terakhir diawali `[成功]` (berhasil).

Kalau kamu sudah memakai ZVE10-Plugin dan menunya terbuka lewat C1, langsung ke langkah 5. Kalau belum, aktifkan pemuatan saat kamera menyala:

```bash
sudo -H uv run python tools/probe_zve10_runtime.py --enable-preload
```

Lalu ubah kamera supaya selalu menyala dari awal. Ini mengubah satu pengaturan di file sistem kamera. Alatnya menyimpan cadangan di `backups/kemco`. Simpan folder itu.

```bash
sudo -H uv run python tools/probe_zve10_runtime.py --enable-coldboot
```

## 5. Restart penuh

1. Matikan kamera dengan tombol power, lalu tunggu 15 detik.
2. Cabut USB.
3. Keluarkan baterai 10 detik, pasang lagi, dan nyalakan kamera.
4. Tunggu sekitar 15 detik, lalu tekan **C1**. Menu plugin mestinya terbuka.

Mematikan dan menyalakan kamera saja tidak cukup. Tanpa mencabut baterai, kamera melanjutkan keadaan yang lama.

**Menunya tidak muncul?** Di sebagian kamera, gambar memori lama harus dibuang sekali. Sambungkan USB lagi, jalankan ini, lalu ulangi langkah 5:

```bash
sudo -H PMCA_ROOT="$PWD/third_party/pmca" uv run --with pyusb --with libusb-package --with pycryptodomex python third_party/camtool/cam.py sh -t 20 "echo 1 > /sys/power/image_drop; echo __CAM_DONE__"
```

## 6. Merekam open gate

1. Pindahkan kamera ke **mode foto**. Plugin menolak kalau kamera sedang di mode video.
2. Tekan **C1 → Image → Video Sampling & Bitrate → Open Gate 3:2**.
3. Mulai dari setelan bawaan, 8bit 4:2:0 50M. Kalau lancar, coba 10bit 4:2:2 100M.
4. Pindah ke mode video, tunggu 10 detik, dan rekam 5 detik sebagai tes.
5. Untuk kembali normal, pindah ke mode foto dan pilih **Stock OFF**.

Open Gate mati sendiri setiap kali kamera restart penuh. Itu disengaja, supaya masalah tidak terulang sendiri.

Baru diuji dengan kamera di setelan **NTSC**. PAL belum diuji.

## 7. Editing

Filenya berukuran 1920×1080 piksel, dengan gambar 3:2 yang dipadatkan di dalamnya. Kamera juga memberi label 1920×1280, tapi sebagian aplikasi editing mengabaikannya.

Di DaVinci Resolve:

1. Atur timeline ke **1920 × 1280**.
2. Di `Inspector → Transform → Zoom`, lepas kaitan X dan Y.
3. Biarkan **X = 1.000** dan isi **Y = 1.185**.

Benda bulat mestinya tampak bulat.

## Kalau ada masalah

- **Kamera macet atau restart:** keluarkan baterai 10 detik, lalu nyalakan. Open Gate akan mati.
- **Masih bermasalah:** nyalakan kamera **tanpa kartu SD**. Plugin tidak berjalan tanpa kartu.
- **Mematikan plugin:** taruh file kosong bernama `ZVP_OFF` di folder utama kartu SD, lalu restart.

## Menghapus plugin

Tanpa komputer: taruh file kosong bernama `ZVP_UNINSTALL` di folder utama kartu SD, nyalakan kamera sekali, lalu hapus file itu.

Kalau kamu pernah menjalankan `--enable-coldboot`, kembalikan juga pengaturannya:

```bash
sudo -H uv run python tools/probe_zve10_runtime.py --restore-warmboot
```
