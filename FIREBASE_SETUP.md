# Setup Firebase untuk Flutter dan Vercel

FlutterFire sudah membuat konfigurasi Android, iOS, macOS, Web, dan Windows di `lib/firebase_options.dart`. `main.dart` memakai konfigurasi itu untuk platform yang sedang berjalan. Untuk memperbarui atau menambah platform, jalankan `flutterfire configure` dari root proyek dan commit file hasilnya.

1. Di Firebase Console, aktifkan **Authentication → Sign-in method → Email/Password**. Daftarkan akun admin `wteam9277@gmail.com` melalui Firebase Console.
2. Buat **Realtime Database** bila belum ada. Pilih **Locked mode**, lalu terapkan `database.rules.json` pada tab Rules. Jangan gunakan Test mode. Data profil, obat, jadwal, dan catatan konsumsi tiap pengguna disimpan di bawah `/users/{uid}`; resep dan konsultasi memiliki `userId` agar pengguna hanya membaca miliknya, sementara admin dapat meninjau semua pengajuan. Data bersama ada di `/medicines`, `/consultations`, `/uploaded_prescriptions`, dan `/daily_queue`.
3. Domain Firebase Web App sudah terdaftar melalui FlutterFire. Tambahkan domain Vercel yang dipakai ke **Authentication → Settings → Authorized domains**.
4. Tidak perlu menambahkan Firebase Environment Variables di Vercel. Konfigurasi Firebase berasal dari `lib/firebase_options.dart` saat Flutter membangun web.
5. Foto resep disimpan sebagai JPEG Base64 di RTDB (`uploaded_prescriptions/{id}/imageBase64`), maksimal 1 MB. Firebase Spark memberi kuota RTDB 1 GB penyimpanan dan 10 GB unduhan per bulan; pantau penggunaan kuota di Console.

Jika application ID Android diubah dari `com.example.kesehatan`, jalankan ulang `flutterfire configure` agar Firebase mendaftarkan ID aplikasi Android yang baru.

## Katalog seed

Jika `/medicines` kosong, admin membuka Katalog Obat untuk mengisi 15 item awal. Tinjau harga dan informasi produk seed sebelum dipakai untuk pasien.

Paracetamol 500 mg; Ibuprofen 200 mg; CTM 4 mg; Cetirizine 10 mg; Antasida Doen; Omeprazole 20 mg; Oralit; Vitamin C 500 mg; Vitamin B Complex; Zinc 20 mg; Dextromethorphan 15 mg; Ambroxol 30 mg; Loratadine 10 mg; Salep Hydrocortisone 1%; Povidone-Iodine 10%.
