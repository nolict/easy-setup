<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/nolict/easy-setup/main/docs/images/banner-dark.id.svg">
    <source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/nolict/easy-setup/main/docs/images/banner-light.id.svg">
    <img src="https://raw.githubusercontent.com/nolict/easy-setup/main/docs/images/banner-light.id.svg" alt="easy-setup" width="100%" />
  </picture>
</p>

<p align="center">
  <code>curl -fsSL https://raw.githubusercontent.com/nolict/easy-setup/main/install.sh | bash</code>
</p>

<p align="center">
  <a href="#instalasi">Instalasi</a> · <a href="#cli-yang-didukung">CLI yang didukung</a> · <a href="#benchmark">Benchmark</a> · <a href="#apa-yang-disertakan">Apa yang disertakan</a> · <a href="README.md">English</a>
</p>

---

**AI Agent Skill yang membangun atau memperbaiki fondasi project software, dengan docs dulu dan verifikasi yang benar-benar dijalankan.**

`easy-setup` bekerja untuk repositori baru maupun yang sudah ada. Saat dipanggil, agent memeriksa workspace, memahami kebutuhan dan batasan, memilih arsitektur yang tepat ukuran, menulis rencana fondasi dan dokumen kunci terlebih dahulu, lalu menyiapkan struktur, konfigurasi agent, development environment, dan menjalankan pemeriksaan nyata.

Bekerja dengan OMP, OpenCode, Claude Code, Codex CLI, Cursor, Gemini CLI, dan GitHub Copilot CLI.

## Kenapa easy-setup

- **Docs dulu.** Agent menyusun draft README, catatan arsitektur, ADR, serta rencana implementasi dan verifikasi sebelum scaffolding atau restrukturisasi. Kamu melihat rencananya sebelum kode ditulis.
- **Aman untuk project existing.** Konvensi yang sudah ada menang. Skill mengaudit dulu, memetakan celah, menunjukkan diff atau snippet, dan tidak menimpa file atau config tanpa persetujuan.
- **Jejak context kecil.** Progressive disclosure: hanya `SKILL.md` ringkas yang dimuat saat aktivasi, dan file referensi dimuat sesuai fase yang sedang berjalan.
- **Tepat ukuran, bukan template berat.** Tidak ada wiki wajib, tidak ada halaman placeholder, tidak ada abstraksi spekulatif. Dokumentasi mengikuti Diátaxis dan hanya dibuat yang dibutuhkan project.
- **Bukti di atas klaim.** Setiap hasil test, build, atau lint berasal dari perintah yang benar-benar dieksekusi. Item yang belum terverifikasi dilaporkan sebagai belum terverifikasi.
- **Panduan sesuai versi.** Versi stack dan dependency diambil dari manifest dan lockfile, lalu dokumentasi resmi untuk versi tersebut yang dipakai, bukan ingatan.
- **Bahasa adaptif.** Skill membalas dan menulis dokumen project dalam bahasa permintaan user, sambil membiarkan kode, path, dan identifier tetap apa adanya. README ini tersedia dalam [English](README.md) dan [Bahasa Indonesia](README.id.md).

## Cara kerja

![Alur tanpa dan dengan easy-setup](docs/images/workflow.id.svg)

1. **Deteksi kondisi project:** kosong, existing, config parsial, atau monorepo.
2. **Pahami kebutuhan:** tujuan, pengguna, fitur inti, non-goal, batasan, kriteria sukses.
3. **Analisis stack dan batasan:** versi dari manifest dan lockfile, dokumentasi resmi yang sesuai versi.
4. **Pilih arsitektur:** bentuk paling sederhana yang cocok, batas clean/modular, security by design.
5. **Rencana docs-first:** draft README, dokumen arsitektur, ADR, rencana implementasi dan verifikasi.
6. **Siapkan struktur:** scaffolder resmi framework untuk project baru; penambalan celah minimal untuk project existing.
7. **Config agent dan environment:** `AGENTS.md` ringkas, rules dan skills yang relevan, script, lockfile, `.env.example`.
8. **Test dan validasi:** jalankan lint, typecheck, test, build, dan smoke check nyata; laporkan hasil sebenarnya.

