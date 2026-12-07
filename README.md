# Dokumentasi Teknis KasKu

## 1. Ringkasan

KasKu adalah aplikasi Flutter offline-first untuk mahasiswa Indonesia yang mencatat pengeluaran sehari-hari. Pengguna memasukkan pengeluaran sebagai satu kalimat bebas; aplikasi mengurai nominal, mengklasifikasikan kategori langsung di perangkat, lalu menggunakan riwayat pengeluaran untuk memproyeksikan tanggal uang saku diperkirakan habis. Mesin parser, classifier, dan forecaster berada pada `lib/ml/`; alur pencatatan ada di `lib/features/entry/`.

## 2. Latar belakang dan masalah

Pencatatan manual yang memerlukan banyak langkah dapat membuat pengeluaran kecil terlewat. Tanpa catatan yang konsisten, pengguna sulit memahami pola belanja dan kapan saldo tersisa tidak lagi mencukupi sampai uang saku berikutnya. KasKu memusatkan interaksi pada masukan teks singkat, mengusulkan kategori yang dapat dikoreksi, dan menampilkan proyeksi dari catatan harian. Pendekatan ini mengurangi kebutuhan memasukkan data ke banyak kolom, tetapi proyeksi tetap bergantung pada kelengkapan dan pola data historis. Parser dan peramalan masing-masing diimplementasikan di `lib/ml/amount_parser.dart` dan `lib/ml/balance_forecaster.dart`.

## 3. Tujuan dan ruang lingkup

Fitur aplikasi mencakup pencatatan cepat, klasifikasi kategori di perangkat dengan pembelajaran dari koreksi, penyimpanan transaksi dan pengaturan uang saku, riwayat, statistik, serta proyeksi saldo. Nama layar dan implementasi fitur tampak pada `lib/features/entry/`, `lib/features/transactions/`, dan `lib/features/insights/`.

KasKu dirancang offline-first dan tidak mencakup akun, backend, iklan, analitik, atau mata uang selain Rupiah. Dependensi OCR tidak tercantum di `pubspec.yaml`, dan `lib/ml/` tidak memiliki `receipt_reader.dart`; karena itu pemindaian struk/OCR belum diimplementasikan. Android adalah target pengiriman, sedangkan Chrome digunakan sebagai target pengembangan (`pubspec.yaml` dan struktur aplikasi di `lib/`). Dukungan platform selain yang disebutkan tidak dipastikan.

## 4. Arsitektur

### Lapisan dan aliran data

Kode dipisahkan menurut tanggung jawab. `lib/ml/` berisi logika parser, normalizer, classifier dan forecaster. `lib/features/*/domain/` menampung model serta kontrak repository; `lib/features/*/data/` berisi implementasi penyimpanan dan layanan data. Provider pada `lib/features/*/providers/` mengekspos atau mengoordinasikan state, sementara `presentation/` dan `lib/ui/` menangani layar serta komponen visual. Struktur lapisan tersebut tercermin pada daftar berkas `lib/`.

```mermaid
flowchart LR
    A[Kalimat pengeluaran] --> B[Entry presentation]
    B --> C[Parser nominal]
    C --> D[Preview: nominal dan teks]
    D --> E[Normalizer dan fitur]
    E --> F[Classifier kategori]
    F --> G[Konfirmasi atau koreksi pengguna]
    G --> H[Kontrak repository]
    H --> I[Implementasi Drift]
    I --> J[(SQLite)]
    G --> K[Pembelajaran kategori]
    K --> L[TokenCounts dan CategoryCounts]
    L --> J
    J --> M[Provider]
    M --> N[UI: riwayat, ringkasan, statistik]
    J --> O[Pengeluaran harian dan pengaturan]
    O --> P[Forecaster]
    P --> M
```

Diagram ini merangkum alur berdasarkan modul entry, repository, database, provider, dan ML; rincian urutan pemanggilan antar-widget tidak dipastikan dari berkas yang dibaca. Jalur utama terkait dapat ditelusuri pada `lib/features/entry/`, `lib/features/transactions/`, `lib/features/insights/providers/forecast_provider.dart`, `lib/features/transactions/data/database/app_database.dart`, dan `lib/ml/`.

