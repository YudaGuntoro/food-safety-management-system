# Panduan Penggunaan WorkOrder Report dan MyTask

Dokumen ini menjelaskan tata cara penggunaan fitur `Report Problem`, `Work Orders`, `MyTask`, `Spareparts`, dan `Sparepart Orders` pada aplikasi CMMS. Alur utama yang dipakai adalah:

1. User/operator membuat laporan masalah di menu `Report Problem`.
2. Admin/Supervisor membuat `Work Order` dari laporan tersebut atau membuat Work Order langsung.
3. Work Order diberikan ke technician dan langsung masuk proses pengerjaan.
4. Technician melakukan update pekerjaan melalui menu `MyTask`.
5. Work Order diselesaikan, direview, lalu ditutup.

## 1. Hak Akses dan Perbedaan Function per Role

Role yang terdaftar di program adalah `ADMIN`, `SUPERVISOR`, `TECHNICIAN`, `OPERATOR`, dan `VIEWER`.

Catatan sesuai logic program saat ini:

- Semua halaman di area aplikasi utama hanya dicek berdasarkan session login yang valid.
- Khusus role `OPERATOR`, sidebar hanya menampilkan `Overview` dan `Report Problem`.
- Khusus role `OPERATOR`, akses langsung ke halaman selain `/` dan `/report-problem` akan diarahkan kembali ke `Overview`.
- Khusus role `TECHNICIAN`, sidebar menampilkan `Overview`, `MyTask`, `Spareparts`, dan `Sparepart Orders`.
- Khusus role `TECHNICIAN`, akses langsung hanya diperbolehkan ke `/`, `/my-tasks`, `/spareparts`, dan `/sparepart-orders`; halaman lain diarahkan kembali ke `Overview`.
- Perbedaan function per role terutama diterapkan di halaman `Report Problem`, `MyTask`, dan `Spareparts`.
- Halaman `Work Orders` dapat diakses role selain `OPERATOR` dan `TECHNICIAN` sesuai menu yang tersedia. Di halaman tersebut belum ada pembatasan action per role.
- Data technician tidak lagi memakai table `technicians`. Dropdown technician, `MyTask`, dan `Technician Performance` memakai data `users` dengan role `TECHNICIAN` dan status `ACTIVE`.

### Ringkasan Function per Role

| Role | Report Problem | Work Orders | MyTask | Spareparts |
| --- | --- | --- | --- | --- |
| `ADMIN` | Melihat semua report, membuat report, edit report, delete report, edit status report, dan membuat Work Order dari report. | Melihat semua Work Order, create, edit, delete, assign, complete, close, dan catat sparepart. | Melihat semua Work Order yang sudah assigned ke user role `TECHNICIAN`. Bisa update task yang terlihat selama belum `CLOSED` atau `CANCELLED`. | Dapat melihat dan memakai fitur Spareparts, termasuk `Sparepart Orders`. |
| `SUPERVISOR` | Sama seperti `ADMIN`: melihat semua report, membuat report, edit report, delete report, edit status report, dan membuat Work Order dari report. | Sama seperti `ADMIN` pada logic halaman saat ini. | Sama seperti `ADMIN`: melihat team assigned queue untuk user role `TECHNICIAN`. | Dapat melihat dan memakai fitur Spareparts, termasuk `Sparepart Orders`. |
| `TECHNICIAN` | Tidak dapat akses. Menu `Report Problem` tidak tampil, dan akses langsung diarahkan ke `Overview`. | Tidak dapat akses. Menu `Work Orders` tidak tampil, dan akses langsung diarahkan ke `Overview`. | Melihat Work Order yang `assigned_to` sama dengan `users.id` akun login. Dapat update status menjadi `Pending` atau `Completed`, isi action/result, pilih failure/root cause, upload field photo, dan consume sparepart dengan nomor lot. | Dapat melihat master Spareparts saja. Tombol create, edit, dan delete sparepart tidak tersedia untuk technician. |
| `OPERATOR` | Dapat membuat report. Daftar report dibatasi hanya report dengan `Reported By` yang sama dengan `username` atau `full_name` user login. Tidak mendapat tombol create Work Order dari report, edit report, atau delete report. | Tidak dapat akses. Menu `Work Orders` tidak tampil, dan akses langsung diarahkan ke `Overview`. | Tidak dapat akses. Menu `MyTask` tidak tampil, dan akses langsung diarahkan ke `Overview`. | Tidak dapat akses. |
| `VIEWER` | Sama seperti `OPERATOR`: hanya melihat report miliknya sendiri berdasarkan `Reported By`, dapat membuat report, tidak bisa create Work Order dari report, edit, atau delete report. | Pada logic halaman saat ini, dapat melihat dan memakai action Work Order jika halaman dibuka. | Normalnya tidak melihat task karena task hanya untuk user role `TECHNICIAN`, `ADMIN`, atau `SUPERVISOR`. | Pada logic halaman saat ini, dapat melihat dan memakai fitur Spareparts jika halaman dibuka. |