## Benchmark

![Benchmark jejak context](docs/images/benchmark.id.svg)

Pengukuran statis terhadap [RedLucky/agent-initiator](https://github.com/RedLucky/agent-initiator) (branch main, diukur 2026-12-22). Estimasi token memakai `byte / 4`; ini pengukuran file statis, bukan uji model A/B.

| Metrik | agent-initiator | easy-setup |
|--------|-----------------|------------|
| Dimuat sebelum tugas pertama | 25,6 KB, sekitar 6,4k token (`AGENTS.md` 12,1 KB + 7 always rule 13,5 KB) | 8,5 KB, sekitar 2,1k token (`SKILL.md`) |
| Metadata discovery | File per repo, tanpa metadata skill global | Deskripsi 465 karakter, sekitar 0,1k token |
| Referensi sesuai kebutuhan | Scoped rule (1,4 sampai 2,9 KB) dan 8 skill (11,6 KB) | 7 referensi dimuat per fase (misalnya 17 KB untuk fase docs, 21 KB untuk fase config agent) |
| File template tetap per repositori | 32 file base (14 rules, 8 skills, 8 mirror `.claude`, `AGENTS.md`, `CLAUDE.md`), sebelum preset framework dan wiki | 0 file template tetap; file docs-first mengikuti project, rules/skills ditambah hanya saat dibutuhkan |
| Dokumentasi | Wiki dwibahasa (16 halaman Inggris + 16 Indonesia, 185 KB di repo referensi) | Halaman Diátaxis sesuai kebutuhan; tanpa wiki wajib |

Yang ditunjukkan perbandingan ini:

- **Context:** easy-setup memuat sekitar sepertiga context selalu-aktif sebelum kerja dimulai. File referensi hanya dibaca untuk fase yang aktif.
- **Over-context:** easy-setup tidak menyalin file ke banyak direktori agent dan tidak memaksakan halaman dokumentasi yang tidak dibaca siapa pun.
- **Cakupan:** agent-initiator masih punya katalog preset lebih besar (23 preset stack) dan mirror skill untuk Claude Code. easy-setup mendeteksi dan mengonfigurasi CLI yang kamu pilih, serta beradaptasi dengan stack apa pun lewat scaffolder resmi dan docs sesuai versi.
- **Output natural:** easy-setup tidak memaksakan jargon tool, tidak mewajibkan wiki hasil generate, dan tidak membuat kerangka placeholder. Docs ditulis hanya di tempat yang berguna bagi pembaca.

## CLI yang didukung

Installer mendeteksi CLI yang terpasang secara otomatis (binary atau direktori config yang ada) lalu menyalin skill ke direktori skill user-level untuk setiap CLI yang dipilih.

| CLI | Dideteksi dari | Dipasang ke |
|-----|----------------|-------------|
| OMP | `omp` atau `~/.omp` | `~/.omp/agent/skills/easy-setup` |
| OpenCode | `opencode` atau `~/.config/opencode` | `~/.config/opencode/skills/easy-setup` |
| Claude Code | `claude` atau `~/.claude` | `~/.claude/skills/easy-setup` |
| Codex CLI | `codex`, `~/.codex`, atau `~/.agents` | `~/.agents/skills/easy-setup` |
| Cursor | `cursor`, `cursor-agent`, atau `~/.cursor` | `~/.cursor/skills/easy-setup` |
| Gemini CLI | `gemini` atau `~/.gemini` | `~/.gemini/skills/easy-setup` |
| GitHub Copilot CLI | `copilot` atau `~/.copilot` | `~/.copilot/skills/easy-setup` |

Catatan:

- OMP juga membaca project skill dari `.omp/skills`, `.agents/skills`, `.claude/skills`, dan `.opencode/skills`. Installer memasang skill user-level di `~/.omp/agent/skills`.
- Jika `~/.omp/agent/config.yml` milik OMP memiliki allowlist `skills.includeSkills` yang belum berisi `easy-setup`, installer menambahkan `- easy-setup` ke dalamnya. Key lain tidak diubah.
- Codex CLI membaca user skill dari `~/.agents/skills`. Cursor dan Gemini CLI membaca `.agents/skills` di project sebagai alias kompatibilitas; path user-level mereka dipasang seperti tabel di atas.
- Installer tidak pernah menimpa direktori `easy-setup` yang sudah ada kecuali `SKILL.md`-nya mendeklarasikan `name: easy-setup`.

## Instalasi

### Instal cepat (curl)

```bash
curl -fsSL https://raw.githubusercontent.com/nolict/easy-setup/main/install.sh | bash
```

Installer mendeteksi CLI yang didukung di mesinmu lalu membuka selektor interaktif:

```text
  Select target CLIs  space toggle · enter confirm · a all · q cancel

  > [ ] OMP                  installed · binary: omp, config: ~/.omp
    [ ] OpenCode             not installed · binary: opencode, config: ~/.config/opencode
    [ ] Claude Code          not installed · config: ~/.claude
    [ ] Codex CLI            not installed · not detected
    [ ] Cursor               not installed · not detected
    [ ] Gemini CLI           not installed · not detected
    [ ] GitHub Copilot CLI   not installed · not detected
```

Selektor menampilkan semua CLI yang didukung. Tiap baris menunjukkan apakah `easy-setup` sudah `installed` (hijau) atau `not installed`, diikuti info deteksi (`binary`, `config`, atau `not detected`). Gunakan `↑`/`↓` untuk berpindah, `Space` untuk memilih, `A` untuk memilih atau menghapus semua, dan `Enter` untuk memasang. Input seleksi dibaca dari `/dev/tty`, jadi tetap berfungsi saat script dialirkan melalui `bash`. Memilih CLI yang sudah terpasang akan memperbarui skill di tempat.

### Instal non-interaktif

```bash
# Semua CLI yang terdeteksi
curl -fsSL https://raw.githubusercontent.com/nolict/easy-setup/main/install.sh | bash -s -- --all

# CLI tertentu
curl -fsSL https://raw.githubusercontent.com/nolict/easy-setup/main/install.sh | bash -s -- --cli omp,opencode

# Pratinjau tanpa menulis file
curl -fsSL https://raw.githubusercontent.com/nolict/easy-setup/main/install.sh | bash -s -- --dry-run --all

# Tampilkan CLI yang didukung, status deteksi, dan tujuan
curl -fsSL https://raw.githubusercontent.com/nolict/easy-setup/main/install.sh | bash -s -- --list

# Uninstall dari CLI yang dipilih
curl -fsSL https://raw.githubusercontent.com/nolict/easy-setup/main/install.sh | bash -s -- --uninstall --cli omp
```

### Dari clone

```bash
git clone https://github.com/nolict/easy-setup.git
cd easy-setup
./install.sh
```

### Opsi installer

| Opsi | Deskripsi |
|------|-----------|
| `--all` | Pasang untuk semua CLI yang terdeteksi, non-interaktif |
| `--cli <ids>` | Daftar target dipisahkan koma: `omp`, `opencode`, `claude`, `codex`, `cursor`, `gemini`, `copilot` |
| `--dry-run`, `-n` | Tampilkan perubahan tanpa menulis file |
| `--uninstall` | Hapus skill dari CLI yang dipilih (hanya jika skill-nya `easy-setup`) |
| `--list` | Tampilkan semua CLI yang didukung dengan status deteksi, status install, dan tujuan |
| `--no-color` | Matikan output berwarna |
| `-v`, `--version` | Cetak versi installer |
| `-h`, `--help` | Tampilkan bantuan |

### Kenapa curl dan bukan npx

`easy-setup` memasang file skill markdown biasa. Installer shell tidak butuh Node.js atau package manager, jalan di mesin mana pun yang punya `bash`, `curl`, dan `tar`, dan bisa menargetkan tujuh CLI berbeda dalam satu kali jalan. Paket npm hanya akan menambah kebutuhan runtime dan jalur distribusi kedua tanpa nilai fungsi tambahan.

## Penggunaan

Mulai sesi baru di CLI setelah instalasi, lalu minta agent menyiapkan atau memperbaiki project. Skill ditemukan dari deskripsinya; di OMP kamu juga bisa memanggilnya secara eksplisit dengan `/skill:easy-setup`.

**Project baru**

```text
Pakai easy-setup untuk membuat project baru berupa API invoicing kecil.
Stack: TypeScript, Fastify, PostgreSQL. Sertakan docs dulu.
```

**Project existing**

```text
Pakai easy-setup di repositori ini. Audit struktur yang ada, temukan
fondasi yang kurang, dan usulkan perubahan tanpa merusak perilaku yang ada.
```

**Perbaikan terarah**

```text
Pakai easy-setup untuk memperbaiki konfigurasi agent dan dokumentasi di repo ini.
Jangan refactor kode aplikasi.
```

Perilaku yang diharapkan:

- Kerja baru atau perubahan struktur: agent menulis rencana docs-first, lalu menunggu konfirmasi kecuali kamu secara eksplisit mengizinkan eksekusi otonom.
- Project existing: audit read-only dulu, daftar celah, usulan diff, edit minimal, lalu verifikasi.
- Laporan akhir: apa yang berubah, perintah yang dijalankan dengan hasil nyata, apa yang belum terverifikasi dan alasannya, asumsi, dan tindak lanjut.

## Apa yang disertakan

```text
easy-setup/
├── SKILL.md                      # Titik masuk (progressive disclosure)
├── references/
│   ├── workflow.md               # Fase rinci, format pertanyaan dan laporan
│   ├── stack-analysis.md         # Versi, docs resmi sesuai versi, kebijakan dependency
│   ├── architecture.md           # Arsitektur tepat ukuran, SOLID/DRY/KISS/YAGNI, skalabilitas
│   ├── documentation.md          # Gerbang docs-first, Diátaxis, README, ADR, gaya tulisan
│   ├── agent-config.md           # AGENTS.md, rules, skills, progressive disclosure, OMP
│   ├── quality-security.md       # Security by design, testing, QA, bukti
│   └── existing-projects.md      # Audit read-only, adopsi aman, penanganan celah, monorepo
└── assets/
    ├── AGENTS.md.template
    ├── ADR.template.md
    ├── README.template.md
    └── SKILL.template.md
```

`SKILL.md` tetap ringkas (sekitar 100 baris, 8,5 KB). Materi rinci ada di referensi yang dimuat hanya saat fase aktif membutuhkannya.

## Desain skill

- **Format Agent Skills:** frontmatter `name` dan `description` valid, nama cocok dengan direktori, referensi satu level.
- **Gerbang docs-first:** Fase 4 menghasilkan README, arsitektur/desain, ADR, dan rencana verifikasi sebelum perubahan struktur.
- **Aturan keselamatan:** konvensi project existing menang; periksa sebelum menulis; tidak menimpa diam-diam; berhenti untuk aksi destruktif.
- **Aturan verifikasi:** tidak ada hasil test karangan; kegagalan akibat perubahan diperbaiki; kegagalan pre-existing dilaporkan.
- **Kondisi berhenti:** kebutuhan ambigu, menimpa config existing, operasi destruktif atau ireversibel, dan tradeoff arsitektur besar.
- **Definition of Done:** kebutuhan, stack terverifikasi, rencana docs-first, struktur tepat ukuran, config agent tanpa menimpa, docs Diátaxis, environment reproducible, dan bukti verifikasi nyata.

## Pemeriksaan repositori

Untuk perubahan pada skill atau installer:

```bash
# Cek sintaks installer, frontmatter, dan file referensi
./scripts/validate.sh

# Pratinjau perilaku installer terhadap checkout lokal
./install.sh --list
./install.sh --dry-run --all
```

## Kontribusi

Issue dan pull request dipersilakan. Jaga skill tetap ringkas: tambahkan detail ke file referensi, bukan ke `SKILL.md`, dan pertahankan instruksi serta dokumentasi skill dalam bahasa Inggris agar portabel, sementara output runtime mengikuti bahasa permintaan tiap user. Gunakan pesan commit konvensional.

## Kredit

Terinspirasi oleh [RedLucky/agent-initiator](https://github.com/RedLucky/agent-initiator). Format Agent Skills adalah standar terbuka dari [agentskills.io](https://agentskills.io).
