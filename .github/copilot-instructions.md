# KasKu — Copilot Instructions

## 1. Product

KasKu is an offline-first Flutter (Dart) app for Indonesian university students who run out of money before the month ends because they never log their expenses. Primary target: Android phones and tablets. Development target: Chrome (`flutter run -d chrome`).

Core idea: log an expense by typing one casual Indonesian sentence, e.g. `geprek + es teh 18rb`. The app extracts the amount, predicts the category with a tiny on-device ML model that keeps learning from the user's corrections, and projects the date the allowance will run out.

Features in priority order:
1. Quick entry: free text -> amount + category preview -> confirm.
2. On-device category classifier (multinomial Naive Bayes) with incremental learning.
3. Balance projection using least-squares linear regression.
4. History, statistics, settings.
5. Optional: receipt photo -> ML Kit OCR -> total + merchant -> same classifier (Android only, cannot run in Chrome).

Non-goals: no backend, no accounts, no network calls (the only exception is `google_fonts` downloading fonts on first launch and caching them), no analytics, no ads, no multi-currency (Rupiah only).

Language: all UI strings in casual Indonesian. All code identifiers, file names and tests in English.

## 2. Tech stack

Do not add any dependency that is not listed here without asking first.

- Flutter stable, Dart 3, null safety, `flutter_lints`.
- Material widgets: keep the import style already used in `lib/` (the project uses `material_ui`). Never introduce deprecated Material imports.
- State: `flutter_riverpod` using `Notifier` / `AsyncNotifier` / `StreamProvider`. No code generation for Riverpod, no `StateNotifier`, no `ChangeNotifier`.
- Navigation: `go_router`.
- Storage: `drift` + `drift_flutter` (SQLite). Dev: `drift_dev`, `build_runner`.
- Formatting: `intl` with `id_ID` locale.
- UI: `google_fonts`, `flutter_animate`, `fl_chart`, `lucide_icons_flutter` (thin line icons; check the real icon names in the package before using them, prefer the thin stroke-weight variants when available).
- `pixelarticons` is no longer used: remove it from `pubspec.yaml` and delete every import of it.
- Tests: `flutter_test`, `mocktail`.
- Phase 6 only: `google_mlkit_text_recognition`, `image_picker`.
- Platforms: Android is the shipping target. Development runs in Chrome (`flutter run -d chrome`). Phase 6 plugins (ML Kit) only work on Android.

Use current, non-deprecated Flutter APIs (e.g. `PopScope`, `Color.withValues`, `WidgetStateProperty`).

## 3. Folder structure

```
lib/
  main.dart
  app.dart
  core/            money_format.dart, date_utils.dart, constants.dart,
                   operation_controller.dart
  theme/           palette.dart, typography.dart, spacing.dart, app_theme.dart, breakpoints.dart
  ui/
    shell/         app_shell.dart, phone_shell.dart, tablet_shell.dart, top_bar.dart,
                   side_nav.dart, bottom_tab_bar.dart, right_panel.dart,
                   nav_destination.dart
    widgets/       app_wordmark, app_button, app_icon_button, app_tag, info_banner,
                   search_field, select_field,
                   hairline_grid, hairline_cell, category_cell, stat_cell,
                   data_table_view, usage_bar, key_value_row, confirm_dialog,
                   skeleton/
    screens/       shell_preview_screen.dart (temporary)
  features/
    entry/         presentation/, providers/
    transactions/  data/ (drift tables, dao, repository impl), domain/ (models, repository interface), presentation/, providers/
    insights/      presentation/, providers/
    settings/      presentation/, providers/
  ml/              text_normalizer.dart, amount_parser.dart, category.dart,
                   naive_bayes_classifier.dart, balance_forecaster.dart,
                   receipt_reader.dart (phase 6)
assets/
  seed/            category_seed.json
test/              mirrors lib/
```