### Akun Technician Default

Migration terbaru membuat 10 user technician aktif. Password setiap akun sama dengan username:

- `tech-andi`
- `tech-budi`
- `tech-citra`
- `tech-dedi`
- `tech-eka`
- `tech-fajar`
- `tech-gita`
- `tech-hendra`
- `tech-intan`
- `tech-joko`

### Detail Logic `Report Problem`

Pada halaman `Report Problem`, pembeda role memakai logic berikut:

- `ADMIN` dan `SUPERVISOR` dianggap sebagai admin-like user.
- `OPERATOR` dan `VIEWER` dianggap sebagai operator view.
- `TECHNICIAN` tidak dapat membuka halaman `Report Problem` dari sidebar ataupun URL langsung.

Function untuk `ADMIN` dan `SUPERVISOR`:

- Melihat semua problem report.
- Membuat problem report baru.
- Membuat Work Order dari report yang belum punya Work Order dengan tombol ikon `wrench`.
- Edit problem report dengan tombol ikon `edit`.
- Delete problem report dengan tombol ikon `trash`.
- Saat edit report, dapat mengubah field `Status`.

Function untuk `OPERATOR` dan `VIEWER`:

- Membuat problem report baru.
- Melihat report yang `Reported By`-nya sama dengan `username` atau `full_name` user login.
- Melihat detail report.
- Tidak melihat tombol create Work Order, edit, dan delete.
- Tidak dapat mengubah status report dari form edit karena tombol edit tidak ditampilkan.

Function untuk `TECHNICIAN`:

- Tidak dapat akses halaman `Report Problem`.
- Menu `Report Problem` tidak tampil di sidebar.
- Jika membuka `/report-problem` langsung, sistem mengarahkan kembali ke `Overview`.

### Detail Logic `Work Orders`

Role `OPERATOR` dan `TECHNICIAN` tidak dapat membuka halaman `Work Orders`. Menu tidak ditampilkan di sidebar, dan jika membuka URL langsung maka sistem mengarahkan kembali ke `Overview`.

Untuk role lain yang dapat membuka halaman `Work Orders`, belum ditemukan pengecekan action per role di komponen halaman. Karena itu, berdasarkan logic frontend saat ini, role yang dapat membuka halaman `Work Orders` akan mendapat function yang sama:

- Melihat daftar dan detail Work Order.
- Filter dan search Work Order.
- Membuat Work Order baru dengan tombol `Create`.
- Edit Work Order.
- Delete Work Order.
- Assign technician.
- Complete Work Order.
- Close Work Order.
- Catat pemakaian sparepart.

Jika kebijakan bisnis mengharuskan hanya `ADMIN` atau `SUPERVISOR` yang boleh menjalankan action tertentu, maka perlu ditambahkan role guard khusus di action halaman `Work Orders` dan/atau di API backend.