### Repository, state, dan navigasi

Kontrak repository ditempatkan pada direktori `domain/` dan implementasi penyimpanan pada `data/`, sesuai struktur fitur transaksi dan pencatatan. Aplikasi menggunakan Riverpod (`flutter_riverpod`) untuk state dan `go_router` untuk navigasi. Kode shell responsif terdapat di `lib/ui/shell/`; layar fitur berada di `lib/features/*/presentation/`. Nama path route dan konfigurasi rute persisnya tidak dipastikan dari sumber yang dibaca.

### Struktur folder

| Lokasi | Tanggung jawab |
|---|---|
| `lib/core/` | Format uang, tanggal, konstanta, kesiapan aplikasi, dan kontrol operasi |
| `lib/ml/` | Parser nominal, normalisasi teks, kategori, classifier, dan forecaster |
| `lib/theme/` | Token tema, palet, jarak, tipografi, dan breakpoint |
| `lib/ui/shell/` | Shell ponsel/tablet, navigasi, top bar, dan panel samping |
| `lib/ui/widgets/` | Komponen visual bersama dan skeleton |
| `lib/features/entry/` | Alur input, analisis, dan pembelajaran kategori |
| `lib/features/transactions/` | Model transaksi/pengaturan, repository, Drift, riwayat, pengaturan |
| `lib/features/insights/` | Ringkasan, proyeksi, dan statistik |
| `test/` | Pengujian unit, provider, repository, dan widget |

## 5. Teknologi

Versi di bawah adalah constraint yang tercantum pada `pubspec.yaml`, bukan pernyataan versi yang sudah terpasang atau terkunci. Versi Flutter SDK tidak dicantumkan di sana; batas SDK Dart dinyatakan sebagai `^3.14.0`.

| Paket | Constraint | Fungsi dalam proyek |
|---|---:|---|
| `flutter` | SDK | Framework aplikasi |
| `flutter_riverpod` | `^3.5.0` | State management |
| `go_router` | `^18.1.5` | Navigasi |
| `google_fonts` | `^9.0.0` | Tipografi |
| `flutter_animate` | `^4.5.2` | Dukungan animasi UI |
| `fl_chart` | `^1.3.2` | Grafik statistik |
| `intl` | `^0.20.3` | Format angka/tanggal berlokalisasi |
| `drift` | `^2.35.4` | Abstraksi database SQLite |
| `drift_flutter` | `^0.3.1` | Integrasi Drift dengan Flutter |
| `material_ui` | `^1.12.0` | Widget dan API UI yang digunakan aplikasi |
| `lucide_icons_flutter` | `^4.0.5` | Ikon |
| `flutter_test` | SDK | Infrastruktur pengujian Flutter |
| `flutter_lints` | `^6.0.0` | Aturan analisis Dart/Flutter |
| `drift_dev` | `^2.35.3` | Generator kode Drift |
| `build_runner` | `^2.17.1` | Runner generator kode |
| `mocktail` | `^1.0.5` | Pembuatan mock untuk pengujian |

Sumber daftar paket dan constraint: `pubspec.yaml`. Dependensi OCR tidak ada dalam daftar tersebut.

## 6. Model data

Empat tabel Drift didefinisikan di `lib/features/transactions/data/database/app_database.dart`. Kolom nominal, hitungan, dan nilai pengaturan menggunakan `IntColumn`; uang disimpan sebagai bilangan bulat Rupiah, bukan `double`.

| Tabel | Kolom dan tipe Drift | Kunci |
|---|---|---|
| `transactions` (`Transactions`) | `id`: teks; `amountRp`: integer; `note`: teks; `category`: teks; `createdAt`: tanggal/waktu; `source`: teks, default `typed` | `id` |
| `app_settings` (`AppSettingsTable`) | `id`: integer, default `1`; `monthlyAllowanceRp`: integer; `cycleStartDay`: integer | `id` |
| `token_counts` (`TokenCounts`) | `token`: teks; `category`: teks; `count`: integer | Gabungan `token`, `category` |
| `category_counts` (`CategoryCounts`) | `category`: teks; `docs`: integer | `category` |

