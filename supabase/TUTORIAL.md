# Menyambungkan Taskly ke Supabase

Project URL dan publishable key sudah dipasang di `index.html`. Langkah yang tersisa:

## 1. Buat tabel dan aturan akses
1. Buka project di supabase.com, lalu pilih **SQL Editor** di menu kiri, kemudian **New query**.
2. Tempel seluruh isi `supabase/schema.sql`, lalu klik **Run**. Hasilnya harus *Success. No rows returned*.

## 2. Buat akun admin
1. Buka **Authentication**, pilih **Sign In / Providers**, lalu matikan **Allow new users to sign up**. Simpan.
2. Buka **Authentication**, pilih **Users**, lalu **Add user**, kemudian **Create new user**. Isi email dan password, centang **Auto Confirm User**, lalu klik **Create user**.
3. Kembali ke **SQL Editor** dan jalankan perintah berikut, dengan email diganti email admin tadi:
   ```sql
   insert into public.admins (email) values ('email-admin@anda.com');
   ```

## 3. Update file di alwaysdata
Login SSH, lalu jalankan:
```bash
cd ~/app && git pull && cp index.html ~/taskmanagement/index.html
```

## 4. Login dan pindahkan data lama
1. Buka https://ryantaskwb.alwaysdata.net, masuk ke menu **Admin**, lalu ke kartu **Server data (Supabase)**. Login dengan email dan password admin.
2. Buka app di browser yang menyimpan data asset lama, lalu tekan **Upload … asset dari browser ini ke server**.
3. Cetak ulang QR asset. QR baru memakai format `#qa=…` dan selalu menampilkan data terbaru dari server.

## Sinkron semua data app (Tugas, PM, Note, PM Report Tools)
Jika `schema.sql` sudah pernah dijalankan sebelum fitur ini ada, jalankan sekali `supabase/update-kv.sql` di SQL Editor.
Setelah itu, setiap browser yang login admin otomatis menyimpan dan mengambil semua data app dari server.
Saat login pertama di komputer baru, app menanyakan apakah data browser itu boleh diganti dengan data server.

## Hak akses
| Siapa | Bisa |
|---|---|
| Siapa pun yang scan QR | Melihat asset dan record, mengirim **Lapor kerusakan** dan **Update Area** |
| Admin (login) | Semua: membuat, mengedit, dan menghapus asset maupun record, plus Tugas, PM Regular, Note, PM Report Tools tersinkron |

Jangan pernah memasang atau membagikan **service_role key** / secret key.