### Detail Logic `MyTask`

Role `OPERATOR` tidak dapat membuka halaman `MyTask`. Menu tidak ditampilkan di sidebar, dan jika operator membuka URL langsung maka sistem mengarahkan kembali ke `Overview`.

Role `TECHNICIAN` dapat membuka halaman `MyTask`. Menu `MyTask` tampil di sidebar, dan akses langsung ke `/my-tasks` diperbolehkan.

Role `TECHNICIAN` juga dapat membuka halaman `Spareparts` dan `Sparepart Orders`. Menu tersebut tampil di sidebar pada group `MasterData`, dan akses langsung ke `/spareparts` serta `/sparepart-orders` diperbolehkan. Pada halaman master `Spareparts`, technician hanya dapat melihat data stok dan status order, tidak dapat membuat, mengedit, atau menghapus sparepart.

Untuk role yang dapat membuka halaman `MyTask`, task yang terlihat ditentukan dari assignment Work Order ke user technician:

1. Work Order menyimpan `assigned_to` sebagai `users.id`.
2. Untuk role `TECHNICIAN`, sistem hanya menampilkan Work Order yang `assigned_to` sama dengan `id` user login.
3. Untuk role `ADMIN` atau `SUPERVISOR`, sistem menampilkan semua Work Order yang sudah assigned ke user role `TECHNICIAN`.
4. Untuk role selain itu, daftar task kosong atau halaman tidak dapat diakses sesuai role guard.

Function update task:

- Tombol update muncul untuk task yang statusnya bukan `CLOSED` dan bukan `CANCELLED`.
- Status yang dapat dipilih user hanya `Pending` atau `Completed`.
- `Action Taken` wajib diisi.
- Jika task memiliki `Downtime Start` dan status diubah ke `Completed`, maka `Downtime End` wajib diisi.
- User dapat mengisi `Failure Code`, `Root Cause`, `Result`, dan upload `Field Photo`.
- Foto yang diupload tampil di `Photo History` pada detail Work Order.
- User dapat mencatat pemakaian sparepart dari form update task. Jika ada sparepart yang dipakai, maka `Sparepart`, `Qty Used`, dan `Lot Number` wajib diisi. `Sparepart Photo` bersifat optional.

Pastikan master data seperti `Assets`, `Failure Codes`, dan `Root Causes` sudah tersedia. Untuk technician, gunakan menu `Users` dan buat user dengan role `TECHNICIAN`.

## 2. Alur Report Problem

Menu: `Report Problem`

Fitur ini digunakan untuk mencatat masalah mesin, downtime, quality issue, safety issue, atau problem lain yang membutuhkan tindak lanjut maintenance.

### Membuat Problem Report Baru

1. Buka menu `Report Problem`.
2. Klik tombol `Report`.
3. Isi data berikut:
   - `Report Number`: nomor report. Sistem dapat generate otomatis, tetapi masih bisa diedit.
   - `Asset`: pilih mesin atau equipment yang bermasalah.
   - `Title`: judul singkat masalah.
   - `Category`: pilih kategori masalah, yaitu `DOWNTIME`, `BREAKDOWN`, `QUALITY`, `SAFETY`, atau `OTHER`.
   - `Priority`: pilih prioritas pekerjaan, yaitu `LOW`, `MEDIUM`, `HIGH`, atau `URGENT`.
   - `Reported By`: nama pelapor.
   - `Reported At`: tanggal dan jam laporan dibuat.
   - `Downtime Start`: hanya muncul jika category adalah `DOWNTIME`. Isi jam mulai downtime.
   - `Description`: detail masalah yang terjadi.
4. Klik `Save`.
5. Jika berhasil, report akan muncul di tabel `Report Problem`.

### Melihat dan Mencari Report

Di halaman `Report Problem`, user dapat:

