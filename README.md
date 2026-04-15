# Tugas 6.2 — Local Notification

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)

## Identitas

| | |
|---|---|
| **Nama** | Sulthonika Mahfudz Al Mujahidin |
| **NIM** | 1202230023 |
| **Mata Kuliah** | APB (Aplikasi Perangkat Bergerak) |

## Deskripsi

Tugas ini mengimplementasikan **local notification** pada aplikasi Flutter menggunakan package `flutter_local_notifications`. Aplikasi memiliki `FloatingActionButton` yang ketika ditekan akan menampilkan notifikasi di status bar berisi waktu button ditekan dengan format: **"Anda menekan tombol pada waktu HH:MM:SS"**. Selain system notification, terdapat juga tampilan banner notifikasi in-app di bagian atas layar serta riwayat notifikasi yang tercatat di halaman utama.

## Konsep Dasar yang Dipelajari

**flutter_local_notifications**
Package ini menyediakan API untuk menampilkan notifikasi lokal di Android dan iOS tanpa memerlukan koneksi internet atau server. Cara kerjanya dimulai dari inisialisasi `FlutterLocalNotificationsPlugin` di `main()`, konfigurasi `AndroidInitializationSettings` untuk mengatur ikon notifikasi, lalu memanggil method `show()` untuk menampilkan notifikasi ke status bar perangkat.

**AndroidNotificationDetails & Notification Channel**
Sejak Android 8.0 (API 26), setiap notifikasi wajib dikaitkan dengan sebuah *notification channel*. Class `AndroidNotificationDetails` digunakan untuk mendefinisikan `channelId`, `channelName`, serta mengatur `importance` dan `priority`. Pengaturan `Importance.max` membuat notifikasi muncul di status bar, sedangkan `Priority.high` menjadikannya heads-up notification yang popup di bagian atas layar.

**DateTime.now() dan String Formatting**
Waktu diambil menggunakan `DateTime.now()` tepat saat tombol ditekan. Setiap komponen waktu (jam, menit, detik) diformat dengan `padLeft(2, '0')` agar selalu dua digit. Hasilnya digabung dengan separator `:` menjadi format `HH:MM:SS` sesuai spesifikasi tugas.

**AnimationController dan SlideTransition**
Banner notifikasi in-app menggunakan `AnimationController` untuk mengontrol animasi slide-down dari atas layar. `SlideTransition` mentranslasi posisi widget berdasarkan nilai animasi. Banner muncul saat tombol ditekan dan otomatis menghilang setelah 4 detik dengan animasi reverse, memberikan feedback visual yang natural.

**Material 3 dan ColorScheme**
Aplikasi menggunakan `useMaterial3: true` dan `ColorScheme.fromSeed()` untuk menghasilkan palette warna yang konsisten dari satu warna seed. Pendekatan ini mengikuti Material Design 3 yang menjadi standar terbaru dari Google, menghasilkan tampilan modern dengan kontras dan aksesibilitas yang baik.

## Alur Kerja Notifikasi

```mermaid
flowchart TD
    A([🟢 User menekan FAB]) --> B[ Ambil waktu: DateTime.now]
    B --> C[ Format ke HH:MM:SS<br/>padLeft 2, '0']
    C --> D[ Buat AndroidNotificationDetails<br/>channelId, importance, priority]
    D --> E[ notifikasiPlugin.show<br/>id, title, body, details]
    E --> F[ Notifikasi muncul<br/>di status bar]
    E --> G[ Simpan ke riwayat<br/>setState update UI]
    G --> H[ Banner slide-down<br/>dari atas layar]
    H --> I[ Auto-hide<br/>setelah 4 detik]

    style A fill:#4CAF50,color:#fff,stroke:#388E3C
    style F fill:#3F51B5,color:#fff,stroke:#303F9F
    style H fill:#FF9800,color:#fff,stroke:#F57C00
```

## Konfigurasi Android

Permission yang ditambahkan di `AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
```

| Permission | Fungsi |
|---|---|
| `POST_NOTIFICATIONS` | Wajib untuk Android 13+ agar bisa menampilkan notifikasi |
| `RECEIVE_BOOT_COMPLETED` | Menjaga notifikasi terjadwal tetap aktif setelah restart |

## Penjelasan Kode `main.dart`

| Bagian | Fungsi |
|---|---|
| `FlutterLocalNotificationsPlugin` | Instance global plugin notifikasi |
| `WidgetsFlutterBinding.ensureInitialized()` | Wajib dipanggil sebelum inisialisasi plugin |
| `AndroidInitializationSettings` | Konfigurasi ikon notifikasi Android |
| `DarwinInitializationSettings` | Konfigurasi permission notifikasi iOS |
| `AndroidNotificationDetails` | Detail notifikasi: channel, importance, priority |
| `notifikasiPlugin.show()` | Method untuk menampilkan notifikasi ke status bar |
| `AnimationController` | Mengontrol animasi banner notifikasi in-app |
| `SlideTransition` | Animasi slide-down banner dari atas layar |
| `DateTime.now()` | Mengambil waktu saat tombol ditekan |
| `FloatingActionButton` | Tombol untuk trigger pengiriman notifikasi |

## Cara Jalankan

```bash
flutter pub get
flutter run
```

## Hasil Tampilan

<img width="317" height="619" alt="Screenshot 2026-04-15 180133" src="https://github.com/user-attachments/assets/16475d22-4093-4d1b-b003-1cb0905b4639" />

