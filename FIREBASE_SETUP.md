# Setup Firebase Spark dan Vercel

1. Buat proyek Firebase. Aktifkan **Authentication → Email/Password**, lalu daftarkan akun admin `wteam9277@gmail.com` lewat Firebase Console.
2. Buat **Realtime Database** dan terapkan `database.rules.json`. Aplikasi menyimpan `/users`, `/admins`, `/medicines`, `/consultations`, `/uploaded_prescriptions`, dan `/daily_queue`.
3. Foto resep disimpan sebagai JPEG Base64 di RTDB (`uploaded_prescriptions/{id}/imageBase64`), maksimal 1 MB per gambar. Ini menghindari Cloud Storage dan kebutuhan Blaze. Spark menyediakan kuota RTDB tanpa biaya 1 GB penyimpanan dan 10 GB unduhan per bulan; batasi penggunaan dan pantau kuota di Console.
4. Tambahkan domain deployment Vercel ke **Authentication → Settings → Authorized domains**.
5. Tambahkan environment variables ini ke Vercel (Production dan Preview bila dipakai): `FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_MESSAGING_SENDER_ID`, `FIREBASE_PROJECT_ID`, `FIREBASE_AUTH_DOMAIN`, `FIREBASE_DATABASE_URL`. Nilainya ada di Firebase Project settings → Web app. `vercel.json` meneruskannya saat build.
6. Untuk Android/iOS, jalankan `flutterfire configure` atau siapkan konfigurasi native (`google-services.json` dan `GoogleService-Info.plist`).

## Katalog seed

Jika `/medicines` kosong, admin membuka Katalog Obat untuk mengisi 15 item awal. Harga dan informasi produk seed perlu ditinjau sebelum dipakai untuk pasien.

Paracetamol 500 mg; Ibuprofen 200 mg; CTM 4 mg; Cetirizine 10 mg; Antasida Doen; Omeprazole 20 mg; Oralit; Vitamin C 500 mg; Vitamin B Complex; Zinc 20 mg; Dextromethorphan 15 mg; Ambroxol 30 mg; Loratadine 10 mg; Salep Hydrocortisone 1%; Povidone-Iodine 10%.

> Vercel membutuhkan environment variables Firebase di atas. Tanpa nilai tersebut, build dapat sukses tetapi aplikasi tidak tersambung ke Firebase.