- Mengatur jumlah data per halaman.
- Filter berdasarkan `All Assets`, `All Status`, dan `All Category`.
- Mencari report melalui kolom `Search reports`.
- Klik baris report untuk melihat detail report.

Status report akan mengikuti progress Work Order yang terhubung:

- Belum ada Work Order: mengikuti status report awal.
- Work Order `IN_PROGRESS`: report terbaca sebagai `IN_PROGRESS`.
- Work Order `COMPLETED` atau `CLOSED`: report terbaca sebagai `COMPLETED`.
- Work Order `CANCELLED`: report terbaca sebagai `CANCELLED`.

### Membuat Work Order dari Report

Khusus Admin/Supervisor:

1. Buka menu `Report Problem`.
2. Cari report yang belum memiliki Work Order.
3. Klik tombol ikon `wrench` pada kolom `Action`.
4. Sistem akan membuat Work Order dengan data dari report:
   - `Asset`
   - `Title`
   - `Description`
   - `Priority`
   - `Reported By`
   - `Reported At`
   - `Downtime Start` jika ada
5. Work Order yang dibuat otomatis berstatus `OPEN`.

## 3. Alur Work Orders

Menu: `Operation` -> `Work Orders`

Fitur ini digunakan untuk membuat, memonitor, menugaskan, mencatat sparepart, menyelesaikan, dan menutup pekerjaan maintenance.

### Melihat Daftar Work Order

Pada tabel `Work Orders`, user dapat melihat informasi:

- `WO Number`
- `Title`
- `Asset`
- `Reference`
- `Type`
- `Priority`
- `Status`
- `Technician`
- `Action Taken`
- `Result`
- `Reported`
- `Repair`
- `Action`

User juga dapat memakai:

- `All Views`: pilih `Open backlog` untuk melihat pekerjaan yang masih terbuka.
- `All Assets`: filter berdasarkan asset.
- `All Status`: filter berdasarkan status.
- `All Priority`: filter berdasarkan prioritas.
- `Search work orders`: mencari Work Order berdasarkan nomor WO, title, status, priority, type, asset, technician, action, atau result.
- `Refresh`: reload data terbaru dari server.

### Membuat Work Order Baru

1. Buka menu `Operation` -> `Work Orders`.
2. Klik tombol `Create`.
3. Isi data berikut:
   - `WO Number`: boleh dikosongkan agar sistem generate otomatis.
   - `Asset`: wajib diisi.
   - `Report Reference`: opsional. Jika dipilih, beberapa data akan otomatis terisi dari Problem Report.
   - `Title`: wajib diisi.
   - `Type`: wajib diisi, misalnya `BREAKDOWN`, `CORRECTIVE`, `PREVENTIVE`, `PREDICTIVE`, `INSPECTION`, atau `CONTRACTOR_SUPERVISION`.
   - `Priority`: wajib diisi.
   - `Status`: wajib diisi.
   - `Reported By`: nama pelapor.
   - `Assigned To`: technician yang ditugaskan.
   - `Reported At`: waktu laporan.
   - `Scheduled At`: jadwal pengerjaan.
   - `Failure Code`: kode kegagalan jika sudah diketahui.
   - `Root Cause`: akar masalah jika sudah diketahui.
   - `Description`: detail pekerjaan atau problem.
   - `Action Taken`: tindakan yang sudah dilakukan.
   - `Result`: hasil pekerjaan.
4. Klik `Save`.

Catatan:

- Jika `Report Reference` dipilih, sistem akan membantu mengisi `Asset`, `Title`, `Description`, `Priority`, `Reported By`, dan `Reported At`.
- Jika report category adalah `DOWNTIME` atau `BREAKDOWN`, type Work Order akan diarahkan ke `BREAKDOWN`.
- Jika report category lain, type Work Order akan diarahkan ke `CORRECTIVE`.

### Status dan Tombol Action Work Order

Tombol yang muncul tergantung status Work Order:

| Status saat ini | Tombol yang muncul | Fungsi |
| --- | --- | --- |
| `OPEN` | `Assign` | Assign pekerjaan ke technician. Setelah assign, status langsung menjadi `IN_PROGRESS`. |
| `ASSIGNED` | `Assign` | Untuk data lama saja. Re-assign akan langsung mengubah status menjadi `IN_PROGRESS`. |
| `IN_PROGRESS` | `Complete` | Selesaikan pekerjaan dan isi hasil perbaikan. |
| `COMPLETED` | `Close` | Review lalu tutup Work Order. |
| Semua status | Ikon `box` | Catat sparepart yang digunakan. |
| Semua status | Ikon `edit` | Edit data Work Order. |
| Semua status | Ikon `trash` | Hapus Work Order. |

### Assign Technician

1. Pada Work Order berstatus `OPEN`, klik `Assign`.
2. Pilih `Technician`.
3. Isi `Scheduled At` jika diperlukan.
4. Klik `Assign`.

Jika technician belum dipilih, sistem akan menampilkan pesan bahwa technician wajib dipilih.

Catatan:

- Dropdown `Technician` di Work Order mengambil data dari user aktif dengan role `TECHNICIAN`.
- Work Order menyimpan assignment ke `users.id` pada kolom `assigned_to`.
- Jika user yang dipilih bukan role `TECHNICIAN` aktif, backend akan menolak assignment.
- Setelah assign berhasil, backend langsung mengubah Work Order ke `IN_PROGRESS`.
- `scheduled_at` akan memakai input user, atau waktu server jika kosong.
- `started_at` dan `repair_start` diisi otomatis memakai waktu server saat assign.

### Start Work Order

Tombol `Start` manual tidak dipakai lagi. Pekerjaan dianggap mulai saat Admin/Supervisor melakukan `Assign` ke technician, sehingga technician tidak perlu menunggu langkah tambahan sebelum task muncul di `MyTask`.

### Complete Work Order

1. Pada Work Order berstatus `IN_PROGRESS`, klik `Complete`.
2. Isi data penyelesaian:
   - `Failure Code`
   - `Root Cause`
   - `Action Taken`
   - `Result`
3. Klik `Complete`.

Saat complete, backend mencatat `completed_at` dan `repair_end` memakai waktu server. Durasi repair dihitung dari `repair_start` saat assign sampai `repair_end` saat completed.

### Close Work Order

1. Pada Work Order berstatus `COMPLETED`, klik `Close`.
2. Review kembali:
   - `Failure Code`
   - `Root Cause`
   - `Action Taken`
   - `Result`
3. Klik `Close`.

Gunakan `Close` setelah pekerjaan sudah selesai dan hasilnya sudah dianggap final.

Saat close, backend mencatat `closed_at` memakai waktu server.

### Catat Penggunaan Sparepart

1. Klik ikon `box` pada Work Order.
2. Pilih `Sparepart`.
3. Isi `Qty Used`.
4. Isi `Lot Number`.
5. Klik `Save Usage`.

Jika sparepart, quantity, atau nomor lot belum diisi, sistem akan menampilkan pesan bahwa sparepart, qty, dan nomor lot wajib diisi.

Saat usage disimpan, backend otomatis mengurangi stok sparepart, membuat transaksi inventory tipe `ISSUE`, dan menyimpan history pemakaian pada Work Order.

### Melihat Detail Work Order

Klik baris Work Order untuk membuka detail. Detail menampilkan:

- Status, priority, dan type.
- Asset.
- Technician.
- Waktu reported, scheduled, started, dan completed.
- Failure code.
- Root cause.
- Repair duration.
- Description.
- Action taken.
- Result.
- Sparepart usage history, termasuk tanggal pemakaian, qty, nomor lot, user pemakai, dan referensi foto jika ada.
- Photo history.

Foto pekerjaan akan muncul setelah technician upload foto dari menu `MyTask`.

## 4. Alur MyTask

Menu: `MyTask`