Tabel tidak menampilkan constraint enum untuk `category`; domain kategorinya didefinisikan di `lib/ml/category.dart`. `id` transaksi bertipe teks dan skema tersebut tidak menyatakan auto-increment. Seed classifier disediakan sebagai aset `assets/seed/category_seed.json`; aturan proyek menyatakan model awal dimuat ketika hitungan token masih kosong, lalu hitungan persisten disimpan melalui repository classifier (`lib/features/entry/data/classifier_seed_loader.dart` dan `lib/features/entry/data/drift_classifier_repository.dart`). Nilai awal uang saku dan hari siklus selain default kolom `id` tidak dipastikan dari definisi tabel.

`drift_flutter` tercantum sebagai dependency dan target pengembangan mencakup Chrome. Keberadaan berkas SQLite web (`sqlite3.wasm`, `drift_worker.js`) dan konfigurasi runtime Drift untuk web tidak dipastikan dari sumber yang diizinkan untuk diperiksa.

## 7. Mesin ML

### 7.1 Parser nominal

`parseEntries` menerima nominal dengan awalan `Rp` atau sufiks `rb`, `ribu`, `k`, `jt`, dan `juta`. Bentuk yang didukung mencakup `18rb`, `18 rb`, `18ribu`, `18k`, `18.000`, `18000`, `rp 18.000`, `rp18000`, `1,5jt`, `1.5 juta`, `2jt`, dan `7,5rb`. Implementasi berada di `lib/ml/amount_parser.dart`.

Dengan sufiks, satu titik atau koma berfungsi sebagai pemisah desimal; bagian pecahan dikalikan menurut banyak digitnya, sehingga `1,5jt` bernilai Rp1.500.000. Tanpa sufiks, pemisah titik/koma hanya diterima sebagai pemisah ribuan apabila kelompok setelah pemisah masing-masing memiliki tiga digit dan kelompok awal tidak lebih dari tiga digit. Bilangan tanpa sufiks dan tanpa awalan `Rp` harus memiliki sedikitnya empat digit. Batas kata mencegah angka yang menempel pada kata/satuan lain dianggap nominal.

Parser membagi masukan pada `+`, `;`, baris baru, dan koma di luar token nominal hanya jika setiap segmen memiliki nominal. Jika syarat itu tidak terpenuhi, masukan diperlakukan sebagai satu entri; seluruh nominal yang dikenali dijumlahkan. Teks entri adalah teks segmen setelah token nominal dibuang, spasi berulang diringkas, dan tepi dipangkas. Jika tidak ada nominal yang dikenali, hasilnya kosong.

### 7.2 Normalizer dan fitur

`normalizeText` mengubah teks menjadi huruf kecil, menghapus token nominal serta kata mata uang, mengganti karakter non-huruf dengan spasi, membuang token kurang dari dua karakter, lalu menerapkan peta slang. Contoh pemetaan: `gofood`/`grabfood` menjadi `makan`, `grab`/`gojek` menjadi `ojol`, `shopee` menjadi `belanja`, dan `netflix` menjadi `hiburan`. Peta lengkap ada pada `lib/ml/text_normalizer.dart`.

`extractFeatures` membentuk fitur unigram dan bigram berurutan dari token hasil normalisasi. Implementasi normalisasi dan ekstraksi fitur adalah fungsi Dart tanpa ketergantungan Flutter di `lib/ml/text_normalizer.dart`.

### 7.3 Naive Bayes multinomial

Classifier memiliki kategori `food`, `transport`, `housing`, `shopping`, `entertainment`, `education`, `health`, dan `other` (`lib/ml/category.dart`). Untuk kategori $c$, prior dengan smoothing Laplace adalah:

$$
P(c)=\frac{N_c+\alpha}{N+K\alpha}
$$

Likelihood fitur $f$ menggunakan jumlah fitur kategori dan ukuran kosakata teramati $|V|$:

