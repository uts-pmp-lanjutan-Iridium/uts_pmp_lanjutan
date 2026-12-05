<p align="center">
  <img src="assets/icon/icon.png" alt="Logo Inventaris Warung" width="84" />
</p>

# Inventaris Warung

Aplikasi manajemen stok barang warung dan referensi harga pasar berbasis Flutter, Firebase Authentication, Cloud Firestore, Provider, Dio REST API, dan Platform Channel Android. Proyek ini disusun untuk memenuhi Ujian Tengah Semester (UTS) dan Ujian Akhir Semester (UAS) mata kuliah Pemrograman Multi Platform Lanjutan (Kelompok TA5J) di Institut Sains dan Bisnis Atma Luhur Pangkalpinang.

## Daftar Anggota Kelompok

Pembagian peran mengacu pada ketentuan spesifikasi tugas:

| Peran | NIM | Nama | Tanggung Jawab |
| :--- | :--- | :--- | :--- |
| Anggota 1 | 2411500048 | Erick Oktavianto | Auth + navigasi + struktur folder (UTS) • Animasi Hero & Eksplisit (UAS) |
| Anggota 2 | 2411500057 | Framlie Deren Christian | Firestore CRUD + Model/Service/Provider + ViewState (UTS) • Build APK Release & Identitas Aplikasi (UAS) |
| Anggota 3 | 2411500047 | Devid Winata Herwandi | Dio REST API + loading/error/empty + Future vs Stream (UTS) • Platform Channel SplashScreen + Unit & Widget Testing (UAS) |

## Fitur Aplikasi

1. **Autentikasi Pengguna (Firebase Auth)**
   * Registrasi akun baru dan masuk menggunakan Email dan Password.
   * Pemantauan sesi pengguna secara *real-time* menggunakan `Stream<User?>` (`authStateChanges()`).
   * Fitur keluar (*Logout*) yang langsung mengarahkan kembali ke halaman masuk.

2. **Manajemen Inventaris Warung (Cloud Firestore CRUD)**
   * Menggunakan `CollectionReference` pada koleksi `items` dengan struktur dokumen `{name, stock, price, createdAt}`.
   * **Create**: Menambahkan data barang baru beserta waktu pencatatan (`Timestamp`).
   * **Read**: Menampilkan daftar barang secara *real-time* menggunakan `Stream` (`snapshots()`) dan pengurutan di sisi klien (Dart) tanpa menggunakan `.orderBy()` pada kueri Firestore. Tersedia juga fungsi pembacaan satu kali berbasis `Future` (`get()`).
   * **Update**: Memperbarui nama, jumlah stok, harga satuan, serta waktu pembaruan terakhir.
   * **Delete**: Menghapus barang dari inventaris dengan dialog konfirmasi.
   * Menampilkan ringkasan jumlah jenis barang, total unit stok, serta indikator peringatan stok menipis.

3. **Referensi Harga Pasar (Dio REST API)**
   * Mengambil data katalog produk kategori *groceries* (kebutuhan pokok) secara *read-only* dari API publik DummyJSON (`https://dummyjson.com/products/category/groceries`) menggunakan paket `dio`.
   * Menampilkan halaman daftar produk beserta estimasi konversi harga ke Rupiah (IDR) dan halaman rincian produk.
   * Fitur menyalin produk dari referensi pasar langsung ke dalam inventaris warung di Firestore.

4. **Manajemen State (Provider & MultiProvider)**
   * Menerapkan `MultiProvider` pada `main.dart` dengan tiga `ChangeNotifier`: `AuthProvider`, `ItemProvider`, dan `ApiProvider`.
   * Menggunakan pola `ViewState` (`loading`, `loaded`, `error`, `empty`) pada provider Firestore dan Dio.
   * Menangani pembersihan *stream subscription* melalui metode `dispose()` untuk mencegah kebocoran memori (*memory leak*).

5. **Animasi (Hero + PageRouteBuilder & Eksplisit)**
   * **Hero + Transisi Halaman (`PageRouteBuilder`)**: Gambar produk pada daftar Harga Pasar (`api_list_screen.dart`) bertransisi mulus dengan `Hero` ke halaman detail (`api_detail_screen.dart`) disertai `FadeTransition`.
   * **Animasi Eksplisit (`SlideTransition`)**: Konten detail produk muncul dengan animasi *slide-up* menggunakan `AnimationController`, `Tween<Offset>`, `SingleTickerProviderStateMixin`, `forward()`, dan `dispose()`.

6. **Platform Channel (`MethodChannel`) di Splash Screen**
   * Berkomunikasi dua arah antara Flutter (`lib/services/platform_service.dart`) dan kode native Android Kotlin (`MainActivity.kt`) melalui channel `com.iridium.inventaris_warung/connection`.
   * Saat aplikasi dibuka, `SplashScreen` memanggil native Android untuk mengecek **status & jenis koneksi internet** (`ConnectivityManager`), **level baterai** (`BatteryManager`), serta **info perangkat & versi Android** (`Build`).
   * Jika terhubung, aplikasi otomatis melanjutkan ke halaman Login/Home; jika offline, ditampilkan status offline beserta tombol **Coba Lagi**.