Rules:
- `lib/ml/` is pure Dart. No Flutter imports, no I/O, deterministic, every public function unit tested.
- UI widgets contain no business logic. Logic lives in providers, repositories and `lib/ml/`.
- Shared widgets in `lib/ui/widgets/`, one widget per file. Feature widgets stay inside their feature.
- A widget file over ~120 lines must be split.
- Every visible string must be a needed label, value, action, or status. Do not show taglines, version labels, or text that repeats a nearby label or heading.
- Loading data uses a flat pulse skeleton with square corners; keep the original screen mounted beneath its opaque overlay.

## 4. Design system

### 4.1 Direction

There is exactly ONE visual style: the ArtCraft Launcher style. Dark, dense, sharp, hairline grid, uppercase monospace labels, one blue accent. The ArtCraft screenshot attached to the chat is the source of truth: when this section and the screenshot differ, follow the screenshot.

Forbidden: pixel fonts, glitch or glow effects, scanlines, gradients, rounded corners, elevation or drop shadows, emoji, Material default look (rounded cards, ripple, filled tonal buttons), more than one button style family.

The UI is compact and information-dense but always aligned on the 4px grid and separated by 1px hairlines instead of whitespace.

### 4.2 Colors (only from `Palette`, never hardcode colors in widgets)

| Token | Hex | Use |
|---|---|---|
| bg | 0xFF0C0C10 | app background |
| surface | 0xFF111116 | bars, cells, inputs |
| surfaceHover | 0xFF17171D | hover, pressed, selected row |
| line | 0xFF25252D | every 1px border and divider |
| lineStrong | 0xFF3A3A45 | hovered outlines, focused input |
| text | 0xFFF2F2F5 | primary text, solid button fill |
| muted | 0xFF8B8B96 | secondary text, mono labels |
| faint | 0xFF5C5C68 | disabled, tertiary text |
| accent | 0xFF4C8DFF | links, selected indicator, info banner, chart bars |
| green | 0xFF34C98E | safe status only |
| amber | 0xFFF5A524 | warning status only |
| red | 0xFFFF5470 | danger status only |

Rules:
- Neutrals carry the whole UI. Chromatic colors appear only in small things: 1px borders, 10-13px text, 2px indicators, 4px usage bars, tags.
- Tinted fills use at most 12% alpha. Never fill a large area with a chromatic color.
- `accent` is the only brand color. `green`, `amber`, `red` mean status and nothing else.
- Hover or pressed cell: `surfaceHover` fill plus a 2px top border in the cell's tone (`accent` by default, status tone for status cells).

### 4.3 Typography (`lib/theme/typography.dart`)

- Wordmark: `AppTypography.wordmark`, a single constant. Uppercase, white (`text`), bold, extended (wide) letterforms. Start with `GoogleFonts.syncopate` w700, size 14, `letterSpacing: 2`, compare it with the ArtCraft wordmark in the screenshot, and if it is not close try `GoogleFonts.michroma` or `GoogleFonts.unbounded`; keep whichever is closest. Plain text only, no layers, no effects.
- Headings and body: `GoogleFonts.inter`. Cell titles 20 w700, section titles 16 w700, row titles 13 w600, body 13 (`muted` for secondary), `letterSpacing: -0.2` on headings.
- Labels, buttons, tags, table headers, numbers: `GoogleFonts.jetBrainsMono`, UPPERCASE for labels, `letterSpacing: 1.2`. Sizes: tags and meta 10, buttons and toolbar 11 (w600), table header 10.
- Amounts: JetBrains Mono with tabular figures, 13 in rows (right aligned), 24 in KPI cells (w600).
- Minimum sizes: 10 for mono caps, 12 for everything else. Layouts must survive text scale 1.3 (labels may ellipsize, nothing overflows).

### 4.4 Density and shape (all sizes live as constants in `lib/theme/spacing.dart`)