$$
P(f\mid c)=\frac{n_{f,c}+\alpha}{\sum_{f'\in V}n_{f',c}+|V|\alpha}
$$

Implementasi menetapkan $\alpha=1$ dan $K$ sebagai banyak kategori. Skor dihitung dalam ruang logaritmik, dijumlahkan untuk fitur yang diketahui, lalu dinormalisasi dengan log-sum-exp: untuk skor log $s_c$ dan $m=\max_c s_c$, probabilitasnya $\exp(s_c-m)/\sum_j\exp(s_j-m)$. Fitur yang tidak pernah terlihat saat pelatihan diabaikan pada prediksi. Prediksi mengembalikan urutan kategori, kategori teratas, confidence, dan flag konfirmasi; confidence di bawah `0.6` menandakan perlu konfirmasi. Rumus dan nilai tersebut diimplementasikan pada `lib/ml/naive_bayes_classifier.dart`.

### 7.4 Pembelajaran inkremental

`learn` menambah hitungan untuk setiap kemunculan fitur dan menambah hitungan dokumen kategori menurut `weight`; bobot kurang dari satu ditolak. Nilai balik `LearningDelta` memuat kategori, tambahan dokumen, serta perubahan jumlah fitur (`lib/ml/naive_bayes_classifier.dart`). Dalam alur pencatatan yang ditentukan proyek, kategori yang sama dengan prediksi awal dipelajari dengan bobot 1, sedangkan kategori hasil koreksi dipelajari dengan bobot 3. Teks entri kosong dilewati. Koreksi kategori pada riwayat juga menggunakan bobot 3 setelah transaksi diperbarui; pemilihan kategori yang sama tidak memicu pembelajaran. Alur aplikasi dan repository terkait berada di `lib/features/entry/data/category_learning_service.dart` dan `lib/features/transactions/`.

Hitungan fitur disimpan per pasangan token-kategori pada `TokenCounts`, dan hitungan dokumen per kategori pada `CategoryCounts`. Reset model mengosongkan kedua tabel classifier dan melatih ulang seed; transaksi dan pengaturan tidak ikut dihapus menurut aturan proyek. Skema tabel ada pada `lib/features/transactions/data/database/app_database.dart`; implementasi persistence pada `lib/features/entry/data/drift_classifier_repository.dart`.

### 7.5 Seed dan evaluasi

Aset seed berisi 276 frasa menurut pencarian pola kategori pada `assets/seed/category_seed.json`.

| Kategori | Jumlah frasa seed |
|---|---:|
| `food` | 35 |
| `transport` | 32 |
| `housing` | 35 |
| `shopping` | 35 |
| `entertainment` | 35 |
| `education` | 35 |
| `health` | 35 |
| `other` | 34 |
| **Total** | **276** |

Akurasi yang dilaporkan untuk holdout adalah **41/48 (85,4%)**, diukur di Fase 4A. Dataset holdout bernama `test/fixtures/category_holdout.json`; pengujian classifier terkait ada pada `test/ml/naive_bayes_classifier_test.dart`. Angka ini merupakan hasil pengukuran pada holdout tersebut, bukan jaminan performa pada bahasa, distribusi transaksi, atau populasi lain. Ukuran holdout yang terbatas dan kemiripan bahasa antara seed dan data uji membatasi generalisasi yang dapat disimpulkan. Pencarian jumlah seed menghitung kemunculan nama kategori, bukan menilai kualitas atau keragaman frasa.

## 8. Peramalan saldo

Forecaster menerima allowance, transaksi harian, awal siklus, tanggal uang saku berikutnya, dan tanggal acuan `now`; ia tidak mengambil waktu sistem sendiri (`lib/ml/balance_forecaster.dart`). Pengeluaran sebelum awal siklus atau setelah hari ini diabaikan. Nilai per hari dijumlahkan, lalu dibuat titik kumulatif untuk setiap hari dari awal siklus sampai hari ini, termasuk hari tanpa pengeluaran.

Untuk $n$ titik $(x_i,y_i)$, dengan $x_i$ indeks hari dan $y_i$ total pengeluaran kumulatif, regresi kuadrat terkecil menghitung:

$$
b=\frac{\sum_i(x_i-\bar{x})(y_i-\bar{y})}{\sum_i(x_i-\bar{x})^2},\qquad a=\bar{y}-b\bar{x}
$$

Kemiringan $b$ mewakili laju pengeluaran harian yang diproyeksikan. Proyeksi membutuhkan pengeluaran positif pada sedikitnya tiga hari berbeda. Jika data cukup dan sisa saldo $R=\text{allowance}-\text{pengeluaran kumulatif}$ positif serta $b>0$, jumlah hari menuju saldo habis dihitung sebagai $R/b$ dan tanggal habis adalah hari ini ditambah $\lfloor R/b\rfloor$. Burn rate yang diekspos sebagai Rupiah dibulatkan ke integer.

Anggaran harian aman saat sisa positif adalah:

$$
\text{safeDailyBudget}=\left\lfloor\frac{R}{\max(1,\text{hari menuju uang saku berikutnya})}\right\rfloor
$$

Jika $R\leq0$, status menjadi `danger`, `isOverspent` bernilai benar, anggaran aman nol, dan `runOutDate` null. Data kurang dari tiga hari menghasilkan `insufficient`. Jika $b\leq0$, status `safe` dan `runOutDate` null. Selain itu, status `safe` jika tanggal habis tidak sebelum tanggal uang saku; status `warning` jika selisihnya paling banyak tiga hari; selebihnya `danger`. Status dan batas tersebut ada di `lib/ml/balance_forecaster.dart`.

Tanggal siklus dihitung dari hari yang dikonfigurasi 1–31 dan dipotong ke hari terakhir bulan yang lebih pendek, melalui utilitas `lib/core/date_utils.dart`. Batas tanggal yang digunakan forecaster berupa tanggal kalender lokal tanpa komponen waktu.

## 9. Desain antarmuka

### Gaya dan token warna

Antarmuka menggunakan gaya gelap, padat, tegas, dengan garis pemisah hairline dan satu aksen biru. Palet yang ditetapkan pada `lib/theme/palette.dart`:

| Token | Nilai | Makna |
|---|---|---|
| `bg` | `#0C0C10` | Latar aplikasi |
| `surface` | `#111116` | Permukaan sel dan kontrol |
| `surfaceHover` | `#17171D` | Hover/seleksi |
| `line` | `#25252D` | Garis hairline |
| `lineStrong` | `#3A3A45` | Garis tegas/fokus |
| `text` | `#F2F2F5` | Teks utama |
| `muted` | `#8B8B96` | Teks sekunder |
| `faint` | `#5C5C68` | Teks tersier/nonaktif |
| `accent` | `#4C8DFF` | Aksen dan seleksi |
| `green` | `#34C98E` | Status aman |
| `amber` | `#F5A524` | Status peringatan |
| `red` | `#FF5470` | Status bahaya |

### Tipografi, kepadatan, dan responsivitas

`lib/theme/spacing.dart` menetapkan ukuran termasuk top bar dan tab bar 48 px, header tabel 28 px, baris tabel 36 px (52 px untuk tampilan ponsel), kontrol 32/36 px, padding halaman 12/16 px, garis 1 px, target sentuh ponsel minimal 44 px, dan lebar panel samping 320 px. Token ukuran huruf mencakup wordmark 14, judul sel 20 (16 di ponsel), judul bagian 16, isi/baris 13, label mono 10–11, dan angka KPI 24. Keluarga font yang aktif dan pemetaan persis style tidak dipastikan dari berkas yang diizinkan untuk diperiksa; konfigurasi berada di `lib/theme/typography.dart`.

Shell menggunakan tiga rentang: ponsel di bawah 800 px, tablet mulai 800 px, dan lebar mulai 1100 px (`lib/theme/breakpoints.dart`). Ponsel menempatkan konten di antara top bar dan tab bar; tablet menambahkan navigasi samping; layar lebar menambahkan panel kanan. Ukuran minimum yang ditetapkan adalah 360 px. Implementasi shell tercantum pada `lib/ui/shell/phone_shell.dart`, `lib/ui/shell/tablet_shell.dart`, dan `lib/ui/shell/app_shell.dart`.

