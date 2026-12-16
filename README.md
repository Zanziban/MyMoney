# My Money — Full App (Clean Architecture + BLoC + SQLite)

Project Flutter lengkap untuk aplikasi **My Money** dengan gaya iOS Dark Glassmorphism dari Stitch AI:
- **Beranda** (Saldo dengan toggle visibilitas, aksi cepat Pemasukan/Pengeluaran/Transfer/Dompet, ringkasan anggaran bulan ini, 4 transaksi terakhir)
- **Tambah Transaksi** (Toggle Pengeluaran/Pemasukan, input nominal Rp, grid kategori, pemilih dompet, date picker, catatan)
- **Transaksi** (Search bar, pemilih bulan, filter chip Semua/Pemasukan/Pengeluaran, daftar transaksi terkelompok per tanggal + hapus transaksi)
- **Statistik** (Pemilih bulan, ringkasan Pemasukan vs Pengeluaran, Donut Chart pengeluaran per kategori dengan `fl_chart`, dan daftar kategori teratas)
- **Anggaran** (Total anggaran bulanan dengan progress bar, anggaran per kategori dengan progress bar, serta modal **Atur Anggaran**)
- **Transfer & Dompet** (Bottom sheet cepat dari Beranda untuk transfer antar dompet dan melihat saldo tiap dompet)

## Cara Menjalankan
1. Ekstrak `my_money_flutter_v2.zip`.
2. Jalankan `flutter pub get`.
3. Untuk Android/iOS emulator atau HP: `flutter run`.
4. (Opsional Web) Jika mau jalankan di Chrome, jalankan `dart run sqflite_common_ffi_web:setup` sekali di terminal, lalu `flutter run -d chrome`.
