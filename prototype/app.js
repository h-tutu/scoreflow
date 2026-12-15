(() => {
  'use strict';

  const $ = (id) => document.getElementById(id);
  const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
  const uid = () => Math.random().toString(36).slice(2, 9);
  const FONT = '"PingFang SC","Microsoft YaHei",system-ui,sans-serif';

  /* ---------------- refs ---------------- */
  const scoreTitle = $('scoreTitle');
  const pageCount = $('pageCount');
  const drop = $('drop');
  const pageList = $('pageList');
  const gapRange = $('gapRange');
  const gapVal = $('gapVal');
  const gapRange2 = $('gapRange2');
  const gapVal2 = $('gapVal2');
  const cropBox = $('cropBox');
  const cropPageNo = $('cropPageNo');
  const trimTop = $('trimTop');
  const trimTopVal = $('trimTopVal');
  const trimBottom = $('trimBottom');
  const trimBottomVal = $('trimBottomVal');
  const btnApplyAllCrop = $('btnApplyAllCrop');
  const btnAutoStitch = $('btnAutoStitch');
  const btnImport = $('btnImport');
  const btnImport2 = $('btnImport2');
  const btnDemo = $('btnDemo');
  const btnPanel = $('btnPanel');
  const panel = $('panel');
  const stage = $('stage');
  const viewport = $('viewport');
  const strip = $('strip');
  const empty = $('empty');
  const btnEmptyImport = $('btnEmptyImport');
  const btnEmptyDemo = $('btnEmptyDemo');
  const countRing = $('countRing');
  const countText = $('countText');
  const countIn = $('countIn');
  const countInText = $('countInText');
  const lockBadge = $('lockBadge');
  const toastEl = $('toast');
  const controls = $('controls');
  const btnPlay = $('btnPlay');
  const modeSeg = $('modeSeg');
  const speedRange = $('speedRange');
  const speedVal = $('speedVal');
  const paceHint = $('paceHint');
  const progressTrack = $('progressTrack');
  const progressFill = $('progressFill');
  const pageIndicator = $('pageIndicator');
  const progressText = $('progressText');
  const btnLock = $('btnLock');
  const btnNight = $('btnNight');
  const btnFull = $('btnFull');
  const btnSettings = $('btnSettings');
  const scrim = $('scrim');
  const settingsSheet = $('settingsSheet');
  const btnCloseSettings = $('btnCloseSettings');
  const readRange = $('readRange');
  const readVal = $('readVal');
  const countInChk = $('countInChk');
  const metroChk = $('metroChk');
  const bpmRange = $('bpmRange');
  const bpmVal = $('bpmVal');
  const durationInput = $('durationInput');
  const btnApplyDuration = $('btnApplyDuration');
  const btnReset = $('btnReset');
  const fileInput = $('fileInput');

  /* ---------------- state ---------------- */
  const SETTINGS_KEY = 'scoreflow.settings.v1';
  const state = {
    pages: [],
    selectedId: null,
    y: 0,
    mode: 'page',
    speed: 1.5,
    readingLine: 0.35,
    gap: 24,
    totalH: 0,
    contentW: 0,
    viewH: 800,
    playing: false,
    counting: false,
    countIn: false,
    metro: false,
    bpm: 80,
    night: false,
    locked: false,
    stops: [],
    stopIndex: 0,
    nextTurnAt: 0,
    turning: false,
    anim: null,
    raf: null,
    lastTs: 0,
    hideTimer: null,
    toastTimer: null,
    countInToken: 0,
    wakeLock: null,
    metroTimer: null,
    dragId: null,
    unlockTimer: null,
    suppressTapUntil: 0,
    finished: false
  };
  const pages = state.pages;

  /* ---------------- settings persistence ---------------- */
  function loadSettings() {
    try {
      const s = JSON.parse(localStorage.getItem(SETTINGS_KEY) || '{}');
      if (typeof s.speed === 'number') state.speed = clamp(s.speed, 0.2, 6);
      if (s.mode === 'page' || s.mode === 'scroll' || s.mode === 'manual') state.mode = s.mode;
      if (typeof s.readingLine === 'number') state.readingLine = clamp(s.readingLine, 0.2, 0.55);
      if (typeof s.gap === 'number') state.gap = clamp(s.gap, 0, 120);
      if (typeof s.countIn === 'boolean') state.countIn = s.countIn;
      if (typeof s.metro === 'boolean') state.metro = s.metro;
      if (typeof s.bpm === 'number') state.bpm = clamp(s.bpm, 40, 200);
      if (typeof s.night === 'boolean') state.night = s.night;
    } catch (_) {}
  }

  function saveSettings() {
    try {
      localStorage.setItem(SETTINGS_KEY, JSON.stringify({
        speed: state.speed,
        mode: state.mode,
        readingLine: state.readingLine,
        gap: state.gap,
        countIn: state.countIn,
        metro: state.metro,
        bpm: state.bpm,
        night: state.night
      }));
    } catch (_) {}
  }

  function applySettingsToUI() {
    speedRange.value = String(state.speed);
    speedVal.textContent = state.speed.toFixed(1) + ' 屏/分';
    readRange.value = String(Math.round(state.readingLine * 100));
    readVal.textContent = Math.round(state.readingLine * 100) + '%';
    gapRange.value = String(state.gap);
    gapVal.textContent = String(state.gap);
    gapRange2.value = String(state.gap);
    gapVal2.textContent = String(state.gap);
    countInChk.checked = state.countIn;
    metroChk.checked = state.metro;
    bpmRange.value = String(state.bpm);
    bpmVal.textContent = String(state.bpm);
    updateReadCSS();
    document.body.classList.toggle('night', state.night);
    btnNight.classList.toggle('on', state.night);
    document.body.dataset.mode = state.mode;
    modeSeg.querySelectorAll('button').forEach(b => b.classList.toggle('on', b.dataset.mode === state.mode));
  }

  function updateReadCSS() {
    document.documentElement.style.setProperty('--read', String(state.readingLine));
  }

  /* ---------------- geometry ---------------- */
  function computeLayout() {
    const vw = viewport.clientWidth || 800;
    const vh = viewport.clientHeight || 800;
    state.viewH = vh;
    const W = Math.min(vw, 900);
    state.contentW = W;
    let cursor = 0;

    pages.forEach((p, i) => {
      const tr = p.trim;
      const usableW = Math.max(0.2, 1 - tr.left - tr.right);
      const usableH = Math.max(0.05, 1 - tr.top - tr.bottom);
      const scale = W / (p.width * usableW);
      const dispH = Math.max(2, p.height * usableH * scale);
      const top = i === 0 ? 0 : cursor + state.gap;
      p._scale = scale;
      p._dispH = dispH;
      p._top = top;
      cursor = top + dispH;

      if (p._el) {
        p._el.style.top = top + 'px';
        p._el.style.width = W + 'px';
        p._el.style.height = dispH + 'px';
        const img = p._img;
        if (img) {
          const w = p.width * scale;
          const h = p.height * scale;
          img.style.width = w + 'px';
          img.style.height = h + 'px';
          img.style.left = (-tr.left * p.width * scale) + 'px';
          img.style.top = (-tr.top * p.height * scale) + 'px';
        }
      }
    });

    state.totalH = cursor;
    strip.style.width = W + 'px';
    strip.style.height = state.totalH + 'px';
    strip.style.left = ((vw - W) / 2) + 'px';
    updateReadCSS();
    setY(state.y, false);
  }

  function minY() {
    return 0;
  }

  function maxY() {
    return Math.max(0, state.totalH - state.readingLine * state.viewH);
  }

  function setY(v, update = true) {
    state.y = clamp(v, minY(), maxY());
    strip.style.transform = 'translate3d(0,' + (-state.y) + 'px,0)';
    if (update) updateHud();
  }

  function pxPerSec() {
    return state.speed * state.viewH / 60;
  }

  function pageAt(c) {
    for (let i = pages.length - 1; i >= 0; i--) {
      if (c >= pages[i]._top) return i;
    }
    return 0;
  }

  function buildStops() {
    const yM = maxY();
    const out = [];
    const add = (v) => {
      v = clamp(v, 0, yM);
      if (!out.length || v > out[out.length - 1] + 16) out.push(v);
    };
    const ctrlH = controls.offsetHeight > 0
      ? controls.offsetHeight
      : (window.matchMedia('(max-width: 860px)').matches ? 150 : 66);
    const bottomSafe = clamp(state.viewH - ctrlH - 18, state.viewH * 0.6, state.viewH * 0.94);
    add(0);
    pages.forEach(p => {
      const s1 = p._top;
      if (s1 > 16) add(s1);
      if (p._dispH > 0.72 * state.viewH) {
        const s2 = p._top + p._dispH - bottomSafe;
        if (s2 > s1 + 0.25 * state.viewH) add(s2);
      }
    });
    state.stops = out;
  }

  function nearestStop(y) {
    let best = 0;
    for (let i = 0; i < state.stops.length; i++) {
      if (state.stops[i] <= y + 8) best = i;
      else break;
    }
    return best;
  }

  /* ---------------- rendering ---------------- */
  function renderStrip() {
    strip.innerHTML = '';
    pages.forEach((p, i) => {
      const el = document.createElement('div');
      el.className = 'page';
      const img = document.createElement('img');
      img.src = p.src;
      img.alt = '第 ' + (i + 1) + ' 页';
      img.draggable = false;
      el.appendChild(img);
      p._el = el;
      p._img = img;
      strip.appendChild(el);
    });
    computeLayout();
    setY(state.y);
    buildStops();
    state.stopIndex = nearestStop(state.y);
    updateHud();
  }

  function renderPageList() {
    pageList.innerHTML = '';
    pages.forEach((p, i) => {
      const item = document.createElement('div');
      item.className = 'page-item' + (p.id === state.selectedId ? ' selected' : '');
      item.draggable = true;
      item.dataset.id = p.id;
      item.innerHTML =
        '<div class="thumb"><img src="' + p.src + '" alt=""><span class="idx">' + (i + 1) + '</span></div>' +
        '<div class="item-meta"><b>第 ' + (i + 1) + ' 页</b><small>' + p.width + '×' + p.height + '</small></div>' +
        '<div class="item-actions">' +
        '<button data-act="up" title="上移">↑</button>' +
        '<button data-act="down" title="下移">↓</button>' +
        '<button data-act="delete" title="删除">✕</button>' +
        '</div>';
      pageList.appendChild(item);
    });
  }

  function updateHud() {
    if (!pages.length) {
      pageIndicator.textContent = '— / —';
      progressText.textContent = '0%';
      progressFill.style.width = '0%';
      paceHint.textContent = '';
      return;
    }
    const c = state.y + state.readingLine * state.viewH;
    const idx = pageAt(c);
    pageIndicator.textContent = (idx + 1) + ' / ' + pages.length;
    let pr;
    if (state.mode === 'page' && state.stops.length > 1) {
      pr = clamp(state.stopIndex / (state.stops.length - 1), 0, 1);
    } else {
      pr = maxY() > 0 ? clamp(state.y / maxY(), 0, 1) : 0;
    }
    if (state.finished) pr = 1;
    progressFill.style.width = (pr * 100).toFixed(2) + '%';
    progressText.textContent = Math.round(pr * 100) + '%';

    const p = pages[idx];
    if (state.mode === 'page' && p) {
      const sec = (p._dispH + state.gap) / Math.max(1, pxPerSec());
      paceHint.textContent = '≈ ' + Math.round(sec) + ' 秒/页';
    } else if (state.mode === 'scroll') {
      paceHint.textContent = '全曲 ≈ ' + Math.round(state.totalH / Math.max(1, pxPerSec())) + ' 秒';
    } else {
      paceHint.textContent = '';
    }
  }

  function updatePlayButton() {
    btnPlay.textContent = state.playing ? '❚❚' : '▶';
    btnPlay.classList.toggle('playing', state.playing);
  }

  /* ---------------- toast ---------------- */
  function toast(msg, ms = 2400) {
    toastEl.textContent = msg;
    toastEl.classList.add('show');
    clearTimeout(state.toastTimer);
    state.toastTimer = setTimeout(() => toastEl.classList.remove('show'), ms);
  }

  /* ---------------- count-in / audio ---------------- */
  let actx = null;
  function audioCtx() {
    if (!actx) {
      const C = window.AudioContext || window.webkitAudioContext;
      if (!C) return null;
      actx = new C();
    }
    if (actx.state === 'suspended') actx.resume().catch(() => {});
    return actx;
  }

  function click(freq = 900, dur = 0.04, vol = 0.18) {
    const ctx = audioCtx();
    if (!ctx) return;
    try {
      const o = ctx.createOscillator();
      const g = ctx.createGain();
      o.type = 'sine';
      o.frequency.value = freq;
      g.gain.setValueAtTime(vol, ctx.currentTime);
      g.gain.exponentialRampToValueAtTime(0.0001, ctx.currentTime + dur);
      o.connect(g).connect(ctx.destination);
      o.start();
      o.stop(ctx.currentTime + dur);
    } catch (_) {}
  }

  function runCountIn() {
    return new Promise(resolve => {
      const token = ++state.countInToken;
      const beats = 4;
      const interval = Math.max(180, 60000 / state.bpm);
      let n = 0;
      countIn.classList.remove('hidden');
      const step = () => {
        if (token !== state.countInToken) {
          countIn.classList.add('hidden');
          resolve(false);
          return;
        }
        n++;
        if (n > beats) {
          countIn.classList.add('hidden');
          resolve(true);
          return;
        }
        countInText.textContent = String(beats - n + 1);
        click(n === 1 ? 1280 : 880, 0.05, 0.22);
        setTimeout(step, interval);
      };
      step();
    });
  }

  function cancelCountIn() {
    state.countInToken++;
    state.counting = false;
    countIn.classList.add('hidden');
  }

  function startMetronome() {
    stopMetronome();
    if (!state.metro || !state.playing) return;
    let beat = 0;
    const interval = 60000 / state.bpm;
    state.metroTimer = setInterval(() => {
      click(beat % 4 === 0 ? 1300 : 860, 0.03, 0.1);
      beat++;
    }, interval);
  }

  function stopMetronome() {
    if (state.metroTimer) {
      clearInterval(state.metroTimer);
      state.metroTimer = null;
    }
  }

  /* ---------------- wake lock / fullscreen ---------------- */
  async function requestWakeLock() {
    if (!('wakeLock' in navigator)) return;
    try {
      state.wakeLock = await navigator.wakeLock.request('screen');
    } catch (_) {}
  }

  function releaseWakeLock() {
    try {
      if (state.wakeLock) state.wakeLock.release();
    } catch (_) {}
    state.wakeLock = null;
  }

  async function toggleFullscreen() {
    try {
      if (!document.fullscreenElement) {
        await document.documentElement.requestFullscreen();
      } else {
        await document.exitFullscreen();
      }
    } catch (_) {
      toast('当前设备不支持网页全屏，可用“添加到主屏幕”');
    }
  }

  /* ---------------- engine ---------------- */
  function ensureLoop() {
    if (state.raf) return;
    state.lastTs = 0;
    state.raf = requestAnimationFrame(tick);
  }

  function tick(ts) {
    if (!state.lastTs) state.lastTs = ts;
    const dt = Math.min(0.05, Math.max(0, (ts - state.lastTs) / 1000));
    state.lastTs = ts;

    if (state.anim) {
      updateAnim(ts);
    } else if (state.playing) {
      updateEngine(dt);
    }

    setY(state.y, false);
    updateHud();
    updateCountRing();

    if (state.playing || state.anim) {
      state.raf = requestAnimationFrame(tick);
    } else {
      state.raf = null;
    }
  }

  function updateEngine(dt) {
    if (state.mode === 'scroll') {
      state.y += pxPerSec() * dt;
      if (state.y >= maxY()) {
        state.y = maxY();
        finish();
      }
      return;
    }
    if (state.mode === 'page') {
      if (state.turning) return;
      if (!state.nextTurnAt) scheduleNextTurn();
      if (state.nextTurnAt && performance.now() >= state.nextTurnAt) {
        if (state.stopIndex >= state.stops.length - 1) {
          finish();
          return;
        }
        const next = state.stopIndex + 1;
        state.turning = true;
        state.nextTurnAt = 0;
        animateTo(state.stops[next], 560, () => {
          state.stopIndex = next;
          state.turning = false;
          if (state.playing) scheduleNextTurn();
        });
      }
    }
  }

  function scheduleNextTurn() {
    if (!state.playing || state.mode !== 'page') {
      state.nextTurnAt = 0;
      return;
    }
    const i = state.stopIndex;
    if (i >= state.stops.length - 1) {
      state.nextTurnAt = performance.now() + 1500;
      return;
    }
    const dist = state.stops[i + 1] - state.stops[i];
    const dwellMs = clamp((dist / Math.max(1, pxPerSec())) * 1000, 1500, 180000);
    state.nextTurnAt = performance.now() + dwellMs;
  }

  function animateTo(target, duration = 320, done) {
    target = clamp(target, 0, maxY());
    state.anim = { from: state.y, to: target, start: performance.now(), duration, done };
    ensureLoop();
  }

  function updateAnim(ts) {
    const a = state.anim;
    const t = clamp((ts - a.start) / a.duration, 0, 1);
    const e = t < 0.5 ? 2 * t * t : 1 - Math.pow(-2 * t + 2, 2) / 2;
    setY(a.from + (a.to - a.from) * e, false);
    if (t >= 1) {
      state.anim = null;
      setY(a.to, false);
      if (a.done) a.done();
    }
  }

  function updateCountRing() {
    if (state.mode !== 'page' || !state.playing || state.turning || !state.nextTurnAt) {
      countRing.classList.add('hidden');
      return;
    }
    if (state.stopIndex >= state.stops.length - 1) {
      countRing.classList.add('hidden');
      return;
    }
    const remain = (state.nextTurnAt - performance.now()) / 1000;
    if (remain <= 0 || remain > 5.2) {
      countRing.classList.add('hidden');
      return;
    }
    countRing.classList.remove('hidden');
    countText.textContent = String(Math.ceil(remain));
    countRing.style.setProperty('--p', String(clamp(remain / 5.2, 0, 1)));
  }

  /* ---------------- transport ---------------- */
  function startPlay() {
    state.playing = true;
    state.finished = false;
    updatePlayButton();
    if (state.mode === 'page') {
      buildStops();
      state.stopIndex = nearestStop(state.y);
      state.turning = false;
      scheduleNextTurn();
    }
    ensureLoop();
    requestWakeLock();
    startMetronome();
    showControls();
  }

  function togglePlay() {
    if (!pages.length) {
      toast('先导入曲谱图片');
      return;
    }
    if (state.counting) {
      cancelCountIn();
      updatePlayButton();
      return;
    }
    if (state.playing) {
      pause();
      return;
    }
    if (state.mode === 'manual') {
      toast('手动模式不自动走谱，可直接拖动谱面');
      return;
    }
    if (state.finished || state.y >= maxY() - 1) {
      state.finished = false;
      setY(0);
    }
    if (state.countIn) {
      state.counting = true;
      updatePlayButton();
      runCountIn().then(ok => {
        state.counting = false;
        if (!ok) {
          updatePlayButton();
          return;
        }
        startPlay();
      });
    } else {
      startPlay();
    }
  }

  function pause() {
    state.playing = false;
    state.counting = false;
    state.countInToken++;
    state.nextTurnAt = 0;
    state.turning = false;
    state.anim = null;
    if (state.raf) cancelAnimationFrame(state.raf);
    state.raf = null;
    countIn.classList.add('hidden');
    builtIndexReset();
    updatePlayButton();
    stopMetronome();
    releaseWakeLock();
    showControls(true);
    updateHud();
  }

  function builtIndexReset() {
    if (state.stops.length) state.stopIndex = nearestStop(state.y);
  }

  function finish() {
    state.playing = false;
    state.finished = true;
    state.anim = null;
    state.nextTurnAt = 0;
    state.turning = false;
    state.stopIndex = Math.max(0, state.stops.length - 1);
    if (state.mode === 'page' && state.stops.length) {
      state.y = state.stops[state.stops.length - 1];
    } else {
      state.y = maxY();
    }
    updatePlayButton();
    stopMetronome();
    releaseWakeLock();
    countRing.classList.add('hidden');
    showControls(true);
    toast('已到末尾 · 点 ▶ 可从头再来', 3200);
    setY(state.y);
  }

  function advance() {
    if (!pages.length) return;
    state.finished = false;
    if (state.mode === 'page') {
      if (state.turning) return;
      if (state.stopIndex >= state.stops.length - 1) {
        toast('已经是最后一页');
        return;
      }
      const next = state.stopIndex + 1;
      state.turning = true;
      state.nextTurnAt = 0;
      animateTo(state.stops[next], 480, () => {
        state.stopIndex = next;
        state.turning = false;
        if (state.playing) scheduleNextTurn();
      });
    } else {
      animateTo(state.y + state.viewH * 0.9, 280);
    }
  }

  function back() {
    if (!pages.length) return;
    state.finished = false;
    if (state.mode === 'page') {
      if (state.turning) return;
      if (state.stopIndex <= 0) {
        toast('已经是第一页');
        return;
      }
      const prev = state.stopIndex - 1;
      state.turning = true;
      state.nextTurnAt = 0;
      animateTo(state.stops[prev], 480, () => {
        state.stopIndex = prev;
        state.turning = false;
        if (state.playing) scheduleNextTurn();
      });
    } else {
      animateTo(state.y - state.viewH * 0.9, 280);
    }
  }

  function setSpeed(v) {
    state.speed = clamp(Math.round(v * 10) / 10, 0.2, 6);
    speedRange.value = String(state.speed);
    speedVal.textContent = state.speed.toFixed(1) + ' 屏/分';
    if (state.mode === 'page' && state.playing && !state.turning) scheduleNextTurn();
    updateHud();
    saveSettings();
  }

  function setMode(mode) {
    if (mode === state.mode) return;
    if (state.playing) pause();
    state.anim = null;
    if (state.raf) {
      cancelAnimationFrame(state.raf);
      state.raf = null;
    }
    state.mode = mode;
    state.finished = false;
    document.body.dataset.mode = mode;
    modeSeg.querySelectorAll('button').forEach(b => b.classList.toggle('on', b.dataset.mode === mode));
    buildStops();
    state.stopIndex = nearestStop(state.y);
    updateHud();
    saveSettings();
  }

  function setReadingLine(v, save = true) {
    const oldL = state.readingLine * state.viewH;
    state.readingLine = clamp(v, 0.2, 0.55);
    const newL = state.readingLine * state.viewH;
    if (state.mode === 'scroll') setY(state.y + (newL - oldL));
    updateReadCSS();
    readRange.value = String(Math.round(state.readingLine * 100));
    readVal.textContent = Math.round(state.readingLine * 100) + '%';
    buildStops();
    state.stopIndex = nearestStop(state.y);
    if (state.playing && state.mode === 'page' && !state.turning) scheduleNextTurn();
    updateHud();
    if (save) saveSettings();
  }

  function setGap(v) {
    state.gap = clamp(Math.round(v), 0, 120);
    gapRange.value = String(state.gap);
    gapVal.textContent = String(state.gap);
    gapRange2.value = String(state.gap);
    gapVal2.textContent = String(state.gap);
    relayoutPreserve();
    saveSettings();
  }

  function setNight(v) {
    state.night = !!v;
    document.body.classList.toggle('night', state.night);
    btnNight.classList.toggle('on', state.night);
    saveSettings();
  }

  function setLocked(v) {
    state.locked = !!v;
    document.body.classList.toggle('locked', state.locked);
    btnLock.textContent = '锁';
    btnLock.classList.toggle('on', state.locked);
    lockBadge.classList.toggle('hidden', !state.locked);
    if (state.locked) {
      controls.classList.add('auto-hidden');
      if (panel.classList.contains('open')) {
        panel.classList.remove('open');
        syncScrim();
      }
      closeSettings();
      toast('已锁定 · 双指长按 1.2 秒解锁', 3000);
    } else {
      controls.classList.remove('auto-hidden');
      controls.classList.toggle('hidden', !pages.length);
      toast('已解锁，可以编辑了');
    }
  }

  function showControls(force = false) {
    if (!pages.length || state.locked) return;
    controls.classList.remove('hidden');
    controls.classList.remove('auto-hidden');
    clearTimeout(state.hideTimer);
    if (state.playing) {
      state.hideTimer = setTimeout(() => {
        if (state.playing && !state.locked) controls.classList.add('auto-hidden');
      }, 3500);
    }
  }

  /* ---------------- layout helpers ---------------- */
  function relayoutPreserve() {
    if (!pages.length) {
      computeLayout();
      updateHud();
      return;
    }
    state.anim = null;
    const oldT = state.totalH || 1;
    const prev = clamp((state.y + state.readingLine * state.viewH) / oldT, 0, 1);
    computeLayout();
    setY(prev * state.totalH - state.readingLine * state.viewH);
    buildStops();
    state.stopIndex = nearestStop(state.y);
    if (state.playing && state.mode === 'page' && !state.turning) scheduleNextTurn();
    updateHud();
  }

  function updateCropBox() {
    const p = pages.find(x => x.id === state.selectedId);
    if (!p) {
      cropBox.classList.add('hidden');
      return;
    }
    cropBox.classList.remove('hidden');
    cropPageNo.textContent = String(pages.indexOf(p) + 1);
    trimTop.value = String(Math.round(p.trim.top * 100));
    trimTopVal.textContent = Math.round(p.trim.top * 100) + '%';
    trimBottom.value = String(Math.round(p.trim.bottom * 100));
    trimBottomVal.textContent = Math.round(p.trim.bottom * 100) + '%';
  }

  function selectPage(id) {
    state.finished = false;
    state.selectedId = id;
    renderPageList();
    updateCropBox();
    const i = pages.findIndex(p => p.id === id);
    if (i >= 0 && pages[i]._top !== undefined) {
      if (state.playing) pause();
      const target = clamp(pages[i]._top - state.readingLine * state.viewH + 8, 0, maxY());
      animateTo(target, 320);
    }
  }

  function setTrim(key, pct) {
    const p = pages.find(x => x.id === state.selectedId);
    if (!p) return;
    p.trim[key] = clamp(pct / 100, 0, 0.3);
    if (key === 'top') trimTopVal.textContent = Math.round(p.trim.top * 100) + '%';
    if (key === 'bottom') trimBottomVal.textContent = Math.round(p.trim.bottom * 100) + '%';
    relayoutPreserve();
  }

  /* ---------------- pages: import / demo / actions ---------------- */
  function afterPagesChanged(reset) {
    if (reset) state.y = 0;
    renderPageList();
    renderStrip();
    empty.classList.toggle('hidden', pages.length > 0);
    controls.classList.toggle('hidden', pages.length === 0);
    pageCount.textContent = pages.length + ' 页';
    if (!pages.length) {
      state.selectedId = null;
      updateCropBox();
      updateHud();
      return;
    }
    if (!state.selectedId || !pages.some(p => p.id === state.selectedId)) {
      state.selectedId = pages[0].id;
    }
    updateCropBox();
    updateHud();
    showControls(true);
    scoreTitle.textContent = scoreTitle.dataset.demo === '1' ? '小宇（示例）' : '我的曲谱';
    if (window.matchMedia('(max-width: 860px)').matches) {
      panel.classList.remove('open');
      syncScrim();
    }
  }

  function addFiles(fileList) {
    const files = Array.from(fileList || []).filter(f => f.type && f.type.startsWith('image/'));
    if (!files.length) {
      toast('请选择图片文件（JPG / PNG / WebP）');
      return;
    }
    const had = pages.length > 0;
    const jobs = files.map(file => new Promise(resolve => {
      const src = URL.createObjectURL(file);
      const img = new Image();
      img.onload = () => {
        resolve({
          id: uid(),
          src,
          blobUrl: true,
          width: img.naturalWidth,
          height: img.naturalHeight,
          trim: { top: 0, right: 0, bottom: 0, left: 0 }
        });
      };
      img.onerror = () => {
        URL.revokeObjectURL(src);
        resolve(null);
      };
      img.src = src;
    }));
    Promise.all(jobs).then(results => {
      const added = results.filter(Boolean);
      if (!added.length) {
        toast('没有可读取的图片');
        return;
      }
      added.forEach(p => pages.push(p));
      scoreTitle.dataset.demo = '0';
      afterPagesChanged(!had);
      toast('已导入 ' + added.length + ' 页 · 可裁掉页眉页脚');
    });
  }

  function clearPages(revoke) {
    pages.forEach(p => {
      if (revoke !== false && p.blobUrl) {
        try { URL.revokeObjectURL(p.src); } catch (_) {}
      }
    });
    pages.length = 0;
    state.selectedId = null;
    state.totalH = 0;
    state.y = 0;
    state.stops = [];
    state.stopIndex = 0;
  }

  function deletePage(id) {
    const i = pages.findIndex(p => p.id === id);
    if (i < 0) return;
    if (!confirm('删除第 ' + (i + 1) + ' 页？')) return;
    if (state.playing) pause();
    const p = pages[i];
    if (p.blobUrl) {
      try { URL.revokeObjectURL(p.src); } catch (_) {}
    }
    pages.splice(i, 1);
    if (state.selectedId === id) {
      state.selectedId = pages[Math.min(i, pages.length - 1)] ? pages[Math.min(i, pages.length - 1)].id : null;
    }
    afterPagesChanged(false);
    toast('已删除 1 页');
  }

  /* ---------------- demo score ---------------- */
  let demoRng = Math.random;
  function mulberry32(a) {
    return function () {
      a |= 0;
      a = (a + 0x6D2B79F5) | 0;
      let t = Math.imul(a ^ (a >>> 15), 1 | a);
      t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
      return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
    };
  }

  function ln(ctx, x1, y1, x2, y2) {
    ctx.beginPath();
    ctx.moveTo(x1, y1);
    ctx.lineTo(x2, y2);
    ctx.stroke();
  }

  function drawQR(ctx, x, y, size) {
    const n = 9;
    const c = size / n;
    ctx.fillStyle = '#fff';
    ctx.fillRect(x - 3, y - 3, size + 6, size + 6);
    ctx.fillStyle = '#111';
    for (let i = 0; i < n; i++) {
      for (let j = 0; j < n; j++) {
        if (demoRng() < 0.38) ctx.fillRect(x + i * c, y + j * c, c, c);
      }
    }
    const finder = (fx, fy) => {
      ctx.fillStyle = '#fff';
      ctx.fillRect(fx - 1, fy - 1, c * 3 + 2, c * 3 + 2);
      ctx.fillStyle = '#111';
      ctx.fillRect(fx, fy, c * 3, c * 3);
      ctx.fillStyle = '#fff';
      ctx.fillRect(fx + c, fy + c, c, c);
    };
    finder(x, y);
    finder(x + size - 3 * c, y);
    finder(x, y + size - 3 * c);
  }

  function drawChord(ctx, x, y, w, h, label) {
    ctx.fillStyle = '#111';
    ctx.font = '700 12px ' + FONT;
    ctx.textAlign = 'center';
    ctx.fillText(label, x + w / 2, y + 11);
    ctx.textAlign = 'left';
    const top = y + 20;
    const bottom = y + h;
    const left = x + 8;
    const right = x + w - 8;
    ctx.strokeStyle = '#333';
    ctx.lineWidth = 0.9;
    for (let s = 0; s < 6; s++) {
      const sx = left + s * (right - left) / 5;
      ln(ctx, sx, top, sx, bottom);
    }
    for (let f = 0; f < 5; f++) {
      const fy = top + f * (bottom - top) / 4;
      ln(ctx, left, fy, right, fy);
    }
    ctx.fillStyle = '#111';
    for (let d = 0; d < 3; d++) {
      const sx = left + Math.floor(demoRng() * 6) * (right - left) / 5;
      const fy = top + (1 + Math.floor(demoRng() * 3)) * (bottom - top) / 4;
      ctx.beginPath();
      ctx.arc(sx, fy, 3.2, 0, Math.PI * 2);
      ctx.fill();
    }
  }

  function drawDemoSystem(ctx, x, y, w, seed, section, pageIndex) {
    ctx.fillStyle = '#111';
    ctx.font = '700 21px ' + FONT;
    const tw = ctx.measureText(section).width;
    ctx.strokeStyle = '#111';
    ctx.lineWidth = 1.4;
    ctx.strokeRect(x, y - 34, tw + 24, 32);
    ctx.fillText(section, x + 12, y - 10);

    const chords = ['C', 'C/F', 'Cmaj9/G', 'Am7', 'G6/B'];
    for (let c = 0; c < 5; c++) {
      drawChord(ctx, x + 20 + c * ((w - 40) / 5), y + 2, 66, 66, chords[(c + seed + pageIndex) % chords.length]);
    }

    const tabTop = y + 94;
    const gap = 11;
    ctx.strokeStyle = '#333';
    ctx.lineWidth = 1;
    for (let l = 0; l < 6; l++) ln(ctx, x + 34, tabTop + l * gap, x + w - 24, tabTop + l * gap);

    const bars = 5;
    const bw = (w - 58) / bars;
    for (let b = 0; b <= bars; b++) ln(ctx, x + 34 + b * bw, tabTop, x + 34 + b * bw, tabTop + 5 * gap);

    for (let b = 0; b < bars; b++) {
      const bx = x + 34 + b * bw;
      const count = 3 + Math.floor(demoRng() * 3);
      for (let n = 0; n < count; n++) {
        const nx = bx + 22 + demoRng() * (bw - 44);
        const lineIdx = Math.floor(demoRng() * 6);
        const ny = tabTop + lineIdx * gap;
        ctx.fillStyle = '#1c3faa';
        ctx.font = '700 12px monospace';
        ctx.fillText(String(Math.floor(demoRng() * 4)), nx, ny - 2);
        ctx.strokeStyle = '#333';
        ln(ctx, nx + 4, ny - 3, nx + 4, ny - 24);
      }
    }

    ctx.fillStyle = '#666';
    ctx.font = '10px monospace';
    ctx.fillText('TAB', x + 10, tabTop + 3 * gap + 4);
    ctx.fillText('s.gt.', x + 8, tabTop - 6);

    const lyrics = [
      '总 有 些 惊 奇 的 际 遇',
      '比 方 说 当 我 遇 见 你',
      '你 那 双 温 柔 的 眼 睛',
      '出 现 在 我 的 梦 里',
      '我 的 爱 就 像 一 片 云'
    ];
    ctx.fillStyle = '#c26316';
    ctx.font = '17px ' + FONT;
    ctx.fillText(lyrics[(seed + pageIndex) % lyrics.length], x + 44, tabTop + 5 * gap + 30);
  }

  function drawDemoPage(ctx, index, total) {
    const W = 1080;
    const H = 1527;
    demoRng = mulberry32(1000 + index * 77);
    ctx.fillStyle = '#fff';
    ctx.fillRect(0, 0, W, H);
    ctx.textAlign = 'left';

    if (index === 0) {
      drawQR(ctx, 28, 22, 74);
      drawQR(ctx, 978, 22, 74);
      ctx.fillStyle = '#111';
      ctx.textAlign = 'center';
      ctx.font = '800 56px ' + FONT;
      ctx.fillText('[ 小 宇 ]', 540, 82);
      ctx.font = '17px ' + FONT;
      ctx.fillStyle = '#333';
      ctx.fillText('词曲唱：张震岳   |   原调 B   选调 C   |   示例曲谱', 540, 124);
      ctx.textAlign = 'left';
    } else {
      drawQR(ctx, 986, 16, 54);
      ctx.fillStyle = '#333';
      ctx.font = '600 20px ' + FONT;
      ctx.fillText('小宇 · 谱流示例', 42, 52);
      ctx.fillStyle = '#666';
      ctx.font = '14px ' + FONT;
      ctx.fillText('吉他六线谱 · 第 ' + (index + 1) + ' 页', 42, 74);
      ctx.strokeStyle = '#ddd';
      ctx.lineWidth = 1;
      ln(ctx, 28, 92, 1052, 92);
    }

    const top = index === 0 ? 180 : 150;
    const sections = index === 0
      ? ['Intro【前奏】', 'A段【主歌】', 'A段【主歌】', 'B段【副歌】', 'B段【副歌】']
      : ['B段【副歌】', 'A段【主歌】', 'A段【主歌】', 'B段【副歌】', '尾奏【Outro】'];
    const sysH = 224;
    for (let s = 0; s < 5; s++) {
      drawDemoSystem(ctx, 40, top + s * sysH, 1000, s, sections[s], index);
    }

    ctx.save();
    ctx.translate(540, 760);
    ctx.rotate(-0.34);
    ctx.globalAlpha = 0.055;
    ctx.fillStyle = '#000';
    ctx.textAlign = 'center';
    ctx.font = '900 110px ' + FONT;
    ctx.fillText('谱流演示', 0, 0);
    ctx.globalAlpha = 0.03;
    ctx.font = '700 32px ' + FONT;
    ctx.fillText('SCOREFLOW DEMO', 0, 66);
    ctx.restore();

    const fy = H - 92;
    const grad = ctx.createLinearGradient(0, fy, 0, H);
    grad.addColorStop(0, '#2f74d0');
    grad.addColorStop(1, '#194f9c');
    ctx.fillStyle = grad;
    ctx.fillRect(0, fy, W, 92);
    ctx.fillStyle = '#fff';
    ctx.font = '16px ' + FONT;
    ctx.textAlign = 'left';
    ctx.fillText('公众号 | 微博 | bilibili | 淘宝', 36, H - 48);
    ctx.textAlign = 'right';
    ctx.font = '700 20px ' + FONT;
    ctx.fillText((index + 1) + '/' + total, 1042, H - 38);
    ctx.textAlign = 'left';
  }

  function loadDemo() {
    if (pages.length && !confirm('载入示例会替换当前曲谱，继续？')) return;
    if (state.playing) pause();
    clearPages(true);
    const total = 4;
    for (let i = 0; i < total; i++) {
      const canvas = document.createElement('canvas');
      canvas.width = 1080;
      canvas.height = 1527;
      const ctx = canvas.getContext('2d');
      drawDemoPage(ctx, i, total);
      pages.push({
        id: uid(),
        src: canvas.toDataURL('image/png'),
        blobUrl: false,
        width: 1080,
        height: 1527,
        trim: {
          top: i === 0 ? 0 : 0.07,
          right: 0,
          bottom: 0.06,
          left: 0
        }
      });
    }
    scoreTitle.dataset.demo = '1';
    state.selectedId = null;
    afterPagesChanged(true);
    toast('示例已按建议裁掉页眉页脚 · 可继续微调');
  }

  /* ---------------- settings sheet ---------------- */
  function openSettings() {
    if (state.locked) return;
    panel.classList.remove('open');
    settingsSheet.classList.remove('hidden');
    syncScrim();
  }

  function closeSettings() {
    settingsSheet.classList.add('hidden');
    syncScrim();
  }

  function syncScrim() {
    const mobile = window.matchMedia('(max-width: 860px)').matches;
    const panelOpen = mobile && panel.classList.contains('open');
    const sheetOpen = !settingsSheet.classList.contains('hidden');
    scrim.classList.toggle('hidden', !(panelOpen || sheetOpen));
  }

  /* ---------------- input ---------------- */
  let ptr = null;

  function lockedTap(e) {
    const rect = viewport.getBoundingClientRect();
    const x = (e.clientX - rect.left) / Math.max(1, rect.width);
    if (x < 0.22) back();
    else if (x > 0.78) advance();
    else togglePlay();
  }

  function unlockedTap() {
    const hidden = controls.classList.contains('auto-hidden') || controls.classList.contains('hidden');
    if (hidden) {
      showControls(true);
    } else if (state.playing) {
      controls.classList.add('auto-hidden');
      clearTimeout(state.hideTimer);
    }
  }

  viewport.addEventListener('pointerdown', e => {
    if (e.button !== undefined && e.button !== 0) return;
    if (e.target.closest('button, a, input, label, .sheet, .empty')) return;
    if (e.pointerType === 'touch' && e.isPrimary === false) return;
    ptr = {
      id: e.pointerId,
      x: e.clientX,
      y: e.clientY,
      startY: state.y,
      moved: false,
      locked: state.locked
    };
    try { viewport.setPointerCapture(e.pointerId); } catch (_) {}
  });

  viewport.addEventListener('pointermove', e => {
    if (!ptr || e.pointerId !== ptr.id) return;
    if (ptr.locked) return;
    const dx = e.clientX - ptr.x;
    const dy = e.clientY - ptr.y;
    if (Math.abs(dx) + Math.abs(dy) > 8) ptr.moved = true;
    if (ptr.moved) {
      if (state.playing) pause();
      setY(ptr.startY - dy);
    }
  });

  viewport.addEventListener('pointerup', e => {
    if (!ptr || e.pointerId !== ptr.id) return;
    if (Date.now() < state.suppressTapUntil) {
      ptr = null;
      return;
    }
    const wasMoved = ptr.moved;
    const wasLocked = ptr.locked;
    ptr = null;
    if (!wasMoved) {
      if (wasLocked) lockedTap(e);
      else unlockedTap();
    }
    if (state.playing) showControls();
  });

  viewport.addEventListener('pointercancel', () => { ptr = null; });

  viewport.addEventListener('wheel', e => {
    if (!pages.length || state.locked) return;
    e.preventDefault();
    if (state.playing) pause();
    setY(state.y + e.deltaY);
  }, { passive: false });

  /* two-finger long press to unlock */
  viewport.addEventListener('touchstart', e => {
    if (!state.locked) return;
    if (e.touches.length === 2) {
      state.suppressTapUntil = Date.now() + 2000;
      ptr = null;
      clearTimeout(state.unlockTimer);
      state.unlockTimer = setTimeout(() => {
        if (state.locked) {
          setLocked(false);
          state.suppressTapUntil = Date.now() + 800;
        }
      }, 1200);
    } else {
      clearTimeout(state.unlockTimer);
    }
  }, { passive: true });
  viewport.addEventListener('touchmove', () => clearTimeout(state.unlockTimer), { passive: true });
  viewport.addEventListener('touchend', () => clearTimeout(state.unlockTimer));

  let badgeTimer = null;
  lockBadge.addEventListener('pointerdown', e => {
    e.stopPropagation();
    clearTimeout(badgeTimer);
    badgeTimer = setTimeout(() => { if (state.locked) setLocked(false); }, 1200);
  });
  ['pointerup', 'pointerleave', 'pointercancel'].forEach(ev => {
    lockBadge.addEventListener(ev, e => {
      e.stopPropagation();
      clearTimeout(badgeTimer);
    });
  });

  stage.addEventListener('pointermove', () => {
    if (!state.locked) showControls();
  });

  /* keyboard */
  document.addEventListener('keydown', e => {
    const t = e.target;
    if (t && t.closest && t.closest('input, textarea, select')) return;
    if (e.key === 'Escape') {
      closeSettings();
      panel.classList.remove('open');
      syncScrim();
      return;
    }
    if (e.repeat) return;
    const k = e.key;
    if (k === ' ') {
      e.preventDefault();
      togglePlay();
    } else if (k === 'ArrowRight' || k === 'PageDown') {
      e.preventDefault();
      advance();
    } else if (k === 'ArrowLeft' || k === 'PageUp') {
      e.preventDefault();
      back();
    } else if (k === 'ArrowUp') {
      e.preventDefault();
      setSpeed(state.speed + 0.1);
      toast('速度 ' + state.speed.toFixed(1) + ' 屏/分');
    } else if (k === 'ArrowDown') {
      e.preventDefault();
      setSpeed(state.speed - 0.1);
      toast('速度 ' + state.speed.toFixed(1) + ' 屏/分');
    } else if (k === 'l' || k === 'L') {
      setLocked(!state.locked);
    } else if (k === 'f' || k === 'F') {
      toggleFullscreen();
    } else if (k === 'd' || k === 'D') {
      setNight(!state.night);
    } else if (k === 'Home') {
      e.preventDefault();
      if (state.playing) pause();
      state.finished = false;
      setY(0);
      buildStops();
      state.stopIndex = 0;
      updateHud();
    }
  });

  /* ---------------- controls bindings ---------------- */
  btnPlay.addEventListener('click', togglePlay);

  modeSeg.addEventListener('click', e => {
    const b = e.target.closest('button[data-mode]');
    if (!b) return;
    setMode(b.dataset.mode);
  });

  speedRange.addEventListener('input', () => setSpeed(parseFloat(speedRange.value)));

  btnLock.addEventListener('click', () => setLocked(!state.locked));
  btnNight.addEventListener('click', () => setNight(!state.night));
  btnFull.addEventListener('click', toggleFullscreen);
  btnSettings.addEventListener('click', openSettings);
  btnCloseSettings.addEventListener('click', closeSettings);
  scrim.addEventListener('click', () => {
    panel.classList.remove('open');
    closeSettings();
    syncScrim();
  });

  progressTrack.addEventListener('pointerdown', e => {
    if (!pages.length) return;
    const rect = progressTrack.getBoundingClientRect();
    const ratio = clamp((e.clientX - rect.left) / Math.max(1, rect.width), 0, 1);
    if (state.playing) pause();
    state.finished = false;
    setY(ratio * maxY());
    buildStops();
    state.stopIndex = nearestStop(state.y);
    updateHud();
  });

  readRange.addEventListener('input', () => setReadingLine(parseFloat(readRange.value) / 100));
  gapRange.addEventListener('input', () => setGap(parseFloat(gapRange.value)));
  gapRange2.addEventListener('input', () => setGap(parseFloat(gapRange2.value)));

  countInChk.addEventListener('change', () => {
    state.countIn = countInChk.checked;
    saveSettings();
  });
  metroChk.addEventListener('change', () => {
    state.metro = metroChk.checked;
    saveSettings();
    if (state.playing) startMetronome();
  });
  bpmRange.addEventListener('input', () => {
    state.bpm = clamp(parseFloat(bpmRange.value), 40, 200);
    bpmVal.textContent = String(state.bpm);
    saveSettings();
    if (state.playing && state.metro) startMetronome();
  });

  btnApplyDuration.addEventListener('click', () => {
    const d = parseFloat(durationInput.value);
    if (!(d > 0)) {
      toast('请输入整曲时长（分钟）');
      return;
    }
    if (!pages.length) {
      toast('先导入曲谱');
      return;
    }
    const screens = state.totalH / Math.max(1, state.viewH);
    const s = clamp(Math.round((screens / d) * 10) / 10, 0.2, 6);
    setSpeed(s);
    toast('已按 ' + d + ' 分钟校准：' + s.toFixed(1) + ' 屏/分', 3000);
  });

  btnReset.addEventListener('click', () => {
    if (!confirm('重置设置并刷新页面？原型不会保存已导入的曲谱，刷新后需要重新导入。')) return;
    localStorage.removeItem(SETTINGS_KEY);
    location.reload();
  });

  btnAutoStitch.addEventListener('click', () => {
    if (!pages.length) {
      toast('先导入曲谱图片');
      return;
    }
    if (state.playing) pause();
    pages.forEach((p, i) => {
      p.trim.top = i === 0 ? 0 : 0.07;
      p.trim.bottom = 0.06;
    });
    state.finished = false;
    relayoutPreserve();
    updateCropBox();
    toast('已建议裁掉页眉页脚 · 可逐页微调', 3000);
  });

  btnApplyAllCrop.addEventListener('click', () => {
    const p = pages.find(x => x.id === state.selectedId);
    if (!p) return;
    pages.forEach(x => { x.trim.top = p.trim.top; x.trim.bottom = p.trim.bottom; });
    relayoutPreserve();
    toast('已应用到全部 ' + pages.length + ' 页');
  });

  trimTop.addEventListener('input', () => setTrim('top', parseFloat(trimTop.value)));
  trimBottom.addEventListener('input', () => setTrim('bottom', parseFloat(trimBottom.value)));

  /* page list */
  pageList.addEventListener('click', e => {
    const item = e.target.closest('.page-item');
    if (!item) return;
    const btn = e.target.closest('button[data-act]');
    if (btn) {
      const act = btn.dataset.act;
      const i = pages.findIndex(p => p.id === item.dataset.id);
      if (act === 'up' && i > 0) {
        [pages[i - 1], pages[i]] = [pages[i], pages[i - 1]];
        renderPageList();
        renderStrip();
        relayoutPreserve();
        updateCropBox();
      } else if (act === 'down' && i >= 0 && i < pages.length - 1) {
        [pages[i + 1], pages[i]] = [pages[i], pages[i + 1]];
        renderPageList();
        renderStrip();
        relayoutPreserve();
        updateCropBox();
      } else if (act === 'delete') {
        deletePage(item.dataset.id);
      }
      return;
    }
    selectPage(item.dataset.id);
  });

  pageList.addEventListener('dragstart', e => {
    const item = e.target.closest('.page-item');
    if (!item) return;
    state.dragId = item.dataset.id;
    item.classList.add('dragging');
    try { e.dataTransfer.setData('text/plain', state.dragId); } catch (_) {}
    try { e.dataTransfer.effectAllowed = 'move'; } catch (_) {}
  });

  pageList.addEventListener('dragend', e => {
    const item = e.target.closest('.page-item');
    if (item) item.classList.remove('dragging');
    state.dragId = null;
  });

  pageList.addEventListener('dragover', e => e.preventDefault());

  pageList.addEventListener('drop', e => {
    e.preventDefault();
    const target = e.target.closest('.page-item');
    if (!target || !state.dragId) return;
    const from = pages.findIndex(p => p.id === state.dragId);
    const to = pages.findIndex(p => p.id === target.dataset.id);
    if (from < 0 || to < 0 || from === to) return;
    const [moved] = pages.splice(from, 1);
    const insertAt = from < to ? to - 1 : to;
    pages.splice(insertAt, 0, moved);
    renderPageList();
    renderStrip();
    relayoutPreserve();
    updateCropBox();
    toast('页序已调整');
  });

  /* import */
  function pickFile() { fileInput.click(); }
  btnImport.addEventListener('click', pickFile);
  btnImport2.addEventListener('click', pickFile);
  btnEmptyImport.addEventListener('click', pickFile);
  fileInput.addEventListener('change', () => {
    const files = Array.from(fileInput.files || []);
    fileInput.value = '';
    addFiles(files);
  });

  btnDemo.addEventListener('click', loadDemo);
  btnEmptyDemo.addEventListener('click', loadDemo);

  const dragEnter = e => {
    e.preventDefault();
    drop.classList.add('dragover');
  };
  const dragLeave = e => {
    e.preventDefault();
    drop.classList.remove('dragover');
  };
  drop.addEventListener('dragenter', dragEnter);
  drop.addEventListener('dragover', dragEnter);
  drop.addEventListener('dragleave', dragLeave);
  drop.addEventListener('drop', e => {
    e.preventDefault();
    drop.classList.remove('dragover');
    if (e.dataTransfer && e.dataTransfer.files) addFiles(e.dataTransfer.files);
  });
  document.addEventListener('dragover', e => e.preventDefault());
  document.addEventListener('drop', e => e.preventDefault());

  /* panel */
  btnPanel.addEventListener('click', () => {
    if (state.locked) return;
    if (window.matchMedia('(max-width: 860px)').matches) {
      closeSettings();
      panel.classList.toggle('open');
    } else {
      panel.classList.toggle('collapsed');
    }
    syncScrim();
  });

  /* visibility / unload */
  document.addEventListener('visibilitychange', () => {
    if (document.visibilityState === 'hidden' && state.playing) pause();
    if (document.visibilityState === 'visible' && state.playing) requestWakeLock();
  });

  window.addEventListener('beforeunload', e => {
    if (state.playing) {
      e.preventDefault();
      e.returnValue = '';
    }
  });

  document.addEventListener('fullscreenchange', () => {
    btnFull.classList.toggle('on', !!document.fullscreenElement);
  });

  /* resize */
  let resizeRaf = 0;
  const ro = new ResizeObserver(() => {
    cancelAnimationFrame(resizeRaf);
    resizeRaf = requestAnimationFrame(() => {
      if (!pages.length) {
        computeLayout();
        return;
      }
      const oldT = state.totalH || 1;
      const prev = clamp((state.y + state.readingLine * state.viewH) / oldT, 0, 1);
      computeLayout();
      setY(prev * state.totalH - state.readingLine * state.viewH);
      buildStops();
      state.stopIndex = nearestStop(state.y);
      if (state.playing && state.mode === 'page' && !state.turning) scheduleNextTurn();
      updateHud();
    });
  });
  ro.observe(viewport);

  /* ---------------- init ---------------- */
  loadSettings();
  applySettingsToUI();
  computeLayout();
  updateHud();
  updatePlayButton();
  if (!pages.length) controls.classList.add('hidden');
})();