Fitur ini digunakan technician untuk melihat dan mengupdate pekerjaan yang ditugaskan kepadanya.

### Siapa yang Melihat Data MyTask

- Jika user login memiliki role `TECHNICIAN`, maka `MyTask` hanya menampilkan Work Order yang `assigned_to` sama dengan `users.id` user tersebut.
- Jika user adalah `ADMIN` atau `SUPERVISOR`, maka `MyTask` menampilkan queue pekerjaan yang sudah assigned ke user role `TECHNICIAN`.
- Jika user adalah `OPERATOR`, menu `MyTask` tidak tampil dan akses langsung ke `/my-tasks` diarahkan ke `Overview`.
- Jika user role lain membuka halaman ini, daftar task bisa kosong sesuai logic frontend.

Task diurutkan dari laporan paling lama terlebih dahulu.

### Kartu Ringkasan MyTask

Di bagian atas halaman terdapat kartu:

- `Total Tasks`: semua task dalam scope user.
- `Active`: task dengan status `OPEN`, `IN_PROGRESS`, atau `PENDING`. Status `ASSIGNED` hanya mungkin muncul pada data lama.
- `Urgent`: task aktif dengan priority `URGENT`.
- `Complete`: task dengan status `COMPLETED` atau `CLOSED`.

Klik kartu tersebut untuk memfilter task.

### Filter dan Search MyTask

User dapat memakai:

- `All Status`: filter berdasarkan status Work Order.
- `All Priority`: filter berdasarkan priority.
- `Search my tasks`: mencari task berdasarkan WO number, title, status, priority, type, action taken, result, atau asset.
- Jumlah data per halaman.

### Update Task

1. Buka menu `MyTask`.
2. Cari task yang akan dikerjakan.
3. Klik ikon `edit` pada kolom `Action`.
4. Isi form `Update Task`:
   - `Status`: pilih `Pending` atau `Completed`.
   - `Downtime End`: muncul dan wajib diisi jika task memiliki downtime start dan status diubah menjadi `Completed`.
   - `Failure Code`: pilih kode kegagalan jika diketahui.
   - `Root Cause`: pilih akar masalah jika diketahui.
   - `Action Taken`: wajib diisi. Tulis tindakan yang dilakukan di lapangan.
   - `Result`: isi hasil akhir pekerjaan.
   - `Sparepart Usage`: isi jika ada sparepart yang dipakai.
   - `Sparepart`: pilih item sparepart yang dipakai.
   - `Qty Used`: jumlah sparepart yang dipakai.
   - `Lot Number`: wajib diisi jika sparepart dipakai.
   - `Sparepart Photo`: foto sparepart atau nomor lot, optional.
   - `Sparepart Notes`: catatan pemakaian sparepart, optional.
   - `Field Photo`: upload foto kondisi lapangan. Format yang diterima adalah JPG, PNG, atau WEBP, maksimal 10 MB.
5. Klik `Save Update`.

Catatan:

- User MyTask hanya dapat mengubah status menjadi `Pending` atau `Completed`.
- `Action Taken` wajib diisi setiap update.
- Jika task downtime diselesaikan, `Downtime End` wajib diisi.
- Jika status dipilih `Completed`, backend mencatat `completed_at` dan `repair_end` memakai waktu server. `repair_start` berasal dari waktu assign.
- Jika `Sparepart Usage` diisi, backend langsung mengurangi stok sparepart dan menyimpan history pemakaian pada Work Order dengan `used_at` sesuai waktu save, nomor lot, qty, dan user pemakai.
- Foto yang diupload akan terlihat pada `Photo History` di detail Work Order.
- Foto sparepart bersifat optional. Jika diupload, foto tersebut tersimpan di `Photo History` dan direlasikan ke baris sparepart usage.

### Melihat Detail Task

Klik baris task untuk membuka detail Work Order. User dapat melihat:

- Status, priority, dan type.
- Asset dan technician.
- Waktu pekerjaan.
- Failure code dan root cause.
- Repair duration.
- Description, action taken, dan result.
- Sparepart usage history.
- Photo history.

Task dengan status `CLOSED` atau `CANCELLED` tidak memiliki tombol update di MyTask.

## 5. Alur Spareparts dan Sparepart Orders

Menu:

- `MasterData` -> `Spareparts`
- `MasterData` -> `Sparepart Orders`

Fitur ini digunakan untuk melihat stok sparepart, membuat pengajuan pembelian/pengadaan, memantau status order, dan menerima sparepart masuk ke stok.

Untuk role `TECHNICIAN`, halaman `Spareparts` hanya digunakan untuk melihat stok, status stok, lokasi, supplier, dan status order. Technician tidak membuat master sparepart baru dari halaman ini. Pemakaian sparepart untuk pekerjaan dicatat dari `MyTask` pada bagian `Sparepart Usage`.

### Status Stok Sparepart

Di halaman `Spareparts`, sistem menampilkan status stok otomatis:

- `AVAILABLE`: stok masih aman.
- `LOW_STOCK`: stok lebih kecil atau sama dengan minimum stock.
- `OUT_OF_STOCK`: stok habis.

Halaman `Spareparts` juga menampilkan `Order Status` jika sparepart tersebut memiliki order aktif.

### Status Sparepart Order

Status pengajuan/order sparepart:

- `REQUESTED`: pengajuan baru dibuat.
- `APPROVED`: pengajuan disetujui.
- `REJECTED`: pengajuan ditolak.
- `ORDERED`: sudah dipesan ke supplier.
- `PARTIAL_RECEIVED`: barang datang sebagian.
- `RECEIVED`: barang sudah diterima lengkap.
- `CANCELLED`: pengajuan/order dibatalkan.

Status aktif yang akan tampil di `Order Status` sparepart adalah `REQUESTED`, `APPROVED`, `ORDERED`, atau `PARTIAL_RECEIVED`.

### Membuat Sparepart Order

1. Buka `Spareparts`.
2. Klik `Open` pada kolom `Order` untuk sparepart yang akan diajukan, atau buka langsung menu `Sparepart Orders`.
3. Klik `Request Order`.
4. Isi:
   - `Sparepart`
   - `Requested Qty`
   - `Priority`
   - `Reason`
   - `Notes`
5. Klik `Submit Request`.

Catatan:

- Sistem menolak request baru jika sparepart masih memiliki order aktif.
- Technician dapat tracking request sparepart dari halaman ini sesuai akses menu yang diberikan.

### Memproses Sparepart Order

Urutan proses normal:

1. `REQUESTED` -> klik `Approve` untuk menyetujui qty.
2. `APPROVED` -> klik `Order` untuk mengisi supplier, PO number, dan ETA.
3. `ORDERED` -> klik `Receive` saat barang datang.
4. Jika barang datang sebagian, status menjadi `PARTIAL_RECEIVED`.
5. Jika qty diterima sudah lengkap, status menjadi `RECEIVED`.

Saat `Receive`, backend otomatis:

- Menambah `stock_qty` sparepart.
- Membuat record di `inventory_transactions` dengan tipe `RECEIPT`.
- Mengisi `received_qty`, `received_by`, dan `last_received_at`.

Pengajuan dapat di-`Reject` dari status `REQUESTED` atau `APPROVED`. Pengajuan/order dapat di-`Cancel` selama belum diterima.

## 6. Rekomendasi Pengisian Data