- Radius 0 everywhere, elevation 0, no shadows. Configure globally in `ThemeData`.
- 1px `line` hairlines. Neighboring cells share one border (never a doubled 2px border).
- Heights: top bar 48, tab bar 48, table header 28, table row 36 (tablet) / 52 two-line (phone), buttons and inputs 32 (tablet) / 36 (phone). On phone the tappable area is always at least 44dp even when the visible control is smaller (pad the hit area, not the visuals).
- On phone, show the `CATAT` action only in the top bar. On tablet and wide, show it once in the screen heading row.
- Important KPI values must fit without truncation; use scaled-down text when needed, and let delta text wrap.
- Padding: page 12 (phone) / 16 (tablet), cell 12 (phone) / 16 (tablet), control gap 8.
- Sections are separated by hairlines, not by large vertical gaps (max 12).
- Icons: `lucide_icons_flutter`, 16 in buttons and tags, 18 in tabs and nav, 20 in icon tiles, stroke as thin as the package allows.

### 4.5 Shared widgets (build these, reuse everywhere, delete the old pixel/glow ones)

- `AppWordmark`: "KASKU" with `AppTypography.wordmark`.
- `AppButton`: exactly two variants.
  - `solid`: the main action of an area (white fill, near-black mono caps text). At most one per toolbar, cell or panel.
  - `outline`: supporting actions (transparent, 1px `line` border, `text` color). Hover or pressed: `lineStrong` border and `surfaceHover` fill.
  - Disabled: `faint`. Optional leading or trailing icon (e.g. an up-right arrow for "open" links). Pressed state is a color change only, no movement.
- `AppIconButton`: square, 1px `line` border, 16 icon.
- `AppTag(text, tone)`: tones `neutral`, `info`, `success`, `warning`, `danger`. Mono caps 10, padding 6x2, 1px border in the tone at 40% alpha, fill in the tone at 10% alpha, text in the tone. `neutral` is `line` border and `muted` text. A tag labels a status or category and is never tappable.
- `InfoBanner(tone, tag, message, linkLabel, action, onClose)`: strip below the top bar. Tone fill 8%, 1px border in the tone at 35%, a leading solid tag, one-line message on tablet and wide, up to two lines on phone without ellipsis, optional muted mono link label with an up-right arrow, optional trailing `AppButton.solid`, and a close `AppIconButton`. Used for the forecast alert: `info` when safe, `warning` or `danger` otherwise.
- `HairlineGrid`: columns by available width: phone 1 (2 for KPI cells), tablet 3, wide 4. Cells share borders, no gaps.
- `HairlineCell`: `surface` fill, hover/pressed behavior from 4.2.
- `CategoryCell` (modeled on the ArtCraft app card), top to bottom:
  1. meta row, mono 10 `muted`: `TERPAKAI Rp420.000 -> BUDGET Rp600.000`, where the budget part uses the status tone, and a trailing "RIWAYAT" link label with an up-right arrow;
  2. header: 40x40 icon tile (1px border) + category name (Inter 20 w700; 16 on phone); one muted description line (e.g. "18 transaksi bulan ini");
  3. status `AppTag` (AMAN / WASPADA / BAHAYA);
  4. `UsageBar` with a mono percentage;
  5. up to two `KeyValueRow`s (e.g. RATA-RATA/HARI, TERAKHIR);
  On phone, show 1 to 4 only; the cell opens details on tap. On tablet and wide, keep the `RIWAYAT` link; do not duplicate `CATAT` inside category cells.