### Layar dan pemuatan

| Layar | Tujuan | Sumber implementasi |
|---|---|---|
| Beranda | Ringkasan saldo/proyeksi, kategori, dan transaksi terbaru | `lib/features/insights/presentation/home_screen.dart` |
| Catat | Input teks, preview nominal/kategori, konfirmasi | `lib/features/entry/presentation/entry_screen.dart` |
| Riwayat | Pencarian/filter dan daftar transaksi | `lib/features/transactions/presentation/history_screen.dart` |
| Statistik | Grafik pengeluaran | `lib/features/insights/presentation/statistics_screen.dart` |
| Pengaturan | Uang saku, siklus, dan pengelolaan model/data | `lib/features/transactions/presentation/settings_screen.dart` |

Pemuatan memakai skeleton datar dan overlay operasi. Konstanta menyatakan durasi minimum skeleton awal 1200 ms dan operasi 700 ms (`lib/core/constants.dart`). Penghitung operasi bersama mengaktifkan state sibuk dan menunggu durasi minimum sambil menjalankan aksi (`lib/core/operation_controller.dart`). Detail tampilan loading yang lain berada di `lib/ui/widgets/skeleton/`.

Label antarmuka menggunakan bahasa Indonesia; format Rupiah dan tanggal tersedia di `lib/core/money_format.dart` dan `lib/core/date_utils.dart`. Format nominal standar memakai pemisah lokal Indonesia dengan awalan `Rp`; format grafik ringkas menggunakan akhiran `rb`/`jt` tanpa awalan tersebut.

### Tampilan antarmuka

| Layar | Ponsel (360 px) | Tablet (800 px) |
|---|---|---|
| Beranda | <img src="screenshot/beranda-360.png" alt="Beranda 360 px" width="400"> | <img src="screenshot/beranda-800.png" alt="Beranda 800 px" width="400"> |
| Catat | <img src="screenshot/catat-360.png" alt="Catat 360 px" width="400"> | <img src="screenshot/catat-800.png" alt="Catat 800 px" width="400"> |
| Riwayat | <img src="screenshot/riwayat-360.png" alt="Riwayat 360 px" width="400"> | <img src="screenshot/riwayat-800.png" alt="Riwayat 800 px" width="400"> |
| Statistik | <img src="screenshot/statistik-360.png" alt="Statistik 360 px" width="400"> | <img src="screenshot/statistik-800.png" alt="Statistik 800 px" width="400"> |
| Pengaturan | <img src="screenshot/pengaturan-360.png" alt="Pengaturan 360 px" width="400"> | <img src="screenshot/pengaturan-800.png" alt="Pengaturan 800 px" width="400"> |

## 10. Strategi pengujian

Suite tersusun berdasarkan domain pada `test/`. Pengujian `test/ml/` mencakup parser nominal, normalizer, classifier, dan forecaster. `test/core/` mencakup pemformatan uang, utilitas tanggal, serta controller operasi. Pengujian fitur mencakup layanan pembelajaran, provider proyeksi/riwayat, repository Drift dan in-memory, serta layar. Pengujian shell berada di `test/ui/`.

Strategi yang sesuai adalah menjalankan unit test untuk fungsi ML deterministik dan tanggal/uang, pengujian repository/provider untuk aliran data, serta widget test untuk interaksi dan tata letak. Daftar berkas pengujian yang tersedia dapat ditinjau pada `test/ml/`, `test/core/`, `test/features/`, dan `test/ui/`. Tidak ada hasil pengujian atau analisis statis yang dilaporkan dalam dokumen ini.

## 11. Batasan dan pekerjaan lanjutan