- Gunakan `Title` yang singkat tetapi jelas, misalnya `Conveyor line 2 berhenti mendadak`.
- Pilih `Asset` yang benar karena data ini akan dipakai untuk tracking history mesin.
- Gunakan priority `URGENT` hanya untuk problem yang membutuhkan respon cepat.
- Untuk downtime, isi `Downtime Start` dan `Downtime End` sesuai waktu aktual di lapangan.
- Isi `Action Taken` dengan tindakan nyata yang dilakukan, bukan hanya kata umum seperti `done`.
- Isi `Result` dengan kondisi akhir, misalnya `Mesin normal`, `Perlu sparepart tambahan`, atau `Menunggu trial produksi`.
- Upload foto kondisi sebelum atau sesudah pekerjaan jika diperlukan untuk bukti pekerjaan.
- Setelah technician selesai update, Admin/Supervisor sebaiknya review lalu melakukan `Close` agar Work Order dianggap final.
- Untuk sparepart habis atau low stock, gunakan `Sparepart Orders` agar proses pengajuan dan penerimaan stok punya histori.

## 7. Troubleshooting

| Kondisi | Penyebab umum | Tindakan |
| --- | --- | --- |
| Task tidak muncul di MyTask | Work Order belum assigned ke `users.id` technician login. | Pastikan Work Order sudah di-assign ke user role `TECHNICIAN` yang benar. |
| Tombol update tidak muncul di MyTask | Status Work Order `CLOSED` atau `CANCELLED`. | Tidak perlu update lagi karena task sudah selesai atau dibatalkan. |
| Tombol `Assign`, `Complete`, atau `Close` tidak muncul | Status Work Order belum sesuai. | Ikuti urutan status: `OPEN` -> `IN_PROGRESS` atau `PENDING` -> `COMPLETED` -> `CLOSED`. |
| Tidak bisa save update task | `Action Taken` kosong. | Isi tindakan pekerjaan terlebih dahulu. |
| Downtime task tidak bisa completed | `Downtime End` belum diisi. | Isi jam selesai downtime. |
| Pemakaian sparepart gagal disimpan | `Sparepart`, `Qty Used`, atau `Lot Number` kosong. | Lengkapi semua field wajib pada bagian `Sparepart Usage`. |
| Pemakaian sparepart ditolak karena stok | Qty pemakaian lebih besar dari stok tersedia. | Cek stok di `Spareparts` atau buat/tracking pengajuan melalui `Sparepart Orders`. |
| Technician tidak melihat tombol create/edit/delete Spareparts | Halaman master `Spareparts` memang view-only untuk role `TECHNICIAN`. | Gunakan `MyTask` untuk consume sparepart pada pekerjaan. |
| Foto tidak muncul di detail | Foto belum diupload dari MyTask atau gagal dimuat. | Upload ulang foto dengan format JPG, PNG, atau WEBP maksimal 10 MB. |
| Work Order tidak bisa dibuat dari report | Report sudah punya Work Order atau user tidak punya hak akses. | Cek kolom `Work Order` dan pastikan login sebagai Admin/Supervisor. |
| Tidak bisa membuat Sparepart Order | Sparepart masih memiliki order aktif. | Selesaikan order aktif sampai `RECEIVED`, `REJECTED`, atau `CANCELLED` terlebih dahulu. |
| Receive Sparepart Order gagal | Qty received kosong, 0, atau melebihi sisa qty order. | Isi qty diterima sesuai barang yang datang dan tidak melebihi remaining qty. |

## 8. Ringkasan Cepat

Alur normal:

1. `Report Problem` -> klik `Report` -> isi problem -> `Save`.
2. Admin/Supervisor -> klik ikon `wrench` pada report -> Work Order status `OPEN`.
3. `Work Orders` -> `Assign` technician -> status langsung `IN_PROGRESS`.
4. `MyTask` -> technician klik ikon `edit` -> isi `Action Taken`, `Result`, foto, dan status `Completed` -> `Save Update`.
5. Admin/Supervisor -> `Work Orders` -> review -> `Close`.

Alur sparepart order:

1. `Spareparts` -> cek status stok dan order.
2. `Sparepart Orders` -> `Request Order`.
3. `Approve` -> `Order` -> `Receive`.
4. Saat `Receive`, stok sparepart otomatis bertambah.
