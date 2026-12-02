// Reads the YouTube player state in this tab and reports it to the background worker.
(function () {
  let lastVideoId = null;
  let lastSentKey = '';
  let lastSentAt = 0;

  function idFromUrl() {
    const u = new URL(location.href);
    if (u.pathname === '/watch') return u.searchParams.get('v');
    const m = u.pathname.match(/^\/(shorts|live|embed)\/([\w-]{11})/);
    return m ? m[2] : null;
  }

  function findVideo() {
    const vids = Array.from(document.querySelectorAll('video'))
      .filter(v => v.src || v.currentSrc);
    return vids.find(v => !v.paused) || vids.find(v => v.closest('#movie_player')) || vids[0] || null;
  }

  function isAd(video) {
    const p = video.closest('.html5-video-player');
    return !!(p && (p.classList.contains('ad-showing') || p.classList.contains('ad-interrupting')));
  }

  function report(force) {
    const video = findVideo();
    if (!video) return;
    if (isAd(video)) return; // never send ads to OBS

    const id = idFromUrl() || lastVideoId; // miniplayer: URL changes but video keeps playing
    if (!id) return;
    lastVideoId = id;

    const state = {
      videoId: id,
      time: video.currentTime,
      paused: video.paused || video.ended,
      rate: video.playbackRate || 1,
      ts: Date.now()
    };
    const key = id + '|' + state.paused + '|' + state.rate;
    const now = Date.now();
    if (!force && key === lastSentKey && now - lastSentAt < 1000) return;
    lastSentKey = key;
    lastSentAt = now;
    try { chrome.runtime.sendMessage({ type: 'yt-state', state }); } catch (e) { /* extension reloaded */ }
  }

  ['play', 'playing', 'pause', 'seeked', 'ratechange', 'loadeddata', 'ended'].forEach(ev =>
    document.addEventListener(ev, e => { if (e.target && e.target.tagName === 'VIDEO') report(true); }, true)
  );
  document.addEventListener('yt-navigate-finish', () => setTimeout(() => report(true), 500));
  setInterval(() => report(false), 1000);
})();
