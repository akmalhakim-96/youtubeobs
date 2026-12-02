const DEFAULTS = { enabled: true, muteChrome: true };

chrome.storage.local.get(DEFAULTS).then(s => {
  for (const k of Object.keys(DEFAULTS)) {
    const el = document.getElementById(k);
    el.checked = s[k];
    el.addEventListener('change', () => chrome.storage.local.set({ [k]: el.checked }));
  }
});

const status = document.getElementById('status');
fetch('http://localhost:8790/ping', { cache: 'no-store' })
  .then(r => r.json())
  .then(() => { status.innerHTML = '<span class="ok">&#10003; Bersambung dengan OBS</span>'; })
  .catch(() => {
    status.innerHTML = '<span class="bad">&#10007; Server OBS tak jalan.</span><br>Buka OBS (dengan script youtube-obs-sync.lua), atau jalankan start-server.bat.';
  });
