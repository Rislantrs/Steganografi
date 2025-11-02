# 🕵️‍♂️ Steganografi LSB – MATLAB Project

## 📌 Deskripsi Proyek
Proyek ini menerapkan teknik **Steganografi Least Significant Bit (LSB)** menggunakan MATLAB untuk menyisipkan dan mengekstrak pesan rahasia dari gambar digital. Steganografi adalah seni menyembunyikan informasi di dalam media sedemikian rupa sehingga keberadaan pesan tidak terdeteksi oleh pihak luar. Berbeda dengan kriptografi yang menyamarkan isi pesan, steganografi menyembunyikan pesan itu sendiri.

## 📂 Struktur File
Proyek ini terdiri dari dua file utama:

| File | Fungsi |
|------|--------|
| `encode_stego_total.m` | Menyisipkan pesan ke dalam gambar dan menghitung parameter kualitas |
| `decode_stego.m` | Mengekstrak dan menampilkan pesan tersembunyi dari gambar stego |

## ⚙️ Fitur Utama
### `encode_stego_total.m`
- Menyisipkan pesan teks ke dalam gambar menggunakan metode LSB.
- Mendukung penyisipan pesan bertahap (inkremental) tanpa menghapus pesan sebelumnya.
- Menghitung dan menampilkan:
  - **PSNR (Peak Signal-to-Noise Ratio)** – mengukur kualitas gambar stego.
  - **SSIM (Structural Similarity Index)** – mengukur kemiripan struktural gambar.
  - **Bit Accuracy** – akurasi bit yang dimodifikasi.
- Menyimpan gambar stego sebagai `stego_now.png`.
- Menampilkan perbandingan visual antara gambar asli, gambar sebelum disisipkan, dan gambar stego akhir.

### `decode_stego.m`
- Membaca gambar stego (`stego_now.png`).
- Mengekstrak pesan berdasarkan panjang yang disimpan di 32 bit pertama.
- Menampilkan pesan rahasia yang berhasil diambil.

## 🚀 Cara Menjalankan
1. Pastikan MATLAB telah terinstal dan file gambar `lily_white.png` tersedia di direktori kerja.
2. Jalankan `encode_stego_total.m` untuk menyisipkan pesan:
   ```matlab
   encode_stego_total
   ```
   Masukkan pesan rahasia saat diminta.
3. Jalankan `decode_stego.m` untuk mengekstrak pesan:
   ```matlab
   decode_stego
   ```

## ⚠️ Peringatan Penting
> **Jangan kirim gambar stego langsung melalui WhatsApp atau platform lain yang melakukan kompresi otomatis.**  
> Kompresi gambar akan mengubah nilai pixel dan menghapus bit-bit pesan yang disisipkan, sehingga pesan tidak dapat diekstrak kembali.

## 🧪 Catatan Teknis
- Metode LSB menyisipkan data pada bit ke-8 dari setiap pixel RGB.
- Panjang pesan disimpan dalam 32 bit pertama sebagai header.
- Gambar sumber (`lily_white.png`) digunakan sebagai referensi untuk pengukuran kualitas.