- `StatCell`: mono caps label, big mono number, optional non-redundant delta line in tone color. Fit KPI numbers with `FittedBox(fit: BoxFit.scaleDown)` rather than truncating them; delta text may wrap.
- `DataTableView`: GitHub-style dense table. Sticky header (mono caps 10, `muted`, 28 high), rows 36 high, hover `surfaceHover`, selected row has a 2px `accent` left border, amounts right aligned in mono. Columns: TANGGAL, CATATAN, KATEGORI (neutral tag), NOMINAL. Phone renders two-line rows: note + amount on top, date + category tag below. Deletion is permanent and only available in transaction details; never use swipe-to-delete.
- `UsageBar`: 4px high, `line` track, tone fill, no segments, optional mono label.
- `KeyValueRow`: mono 11, key `muted`, value `text`, hairline bottom.
- `SideNav` (tablet): icon rail 56 wide from 800 up to 1099, 208 wide with labels from 1100. Hairline right border. Selected item: `surfaceHover` fill, 2px `accent` left border, `text` color; others `muted`.
- `BottomTabBar` (phone): 4 equal cells divided by hairlines, top hairline, 18 icon + mono 10 label. Selected: `text` color and a 2px `text` top border; others `muted`.
- `RightPanel` (wide only, 320 wide, full height from below TopBar, hairline left border): top-aligned forecast summary; selected transaction details appear only on Riwayat.
- `ConfirmDialog`: shared square-corner confirmation with mono title, message, one solid action, and outline `BATAL`.
- Skeleton primitives: `SkeletonPulse` shares one 1200ms color controller; `SkeletonBlock`, `SkeletonCell`, `SkeletonTableRows`, and opaque `BusyOverlay` keep layout dimensions stable. Static `surfaceHover` when animations are disabled.
- `TopBar`: 48 high, bottom hairline. Left: `AppWordmark` only. Right: icon buttons, each in its own 48 wide cell with a left hairline (like ArtCraft's window controls). The search icon opens `RIWAYAT` with its search field focused; do not show a notification bell. On phone the compact solid `CATAT` button sits here.

### 4.6 Responsive shell

Breakpoints live in `theme/breakpoints.dart`: phone below 800, tablet from 800, wide from 1100. Minimum supported width is 360. No fixed max-width wrapper anywhere: the layout is fluid and must be checked at 360, 412, 800, 1024 and 1440.

- Phone: `TopBar` + scrollable content + `BottomTabBar` (BERANDA, RIWAYAT, STATISTIK, PENGATURAN). `CATAT` appears only in the top bar. Beranda has no toolbar; search and filters are only in Riwayat. Keep one screen of information dense but uncluttered.
- Tablet: full-width `TopBar`, below it `SideNav` + content. Content uses the 3-column `HairlineGrid` and the full `DataTableView`; `CATAT` appears once in the screen heading row.
- Wide: tablet layout plus `RightPanel`, 4-column grid.
- The Catat flow opens as a 420 wide side panel on tablet and wide, and as a full-height bottom sheet on phone. Close an open sheet or panel if the viewport crosses the phone/tablet breakpoint.
- Phone transaction details use a full-width bottom sheet attached to the bottom, content-height up to 80% of the viewport, with an accessible delete icon. Tablet and wide details provide an icon delete action. Details only show a transaction still present in the visible list.

### 4.7 Motion

Minimal. 120ms color transitions for hover and pressed states, a 160ms `UsageBar` fill, and the shared flat skeleton pulse between `surfaceHover` and `line` over 1200ms. No entrance animations, gradients, or shimmer. Skip all animation when `MediaQuery.disableAnimationsOf(context)` is true.

### 4.8 Microcopy (Indonesian, mono caps for labels)

`BERANDA`, `CATAT`, `RIWAYAT`, `STATISTIK`, `PENGATURAN`, `SISA BUDGET`, `PROYEKSI HABIS`, `TERPAKAI`, `BUDGET`, `AMAN`, `WASPADA`, `BAHAYA`, `CARI CATATAN`, `PILIH KATEGORI`, `SIMPAN`, `BATAL`, `NOMINALNYA MANA?`, `BELUM ADA CATATAN`. Forecast sentence: "Uangmu diperkirakan habis tanggal 24 Des, 3 hari sebelum uang saku masuk." Currency always `Rp18.000` through `core/money_format.dart`.

- Forecast banner: insufficient: "Catat pengeluaran di 3 hari berbeda supaya proyeksi muncul."; safe: "Uangmu aman sampai uang saku masuk tanggal 1 Jan."; warning/danger: "Uangmu diperkirakan habis tanggal 24 Des, 3 hari sebelum uang saku masuk."; overspent: "Uang sakumu sudah habis, kelebihan Rp70.000." Forecast sentence dates use title-case month abbreviations (e.g. `24 Des`); KPI dates use uppercase (e.g. `24 DES`).
- Forecast KPIs: insufficient `PROYEKSI HABIS` is `—` with `DATA BELUM CUKUP`; safe is `AMAN` with the next allowance date; warning/danger show the run-out date with `N HARI SEBELUM UANG SAKU`; overspent is `HABIS`. `SISA BUDGET` shows the signed remaining amount and `BATAS AMAN Rp48.000/HARI`, or `MELEBIHI UANG SAKU` when overspent. `RATA-RATA/HARI` has no delta.

Do not show raw transaction source names, version labels, taglines, or nearby duplicate labels.

## 5. Screens

All screens live inside the responsive shell from 4.6. Every screen handles loading, empty and error states explicitly (`AsyncValue.when`).

1. **Beranda**: heading row with one `CATAT` action on tablet/wide (phone action stays in `TopBar`), `InfoBanner` with the forecast, a KPI `HairlineGrid` of `StatCell`s (SISA BUDGET, TERPAKAI HARI INI, RATA-RATA/HARI, PROYEKSI HABIS; 2x2 on phone, 4 across on tablet) without delta text that repeats a KPI label, a fixed-grid `HairlineGrid` of `CategoryCell`s, and a `DataTableView` with the 5 latest transactions and a "LIHAT SEMUA" link. Beranda has no search, sort, filter or grid/list toggle.
2. **Catat**: one multiline mono text field, live preview of parsed entries as a small table (amount, category tag, editable), category chips under `PILIH KATEGORI` when confidence < 0.6, `AppButton.solid` `SIMPAN` and `AppButton.outline` `BATAL`. Multiple parsed items can be edited before saving. Save every transaction before learning its final category from its amount-free entry text. Learn with weight 3 if its final category differs from the original prediction (including a category chip selection), otherwise weight 1; skip empty text.
3. **Riwayat**: full `DataTableView` with month, category and search filters. Tablet and wide: selecting a row shows its details in the right panel or a side panel; phone: tap opens a full-width, content-height bottom sheet capped at 80% of screen height. Details only show a transaction that remains in the currently visible list. Delete permanently only with the detail icon (phone sheet or tablet/wide panel); after deletion clear selection and show the empty state. No swipe, snackbar, toast or undo. Changing a category triggers classifier learning. Update the transaction first, then learn its note in the new category with weight 3; selecting the same category does not learn.
4. **Statistik**: `fl_chart` inside hairline cells: bar chart per category and a cumulative spending line with the regression line extended to the run-out date. Bars use `accent`, the regression line is dashed `muted`, the run-out marker uses the status tone. Sharp bars, 1px lines, mono axis labels. Rupiah axis labels use compact `rb`/`jt` units without `Rp`, with 3-5 integral intervals; date labels fit inside the chart and are limited to 4 on phone and 6 on tablet/wide.
5. **Pengaturan**: monthly allowance (Rp), day of month the allowance arrives, reset learned model, and the shared forecast summary below the form on phone/tablet (wide shows it only in `RightPanel`). Align `SIMPAN`, `ISI DATA CONTOH`, and `RESET MODEL` to the left with their labels; only `SIMPAN` is solid, and its success status is mono 11 below the button. Do not add an About section or version label.
   - Add a `DATA` section with `ISI DATA CONTOH` and permanent `HAPUS SEMUA RIWAYAT`; explain that classifier data is retained. Confirm bulk deletion with the actual transaction count. Success statuses appear inline, never in SnackBar/toast/temporary bars.
   - Boot/refresh and every data write show a shared opaque skeleton overlay: 1200ms minimum at boot and 700ms minimum per operation, with actions executing immediately. Use skeletons for Catat save, single/bulk delete, demo insertion, settings save, model reset, and category changes; never for navigation, sheets, dialogs, filtering, or search.

## 6. Data model (drift)

Money is always `int` Rupiah. Never `double`.

- `Transactions`: `id` (auto), `amountRp` (int), `note` (text), `category` (text, enum name), `createdAt` (dateTime), `source` (text: `typed` | `ocr`).
- `TransactionRepository.deleteAll()` permanently removes only transaction rows; classifier counts and settings remain unchanged.
- `AppSettings` (single row): `monthlyAllowanceRp` (int), `cycleStartDay` (int 1-31).
- `TokenCounts`: `token` (text), `category` (text), `count` (int). Primary key (token, category).
- `CategoryCounts`: `category` (text, primary key), `docs` (int).

Repository interfaces live in `domain/`, implementations in `data/`. Providers expose streams so the UI updates reactively. Never edit generated `*.g.dart` files; regenerate with `dart run build_runner build -d`.

## 7. ML specification (`lib/ml/`)

### 7.1 Category enum

`food` (MAKAN), `transport` (TRANSPORT), `housing` (KOS & TAGIHAN), `shopping` (BELANJA), `entertainment` (HIBURAN), `education` (KULIAH), `health` (KESEHATAN), `other` (LAINNYA). Each has an Indonesian label. No colors.

### 7.2 Amount parser

`List<ParsedEntry> parseEntries(String input)` returns `ParsedEntry(amountRp, text)`.

- Recognized forms: `18rb`, `18 rb`, `18ribu`, `18k`, `18.000`, `18000`, `rp 18.000`, `rp18000`, `1,5jt`, `1.5 juta`, `2jt`, `7,5rb`.
- With a unit suffix (`rb`, `ribu`, `k`, `jt`, `juta`), `.` and `,` are decimal separators: `1,5jt` = 1500000, `7,5rb` = 7500.
- Without a unit, `.` or `,` followed by exactly 3 digits is a thousands separator: `18.000` = 18000, `1.500` = 1500.
- A number without a unit and without the `rp` prefix is an amount only when it has at least 4 digits; unit suffixes must end at a word boundary, so `2 potong` and the `2` in `2 kg beras 30rb` are not amounts.
- Split into multiple entries on `+`, `,`, `;` or newline only if every segment contains an amount: `geprek 15rb + es teh 5rb` -> two entries. Otherwise it is one entry and the single amount applies to the whole text: `geprek + es teh 18rb` -> one entry of 18000.
- If an unsplit entry contains more than one amount, sum them. Entry text is the trimmed segment with amount tokens removed and repeated whitespace collapsed; it may be empty.
- No amount found -> return an empty list (UI shows `NOMINALNYA MANA?`).
- Cover all the examples above in `test/ml/amount_parser_test.dart`.

### 7.3 Text normalizer

Lowercase, remove amount tokens and currency words (`rp`, `rb`, `ribu`, `k`, `jt`, `juta`), replace non-letters with spaces, drop tokens shorter than 2 chars, apply a small const slang map (e.g. `gofood` -> `makan`, `grab` -> `ojol`). Output is a token list. Features for the classifier are unigrams plus bigrams.

### 7.4 Naive Bayes classifier

- Multinomial Naive Bayes, Laplace smoothing alpha = 1, computed in log space, probabilities normalized with log-sum-exp.
- Laplace smoothing alpha = 1 applies to class priors and feature likelihoods. Vocabulary size is the number of unique observed features.
- API: `Prediction predict(String text)` returns all categories ranked by probability, with top category, confidence and a `needsConfirmation` flag at confidence < 0.6.
- Tokens not seen in training are ignored at prediction time.
- `learn(String text, Category category, {int weight = 1})` returns a `LearningDelta`; weight must be at least 1. Weight `w` adds `w` to every occurrence of each extracted feature and `w` to the category document count.
- The classifier constructor accepts initial token counts and document counts, copies them, and exposes immutable count snapshots.
- Persistence: counts loaded from `TokenCounts` / `CategoryCounts` into memory at startup, written through on every `learn`. The classifier class itself stays pure; persistence is done by a repository that feeds it counts.
- Catat learns after transactions are saved: weight 3 when the final category differs from the original prediction, otherwise weight 1; empty entry text is skipped. Riwayat category changes update the transaction before learning the note with weight 3; same-category selection, demo insertion, and delete never learn.
- When counts are empty, seed the model once from `assets/seed/category_seed.json`. Reset clears only `TokenCounts` and `CategoryCounts`, then trains and persists the seed again; transactions and settings are unchanged.
- Seed keyword mapping: `pulsa`, `kuota`, `token listrik`, `wifi`, `air galon`, and `kos` are `housing`; `print`, `fotokopi`, `buku`, `UKT`, and `alat tulis` are `education`; `skincare`, `baju`, and `belanja online` are `shopping`; `vitamin`, `apotek`, `obat`, and `dokter` are `health`. This mapping takes precedence over any `FakeEntryAnalyzer` keyword mapping.
- Seeding: when `TokenCounts` is empty, train from `assets/seed/category_seed.json` (list of `{text, category}`, at least 30 realistic Indonesian student phrases per category, e.g. geprek, es teh, ojol, parkir, bensin, kos, token listrik, pulsa, kuota, fotokopi, print, buku, UKT, nonton, netflix, skincare, vitamin, apotek).
- Confidence threshold: top probability < 0.6 means "needs confirmation".
- Tests: learning shifts the prediction toward the corrected category; accuracy on a held-out list of at least 40 phrases is >= 0.8.

### 7.5 Balance forecaster

Pure function `Forecast forecast({required int allowanceRp, required List<DailySpend> spends, required DateTime cycleStart, required DateTime nextAllowance, required DateTime now})`.

- Build one point per local calendar day from `cycleStart` through today (x = day index from 0, y = cumulative Rp); days without spending carry the previous cumulative value. Ignore spending before `cycleStart` and after today. A data day is a day with spending above Rp0; fewer than 3 distinct data days returns `Forecast.insufficient`.
- Fit `y = a + b*x` with ordinary least squares; regression may use `double` internally, and `b` is the projected daily burn.
- `remaining = allowanceRp - spentSoFar`, `daysLeft = remaining / b`, and `runOutDate` is the date-only value for today plus `floor(daysLeft)`.
- `safeDailyBudget = remaining ~/ max(1, daysUntilNextAllowance)` when remaining is positive; otherwise it is 0. All money inputs and outputs are `int`, and dates have no time component.
- When `remaining <= 0`, return status `danger`, set `isOverspent`, and keep `runOutDate` null; never report a past run-out date for overspending.
- Cycle dates use the configured day from 1-31, clamped to the last day of shorter months.
- Status: `safe` if `runOutDate >= nextAllowance`, `warning` if `nextAllowance - runOutDate <= 3 days`, otherwise `danger`.
- If `b <= 0` the status is `safe` and `runOutDate` is null.
- `Forecast` is immutable. `now` is a parameter, never `DateTime.now()` inside the function.
- The statistics projection is a dashed segment from `(today, spentSoFar)` to `(runOutDate, allowance)`. Omit it for insufficient data or overspending.
- Tests: steady spending, accelerating spending, zero spending, fewer than 3 data days, overspent allowance, exact safe/warning/danger boundaries, gaps between data days, and spends outside the cycle.

### 7.6 Receipt reader (phase 6 only)

ML Kit text recognition on a photo (Android only). Total = the largest amount on a line containing `TOTAL`, `GRAND TOTAL` or `JUMLAH`, falling back to the largest amount overall. Merchant = first non-empty line. The merchant text goes through the same classifier. The result is shown in the parse preview as an editable entry, never saved silently.

## 8. Code quality rules

- No comments and no doc comments in code. Names must explain themselves.
- Immutable models (`final` fields, `const` constructors), `sealed` classes or enums for states.
- No `dynamic`, no `print`, avoid `!` unless provably safe, no unused code, no TODO stubs, no `lorem ipsum`. Placeholder data must be realistic Indonesian student expenses.
- No `setState` for shared state, no business logic in `build`.
- `dart format` clean, zero analyzer warnings.
- No hardcoded colors, font families or magic numbers in widgets; use `Palette`, typography helpers and `spacing.dart` constants.
- Important KPI values must never end in ellipses; the forecast banner may wrap to two lines on phone, and delta text may wrap instead of truncating.
- Every visible string must serve a necessary label, value, action, or status. Remove taglines, version labels, and text repeating a nearby label or heading. Format negative Rupiah with the sign before the currency symbol, e.g. `-Rp70.000`.
- Never display the raw transaction source in detail views.
- Every visible control must have a working action; do not leave placeholder no-op controls or duplicate the phone `CATAT` action.
- Transaction deletion is permanent and available only in the detail sheet/panel. Do not use undo, restore, swipe-to-delete, SnackBar, toast, or temporary bottom bars.
- Bulk transaction deletion also requires confirmation, removes only transaction rows, and reports completion inline. Do not use SnackBar/toast/temporary bars.
- Operation skeletons share one counter and pulse controller, meet the configured minimum duration without delaying writes, preserve mounted form state, block input, and exclude underlying content from semantics. Boot readiness must never keep the app locked after a dependency error.
- Beranda has no toolbar, search, sort, filter, or grid/list toggle. Search is only available in Riwayat.
- Chart money axes use `formatRupiahCompact`, without `Rp`; keep 3-5 integral intervals and fit date labels inside the chart.
- Do not use the default Material look.
- Offline only: never add network calls, analytics, crash reporters or telemetry. The only allowed network access is `google_fonts` downloading fonts on first launch (this needs the INTERNET permission in the main Android manifest).

## 9. Working agreement

- Implement only the phase that was requested. Do not start the next phase and do not refactor unrelated files.
- If a requirement is ambiguous or conflicts with this file, ask one short question before coding.
- After changes run `dart format .`, `flutter analyze` and `flutter test`. Fix every failure before finishing.
- Every shell and screen widget test pumps at 360x800 and at 1280x800 (set `tester.view.physicalSize` and `devicePixelRatio = 1`, reset after) and must finish without layout overflow errors.
- Keep terminal output minimal. Do not paste logs; report only failures and the fix.
- When showing a changed file in chat, show the complete file, not a fragment.
- Finish each phase with a summary of at most 5 lines: files created or changed and how to verify.

### Efficiency rules

- Never run `flutter run`, open a browser, Playwright, Dart Tooling Daemon, or VM Service; the user runs and visually checks the app.
- Run `dart format .`, `flutter analyze --no-pub`, and `flutter test --no-pub` once each at the end of the phase, not after individual edits.
- Allow at most two fix rounds. If checks still fail afterward, stop and report the failing items in three lines.
- Read only files needed for the task; do not reread files already present in context, and do not create log or temporary files.
- Avoid `IntrinsicHeight` and `IntrinsicWidth`; leave flexible space to prevent 1px browser overflows.

## 10. Build phases

1. **Design system and responsive shell**: `Palette`, typography, `app_theme.dart`, `breakpoints.dart`, all widgets in 4.5, the phone, tablet and wide shells, and a temporary `ShellPreviewScreen` with realistic dummy data. Remove every old pixel, glow, glitch, scanline and oxygen widget and the `pixelarticons` dependency.
2. **Screens with dummy data**: all screens in section 5 and `go_router`, using realistic in-memory dummy data behind repository interfaces.
3. **Database**: drift tables, DAOs, repository implementations, providers; replace the dummy data. For the Chrome target, add the drift web files (`sqlite3.wasm`, `drift_worker.js`) to `web/` and configure `drift_flutter` for web.
4. **ML engine**: text normalizer, amount parser, category enum, Naive Bayes classifier, seed JSON, persistence, unit tests; wire into the Catat screen.
5. **Forecaster and insights**: balance forecaster with tests; wire into Beranda and Statistik.
6. **Receipt OCR (optional)**: receipt reader and camera/gallery flow in the Catat screen. Test on Android only.
