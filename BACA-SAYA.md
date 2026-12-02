# YouTube → OBS Sync

Play video kat YouTube dalam Chrome → video tu keluar **full screen dalam OBS** (tanpa UI Chrome/YouTube).
Awak boleh search, scroll, buka tab lain — OBS tetap tunjuk video sahaja. Play / pause / skip / tukar video semua ikut sendiri. Iklan dalam Chrome tak dihantar ke OBS.

## Pasang (sekali je)

### 1. OBS
1. Buka OBS → **Tools → Scripts**.
2. Tekan **+** → pilih `obs\youtube-obs-sync.lua`.
3. Tekan butang **Tambah YouTube Player ke scene**. Source "YouTube Player" (1920×1080) akan masuk ke scene semasa.

Server kecil akan start sendiri setiap kali OBS dibuka (guna PowerShell yang dah ada dalam Windows, tak perlu install apa-apa).

### 2. Chrome
1. Buka `chrome://extensions`.
2. Hidupkan **Developer mode** (kanan atas).
3. Tekan **Load unpacked** → pilih folder `chrome-extension`.
4. Pin extension tu. Klik ikon dia — kalau tulis **✓ Bersambung dengan OBS**, dah siap.

## Guna
Buka YouTube → play video. Siap. 

- Dalam popup extension:
  - **Hantar video ke OBS** — matikan kalau tak nak sync.
  - **Mute Chrome** — bunyi keluar dari OBS je (default: hidup).
- Bunyi dalam OBS keluar melalui source "YouTube Player" dalam Audio Mixer.

## Kalau ada masalah
| Masalah | Penyelesaian |
|---|---|
| Popup tulis "Server OBS tak jalan" | Buka OBS, atau dalam Tools → Scripts tekan **Start server semula**, atau double-click `obs\start-server.bat`. |
| OBS tunjuk "Video ni tak benarkan main di luar YouTube" | Pemilik video tu matikan embed (selalu video muzik label besar). Video tu memang tak boleh main dalam OBS cara ni. |
| Video dalam OBS tak gerak | Klik kanan source "YouTube Player" → **Refresh**. |

## Nota
- Port yang digunakan: `8790` (port 8765 dah dipakai app slideshow awak).
- Jangan pindah fail dalam folder `obs` secara berasingan — script Lua cari `server.ps1` dan `player.html` dalam folder yang sama.