7. **Pengujian Otomatis (Unit Test & Widget Test)**
   * **Unit Test (`test/unit_test.dart`)**: menguji `ItemModel.toMap()`, `ProductModel.fromJson()` & konversi `priceIdr`, enum `ViewState`, serta `PlatformService.checkConnection()` dengan mock `MethodChannel`.
   * **Widget Test (`test/widget_test.dart`)**: menguji alur `SplashScreen` dalam kondisi online (pindah ke halaman utama) dan kondisi offline (tombol **Coba Lagi** hingga berhasil masuk saat online).

8. **Identitas Aplikasi & Build APK Release (Materi P11)**
   * Menggunakan `applicationId` & `namespace` unik `com.iridium.inventaris_warung` (menggantikan default `com.example`) yang selaras dengan paket `MainActivity.kt`.
   * Nama tampilan aplikasi di perangkat diatur menjadi **Inventaris Warung** (`android:label`) dengan ikon peluncur custom (`assets/icon/icon.png`) yang di-generate menggunakan `flutter_launcher_icons`.
   * Konfigurasi *release signing* menggunakan keystore (`.jks`) dan `android/key.properties` yang dikecualikan di `.gitignore` demi keamanan kredensial.

## Struktur Folder

```text
android/app/src/main/kotlin/com/iridium/inventaris_warung/
└── MainActivity.kt

assets/icon/
└── icon.png

lib/
├── firebase_options.dart
├── main.dart
├── models/
│   ├── item_model.dart
│   └── product_model.dart
├── providers/
│   ├── api_provider.dart
│   ├── auth_provider.dart
│   └── item_provider.dart
├── screens/
│   ├── api_detail_screen.dart
│   ├── api_list_screen.dart
│   ├── home_screen.dart
│   ├── login_screen.dart
│   └── splash_screen.dart
├── services/
│   ├── api_service.dart
│   ├── firestore_service.dart
│   └── platform_service.dart
└── theme/
    └── app_theme.dart

test/
├── unit_test.dart
└── widget_test.dart
```

## Tangkapan Layar (Screenshot)

| Halaman Login / Register | Halaman Home CRUD Inventaris |
| :---: | :---: |
| ![Login Screen](screenshots/login.png) | ![Home Screen](screenshots/home.png) |

| Halaman List API (Harga Pasar) | Halaman Detail API |
| :---: | :---: |
| ![API List Screen](screenshots/api_list.png) | ![API Detail Screen](screenshots/api_detail.png) |

| Splash Screen (Online - Platform Channel) | Splash Screen (Offline - Coba Lagi) |
| :---: | :---: |
| ![Splash Screen Online](screenshots/splash_screen_online.jpg) | ![Splash Screen Offline](screenshots/splash_screen_offline.jpg) |

| Hasil Pengujian (`flutter test -r expanded`) |
| :---: |
| ![Flutter Test Result](screenshots/flutter_test.png) |

## Cara Menjalankan Aplikasi

Pastikan perangkat Anda telah terpasang Flutter SDK, Git, dan Android SDK (untuk menjalankan di perangkat/emulator Android).

### 1. Kloning Repositori dan Unduh Dependensi

```bash
git clone -b UAS-PMP https://github.com/uts-pmp-lanjutan-Iridium/uts_pmp_lanjutan.git
cd uts_pmp_lanjutan
flutter pub get
```

### 2. Konfigurasi Firebase (`flutterfire configure`)

File `lib/firebase_options.dart` sudah disertakan di dalam repositori ini (tidak dimasukkan ke `.gitignore`) sehingga aplikasi dapat langsung dijalankan.

Apabila ingin menghubungkan ulang proyek ke akun Firebase milik sendiri menggunakan FlutterFire CLI, ikuti langkah berikut:

```bash
# 1. Login ke akun Firebase
firebase login

# 2. Aktifkan FlutterFire CLI
dart pub global activate flutterfire_cli

# 3. Jalankan konfigurasi ulang pada direktori proyek
flutterfire configure
```

Saat menjalankan `flutterfire configure`:
* Pilih proyek Firebase yang digunakan (contoh: `inventaris-warung`).
* Pilih platform target (Android, iOS, Web, Windows) lalu tekan Enter.
* Perintah tersebut akan memperbarui file `lib/firebase_options.dart`.
* Pastikan layanan **Authentication** (metode *Email/Password*) dan **Cloud Firestore** sudah diaktifkan pada Firebase Console.

### 3. Jalankan Proyek

```bash
# Menjalankan di perangkat Android / Emulator (wajib Android untuk Platform Channel)
flutter run

# Atau menjalankan di Chrome (Web)
flutter run -d chrome
```

### 4. Menjalankan Pengujian (Unit & Widget Test)

```bash
flutter test -r expanded
```

### 5. Build APK Release

Sebelum melakukan *build release*, buat keystore lokal (`upload-keystore.jks`) menggunakan `keytool` serta file `android/key.properties` berisi `storePassword`, `keyPassword`, `keyAlias`, dan `storeFile` (keduanya diabaikan oleh `.gitignore`), lalu jalankan:

```bash
flutter build apk --release
```

*(Jika menggunakan Flutter versi terbaru dengan template AGP lama, tambahkan flag `--android-skip-build-dependency-validation`.)*

File APK hasil build akan tersimpan di `build/app/outputs/flutter-apk/app-release.apk`.

## Tautan Video Presentasi

* **Google Drive**: [Tautan Video Presentasi Kelompok](https://drive.google.com/) *(Ganti dengan tautan Google Drive video UAS kelompok sebelum pengumpulan)*
