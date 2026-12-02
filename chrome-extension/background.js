// Forwards YouTube state to the local OBS server and mutes the Chrome tab.
const SERVER = 'http://localhost:8790';
const DEFAULTS = { enabled: true, muteChrome: true };

let activeTabId = null;     // the tab whose video OBS is following
const mutedByUs = new Set();

async function getSettings() {
  return Object.assign({}, DEFAULTS, await chrome.storage.local.get(DEFAULTS));
}

async function setMute(tabId, mute) {
  try {
    if (mute) { await chrome.tabs.update(tabId, { muted: true }); mutedByUs.add(tabId); }
    else if (mutedByUs.has(tabId)) { await chrome.tabs.update(tabId, { muted: false }); mutedByUs.delete(tabId); }
  } catch (e) { mutedByUs.delete(tabId); }
}

chrome.runtime.onMessage.addListener((msg, sender) => {
  if (!msg || msg.type !== 'yt-state' || !sender.tab) return;
  (async () => {
    const tabId = sender.tab.id;
    const s = await getSettings();
    if (!s.enabled) return;

    // A playing tab takes over; paused updates only count from the tab we follow.
    if (!msg.state.paused) activeTabId = tabId;
    if (activeTabId === null) activeTabId = tabId;
    if (tabId !== activeTabId) return;

    if (s.muteChrome) setMute(tabId, true);

    try {
      await fetch(SERVER + '/state', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(msg.state)
      });
      await chrome.storage.session.set({ lastOk: Date.now(), lastVideo: msg.state.videoId });
    } catch (e) {
      await chrome.storage.session.set({ lastErr: Date.now() });
    }
  })();
});

// When settings change: unmute tabs if the user turned muting / syncing off.
chrome.storage.onChanged.addListener(async (changes, area) => {
  if (area !== 'local') return;
  const s = await getSettings();
  if (!s.enabled || !s.muteChrome) for (const id of [...mutedByUs]) setMute(id, false);
});

chrome.tabs.onRemoved.addListener(id => { mutedByUs.delete(id); if (id === activeTabId) activeTabId = null; });