- Multinomial Naive Bayes menggunakan representasi unigram/bigram dan mengasumsikan kontribusi fitur melalui likelihood kategorinya; konteks urutan kalimat di luar bigram tidak dimodelkan (`lib/ml/text_normalizer.dart`, `lib/ml/naive_bayes_classifier.dart`).
- Seed berjumlah 276 frasa dan holdout yang menjadi dasar angka evaluasi berjumlah 48 frasa; hasil tersebut belum membuktikan generalisasi luas (`assets/seed/category_seed.json`, `test/fixtures/category_holdout.json`).
- Proyeksi memakai regresi linier sederhana atas pengeluaran kumulatif; perubahan perilaku mendadak atau pola musiman tidak dimodelkan (`lib/ml/balance_forecaster.dart`).
- Skema pengaturan memuat allowance bulanan dan hari awal siklus, tetapi tidak menyediakan budget per kategori (`lib/features/transactions/data/database/app_database.dart`).
- Penghapusan transaksi bersifat permanen menurut alur produk; tidak ada pemulihan melalui undo yang menjadi bagian ruang lingkup.
- OCR struk belum diimplementasikan dan tidak tersedia untuk alur saat ini (`pubspec.yaml`, `lib/ml/`).
- Berkas dan konfigurasi worker SQLite untuk web tidak dipastikan dari pemeriksaan terbatas ini.
- Kualitas proyeksi dan kategori bergantung pada data yang dicatat; pengeluaran yang tidak dicatat tidak dapat diperhitungkan.

## 12. Cara menjalankan

### Prasyarat

- Flutter SDK dan Dart SDK yang kompatibel dengan constraint `sdk: ^3.14.0` pada `pubspec.yaml`.
- Untuk pengembangan browser, Chrome dan konfigurasi platform web Flutter yang sesuai. Versi minimum Flutter/Chrome tidak ditentukan di berkas yang diperiksa.

### Perintah

```powershell
flutter pub get
 dart run build_runner build -d
flutter run -d chrome
flutter test
```

Baris generator menggunakan `drift_dev` dan `build_runner`; berkas hasil generator Drift tidak diedit manual. Hapus spasi awal sebelum `dart` jika menyalin blok perintah sebagai satu rangkaian PowerShell.

Android merupakan target pengiriman. Pengujian OCR Android tidak relevan pada implementasi saat ini karena paket ML Kit dan `image_picker` tidak terdaftar dan jalur pembaca struk belum ada. Kebutuhan konfigurasi Android tambahan di luar dependency yang terdaftar tidak dipastikan dari berkas yang diizinkan.

## 13. Peta file sumber

| Topik | Berkas sumber |
|---|---|
| Dependency, SDK, aset | `pubspec.yaml` |
| Parser nominal | `lib/ml/amount_parser.dart` |
| Normalisasi dan fitur | `lib/ml/text_normalizer.dart` |
| Enum kategori | `lib/ml/category.dart` |
| Naive Bayes dan delta pembelajaran | `lib/ml/naive_bayes_classifier.dart` |
| Seed classifier dan persistence | `assets/seed/category_seed.json`, `lib/features/entry/data/classifier_seed_loader.dart`, `lib/features/entry/data/drift_classifier_repository.dart` |
| Peramalan | `lib/ml/balance_forecaster.dart`, `lib/features/insights/providers/forecast_provider.dart` |
| Tanggal dan siklus uang saku | `lib/core/date_utils.dart` |
| Format Rupiah | `lib/core/money_format.dart` |
| Durasi skeleton dan operasi sibuk | `lib/core/constants.dart`, `lib/core/operation_controller.dart` |
| Skema database | `lib/features/transactions/data/database/app_database.dart` |
| Warna dan jarak | `lib/theme/palette.dart`, `lib/theme/spacing.dart` |
| Breakpoint, tipografi, dan shell | `lib/theme/breakpoints.dart`, `lib/theme/typography.dart`, `lib/ui/shell/` |
| Layar dan provider fitur | `lib/features/entry/`, `lib/features/transactions/`, `lib/features/insights/` |
| Pengujian | `test/ml/`, `test/core/`, `test/features/`, `test/ui/` |

---

Baris README: dihitung saat pembuatan berkas.
Tidak dipastikan: versi minimum Flutter/Chrome, font aktif, path route persis, nilai awal pengaturan, dan konfigurasi SQLite web.
