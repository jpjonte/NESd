window.NesdPerfChart = (() => {
  const STYLE = `
.perf-chart .perf-card { background: var(--surface); border: 1px solid var(--border); border-radius: 8px; padding: 12px; }
.perf-chart .perf-controls { display: flex; gap: 10px; align-items: center; flex-wrap: wrap; margin-bottom: 10px; font-size: 12px; color: var(--text-muted); }
.perf-chart .perf-controls:last-child { margin-bottom: 0; }
.perf-chart select, .perf-chart button { font: inherit; font-size: 12px; background: var(--bg); color: var(--text); border: 1px solid var(--border); border-radius: 4px; padding: 2px 6px; }
.perf-chart button { cursor: pointer; }
.perf-chart .perf-hint { color: var(--text-dim); }
.perf-chart .perf-headline { font-size: 18px; font-weight: 600; color: var(--text); margin-bottom: 10px; }
.perf-chart .perf-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(150px, 1fr)); gap: 6px; }
.perf-chart .perf-panel { background: var(--surface); border-radius: 4px; padding: 4px; cursor: pointer; border: 1px solid transparent; }
.perf-chart .perf-panel:hover { border-color: var(--border); }
.perf-chart .perf-panel.perf-selected { border-color: var(--accent); }
.perf-chart .perf-panel-head { font-size: 10px; color: var(--text-muted); display: flex; justify-content: space-between; gap: 4px; }
.perf-chart .perf-panel-head span:first-child { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.perf-chart .perf-worse { color: var(--perf-worse, var(--accent)); }
.perf-chart .perf-flat { color: var(--text-dim); }
.perf-chart .perf-card + .perf-card { margin-top: 14px; }
.perf-chart .perf-detail-head { display: flex; justify-content: space-between; align-items: center; margin-bottom: 6px; }
.perf-chart .perf-legend { display: flex; gap: 8px; flex-wrap: wrap; }
.perf-chart .perf-chip { padding: 2px 8px; border: 1px solid; border-radius: 10px; font-size: 12px; }
.perf-chart .perf-chip-x, .perf-chart .perf-close { cursor: pointer; color: var(--text-dim); margin-left: 4px; }
.perf-chart .perf-big { display: block; }
.perf-chart .perf-big circle { cursor: pointer; }
.perf-chart .perf-tip { font: 12px ui-monospace, monospace; color: var(--text); min-height: 16px; margin-top: 4px; white-space: pre-wrap; }
.perf-chart .perf-note { font-size: 12px; color: var(--text-dim); margin: -4px 0 10px; }
.perf-chart .perf-empty { padding: 40px; text-align: center; color: var(--text-dim); font-size: 15px; }
`;

  const METRICS = ['frame_us_median', 'frame_us_p90', 'fps_flatout'];
  const METRIC_LABELS = {
    fps_flatout: 'Frames per second (unthrottled)',
    frame_us_median: 'Frame time, median (µs)',
    frame_us_p90: 'Frame time, 90th percentile (µs)',
  };
  const UNSPLIT = new Set(['bench', 'rom', 'machine']);

  const esc = s => String(s).replace(/[&<>"']/g, c => ({'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'})[c]);

  const median = xs => {
    if (!xs || !xs.length) return null;
    const s = xs.slice().sort((a, b) => a - b), m = s.length >> 1;
    return s.length % 2 ? s[m] : (s[m - 1] + s[m]) / 2;
  };

  const seriesColor = n => n === 0 ? 'var(--accent)' : `var(--perf-series-${n % 8}, var(--text-muted))`;

  function speedup(points) {
    const valid = points.filter(p => p.v != null);
    if (!valid.length) return null;

    const age = p => p.firstI || 0;
    const first = valid.reduce((a, b) => b.i < a.i || (b.i === a.i && age(b) < age(a)) ? b : a).v;
    const latest = valid.reduce((a, b) => b.i > a.i || (b.i === a.i && age(b) > age(a)) ? b : a).v;

    return {first, latest, factor: latest / first};
  }

  function injectStyle() {
    if (document.querySelector('style[data-perf-chart]')) return;

    const style = document.createElement('style');
    style.dataset.perfChart = '';
    style.textContent = STYLE;
    document.head.appendChild(style);
  }

  function mount(root, data, options) {
    const opts = {
      layout: 'grid',
      featuredRom: null,
      defaultMetric: 'frame_us_median',
      addSeries: true,
      normalize: true,
      setupMarkers: true,
      setupToggle: false,
      releaseMarkers: true,
      headline: false,
      romTitles: {},
      machineNotes: {},
      ...options,
    };
    const featured = opts.layout === 'featured';
    const romTitle = rom => (opts.romTitles || {})[rom] || rom;

    injectStyle();
    root.classList.add('perf-chart');

    const commits = data.commits;
    const suite = data.series.filter(s => s.params.bench === 'suite');

    if (!commits.length || !suite.length) {
      const text = !suite.length && data.offAxis > 0
        ? `${data.offAxis} results, none on ${data.ref}'s history yet`
        : 'No benchmark results yet';
      root.innerHTML = `<div class="perf-card perf-empty">${esc(text)}</div>`;
      return false;
    }

    root.innerHTML = `
      ${opts.headline ? '<div class="perf-headline"></div>' : ''}
      <div class="perf-card">
        <div class="perf-controls">
          <label>machine <select class="perf-machine"></select></label>
          <label>metric <select class="perf-metric">${METRICS.map(m => `<option value="${m}">${esc(METRIC_LABELS[m] || m)}</option>`).join('')}</select></label>
          ${opts.setupToggle ? '<label><input type="checkbox" class="perf-setup"> Show setup changes</label>' : ''}
          <span class="perf-hint"></span>
        </div>
        <div class="perf-note"></div>
        ${featured ? '' : '<div class="perf-grid"></div>'}
      </div>
      <div class="perf-card perf-detail"${featured ? '' : ' style="display:none"'}>
        <div class="perf-detail-head">
          <div class="perf-legend"></div>
          ${featured ? '' : '<span class="perf-close">✕ close</span>'}
        </div>
        ${opts.addSeries || opts.normalize ? `<div class="perf-controls">
          ${opts.addSeries ? `<span class="perf-hint">+ Add series:</span>
          <select class="perf-a-rom"></select>
          <select class="perf-a-machine"></select>
          <button class="perf-add">Add</button>` : ''}
          ${opts.normalize ? '<label style="margin-left:12px"><input type="checkbox" class="perf-norm"> show as % of first point</label>' : ''}
        </div>` : ''}
        <svg class="perf-big" viewBox="0 0 900 340" width="100%"></svg>
        <div class="perf-tip">hover over a point · click to open the commit</div>
      </div>
      ${featured ? '<div class="perf-card"><div class="perf-grid"></div></div>' : ''}`;

    const $ = cls => root.querySelector('.perf-' + cls);
    const detail = root.querySelector('.perf-detail');
    const metricSel = $('metric');
    const machineSel = $('machine');
    const setupBox = $('setup');
    const normBox = $('norm');

    metricSel.value = METRICS.includes(opts.defaultMetric) ? opts.defaultMetric : METRICS[0];

    if (setupBox) setupBox.checked = opts.setupMarkers;

    const showSetup = () => setupBox ? setupBox.checked : opts.setupMarkers;
    const isNorm = () => normBox ? normBox.checked : false;

    const paramSet = params => Object.fromEntries(Object.keys(params).filter(k => !UNSPLIT.has(k)).sort().map(k => [k, params[k]]));
    const splitParams = params => params.flutter
      ? {...params, flutter: params.flutter.split('.').slice(0, 2).join('.')}
      : params;
    const runs = new Map();
    const machineLabels = new Map();

    for (const s of suite) {
      const {machine, rom, os} = s.params;
      const key = machine + '\u0000' + rom;
      const params = paramSet(s.params);
      const setKey = JSON.stringify(splitParams(params));
      const firstI = Math.min(...s.points.map(p => p.i));
      machineLabels.set(machine, os ? `${machine} (${os})` : machine);

      if (!runs.has(key)) runs.set(key, []);

      for (const p of s.points) runs.get(key).push({setKey, params, firstI, p});
    }

    const machines = [...machineLabels.keys()].sort();
    const allRoms = [...new Set(suite.map(s => s.params.rom))].sort();
    const romsOn = m => allRoms.filter(r => runs.has(m + '\u0000' + r));
    const pointCount = (m, rom) => suite
      .filter(s => s.params.machine === m && (rom == null || s.params.rom === rom))
      .reduce((n, s) => n + s.points.length, 0);

    const indices = suite.flatMap(s => s.points.map(p => p.i));
    const xHi = commits.length - 1;
    const xLo = Math.max(0, Math.min(Math.min(...indices), xHi - 1));
    const span = Math.max(xHi - xLo, 1);
    const visibleReleases = opts.releaseMarkers ? data.releases.filter(r => r.i >= xLo && r.i <= xHi) : [];

    const higherIsWorse = () => metricSel.value.includes('_us');
    const isMedian = () => metricSel.value === 'frame_us_median';
    const fromZero = () => metricSel.value === 'fps_flatout';

    function points(machine, rom, metric) {
      return (runs.get(machine + '\u0000' + rom) || [])
        .map(({setKey, params, firstI, p}) => ({
          i: p.i,
          setKey,
          params,
          firstI,
          v: median(p[metric]),
          p90: median(p.frame_us_p90),
          med: median(p.frame_us_median),
          fps: median(p.fps_flatout),
          n: (p[metric] || []).length,
        }))
        .filter(p => p.v != null);
    }

    function segments(machine, rom) {
      const pts = points(machine, rom, metricSel.value)
        .sort((a, b) => a.i - b.i || a.firstI - b.firstI || (a.setKey < b.setKey ? -1 : a.setKey > b.setKey ? 1 : 0));
      const segs = [];

      for (const p of pts) {
        const last = segs[segs.length - 1];

        if (last && last.setKey === p.setKey) {
          last.pts.push(p);
          continue;
        }

        segs.push({setKey: p.setKey, params: p.params, pts: [p]});
      }

      return segs;
    }

    const paramDiff = (a, b) => [...new Set([...Object.keys(a), ...Object.keys(b)])].sort()
      .filter(k => a[k] !== b[k])
      .map(k => `${k} ${a[k] ?? '–'}→${b[k] ?? '–'}`)
      .join(', ');

    const breaks = segs => segs.slice(1).map((seg, k) => {
      const prev = segs[k];
      return {
        i: (prev.pts[prev.pts.length - 1].i + seg.pts[0].i) / 2,
        label: paramDiff(prev.pts[prev.pts.length - 1].params, seg.pts[0].params),
      };
    });

    const paramText = params => Object.entries(params).map(([k, v]) => `${k} ${v}`).join(', ');

    const fill = (el, entries) => el.innerHTML = entries.map(([v, t]) => `<option value="${esc(v)}">${esc(t)}</option>`).join('');
    fill(machineSel, machines.map(m => [m, machineLabels.get(m)]));
    machineSel.value = machines.reduce((a, b) => pointCount(b) > pointCount(a) ? b : a);

    if (opts.addSeries) {
      fill($('a-machine'), machines.map(m => [m, machineLabels.get(m)]));
      fill($('a-rom'), allRoms.map(r => [r, r]));
    }

    function hint() {
      const band = isMedian() ? ', band = median→p90' : '';
      $('hint').textContent = featured
        ? `· line = median of launches${band} · click a panel to show it above`
        : `· one panel per ROM · line = median of launches${band} · line breaks where the setup changed · click a panel for releases and details`;
    }

    const hasBand = pts => isMedian() && pts.every(p => p.p90 != null);

    function segmentSvg(seg, sx, sy, col, width, dot) {
      let svg = '';

      if (hasBand(seg.pts)) {
        const pts = seg.pts.map(p => `${sx(p.i)},${sy(p.p90)}`).concat(seg.pts.slice().reverse().map(p => `${sx(p.i)},${sy(p.v)}`));
        svg += `<polygon points="${pts.join(' ')}" style="fill:${col}" opacity="0.18"/>`;
      }

      svg += `<polyline points="${seg.pts.map(p => `${sx(p.i)},${sy(p.v)}`).join(' ')}" style="fill:none;stroke:${col}" stroke-width="${width}"/>`;

      if (dot && seg.pts.length === 1) {
        svg += `<circle cx="${sx(seg.pts[0].i)}" cy="${sy(seg.pts[0].v)}" r="${dot}" style="fill:${col}"/>`;
      }

      return svg;
    }

    function latestChange(segs) {
      const newest = segs[segs.length - 1].pts;

      if (newest.length < 2) {
        return `<span class="perf-flat" title="no earlier commit with the same params">new</span>`;
      }

      const last = newest[newest.length - 1].v, prev = newest[newest.length - 2].v;
      const pct = (last - prev) / prev * 100;
      const worse = higherIsWorse() ? pct > 5 : pct < -5;

      return `<span class="${worse ? 'perf-worse' : 'perf-flat'}" title="latest vs previous benched commit with the same params">${pct > 0 ? '+' : ''}${pct.toFixed(1)}%</span>`;
    }

    function yRange(values, padRatio) {
      let lo = values.length ? Math.min(...values) : 0, hi = values.length ? Math.max(...values) : 1;

      if (fromZero()) lo = 0;

      if (hi === lo) { lo *= 0.95; hi = hi * 1.05 || 1; }

      const pad = (hi - lo) * padRatio;

      return [fromZero() ? lo : lo - pad, hi + pad];
    }

    let series = [];
    let tips = [];
    let preferredRom = opts.featuredRom;

    function featuredRomOn(machine) {
      const roms = romsOn(machine).filter(r => segments(machine, r).length);

      if (roms.includes(preferredRom)) return preferredRom;
      if (!roms.length) return null;

      return roms.reduce((a, b) => pointCount(machine, b) > pointCount(machine, a) ? b : a);
    }

    function drawGrid() {
      hint();
      const grid = $('grid');
      grid.innerHTML = '';
      const w = 120, h = 60;
      const sx = i => ((i - xLo) / span) * w;
      const machine = machineSel.value;

      for (const rom of romsOn(machine)) {
        const segs = segments(machine, rom);
        if (!segs.length) continue;

        const all = segs.flatMap(s => s.pts);
        const [lo, hi] = yRange(all.map(p => p.v).concat(hasBand(all) ? all.map(p => p.p90) : []), 0.08);
        const sy = v => h - ((v - lo) / (hi - lo)) * h;

        let svg = '';

        for (const seg of segs) svg += segmentSvg(seg, sx, sy, 'var(--perf-panel-line, var(--text-muted))', 1.2, 1.8);

        const selected = featured && series.length && series[0].rom === rom;
        const d = document.createElement('div');
        d.className = 'perf-panel' + (selected ? ' perf-selected' : '');
        d.innerHTML = `<div class="perf-panel-head"><span title="${esc(rom)}">${esc(rom)}</span>${latestChange(segs)}</div>
          <svg viewBox="0 0 ${w} ${h}" width="100%" preserveAspectRatio="none" style="display:block;height:60px">${svg}</svg>`;
        d.onclick = () => featured ? pickFeatured(rom) : openDetail(machine, rom);
        grid.appendChild(d);
      }
    }

    function drawHeadline() {
      const el = $('headline');
      if (!el) return;

      const s = series[0];
      const gain = s ? speedup(points(s.machine, s.rom, 'fps_flatout')) : null;

      if (!gain) {
        el.style.display = 'none';
        return;
      }

      const factor = gain.factor >= 1
        ? `${fmtFactor(gain.factor)}× faster`
        : `${fmtFactor(1 / gain.factor)}× slower`;
      el.style.display = '';
      el.textContent = `${romTitle(s.rom)}: ${Math.round(gain.first)} fps → ${Math.round(gain.latest)} fps (${factor})`;
    }

    const fmtFactor = f => f >= 10 ? f.toFixed(0) : f.toFixed(1);

    function showFeatured() {
      const machine = machineSel.value;
      const rom = featuredRomOn(machine);
      series = rom ? [{machine, rom}] : [];
      drawHeadline();
      drawBig();
      drawGrid();
    }

    function pickFeatured(rom) {
      preferredRom = rom;
      showFeatured();
      (root.querySelector('.perf-headline') || root).scrollIntoView({behavior: 'smooth', block: 'nearest'});
    }

    function openDetail(machine, rom) {
      series = [{machine, rom}];

      if (opts.addSeries) {
        $('a-rom').value = rom;
        $('a-machine').value = machine;
      }

      detail.style.display = 'block';
      drawBig();
      detail.scrollIntoView({behavior: 'smooth'});
    }

    const detailOpen = () => detail.style.display !== 'none';

    if (!featured) {
      $('close').onclick = () => detail.style.display = 'none';
      document.addEventListener('keydown', e => { if (e.key === 'Escape') detail.style.display = 'none'; });
    }

    if (opts.addSeries) {
      $('add').onclick = () => {
        const machine = $('a-machine').value, rom = $('a-rom').value;
        if (!series.some(s => s.machine === machine && s.rom === rom)) series.push({machine, rom});
        drawBig();
      };
    }

    if (normBox) normBox.onchange = drawBig;

    if (setupBox) setupBox.onchange = drawBig;

    const fmt = (v, norm) => {
      if (norm) return v.toFixed(0) + '%';
      if (Math.abs(v) >= 10000) return (v / 1000).toFixed(0) + 'k';
      if (Math.abs(v) >= 1000) return (v / 1000).toFixed(1) + 'k';
      return v.toFixed(0);
    };

    const short = sha => sha.slice(0, 7);

    function fitLabels(items, lo, hi) {
      const taken = [];

      return items.filter(item => {
        const half = item.text.length * 3.2 + 4;
        item.x = Math.min(Math.max(item.x, lo + half), hi - half);
        const a = item.x - half, b = item.x + half;

        if (taken.some(([c, d]) => a < d && c < b)) return false;

        taken.push([a, b]);
        return true;
      });
    }

    function drawBig() {
      const norm = isNorm();
      const W = 900, H = 340, L = 52, R = 10, B = 24, T = 36;
      const lines = series.map(s => {
        const segs = segments(s.machine, s.rom);
        const base = segs.length ? segs[0].pts[0].v : 1;
        const val = v => norm ? v / base * 100 : v;
        return {...s, segs, val};
      });

      const all = lines.flatMap(l => l.segs.flatMap(seg => seg.pts.flatMap(p =>
        [l.val(p.v)].concat(hasBand(seg.pts) ? [l.val(p.p90)] : []))));
      const [lo, hi] = yRange(all, 0.06);

      const x = i => L + ((i - xLo) / span) * (W - L - R);
      const y = v => (H - B) - ((v - lo) / (hi - lo)) * (H - B - T);
      const dim = 'var(--text-dim)';
      const release = 'var(--perf-release, var(--text-dim))';
      let out = '';

      for (let k = 0; k <= 5; k++) {
        const t = lo + (hi - lo) * k / 5;
        out += `<line x1="${L}" x2="${W - R}" y1="${y(t)}" y2="${y(t)}" style="stroke:var(--perf-grid, var(--border))"/><text x="${L - 6}" y="${y(t) + 4}" style="fill:${dim}" font-size="11" text-anchor="end">${fmt(t, norm)}</text>`;
      }

      const majorFirst = (a, b) => (b.tag.endsWith('.0') - a.tag.endsWith('.0')) || b.i - a.i;
      const shownTags = fitLabels(visibleReleases.map(r => ({...r, x: x(r.i), text: r.tag})).sort(majorFirst), L, W - R);

      for (const r of visibleReleases) {
        out += `<line x1="${x(r.i)}" x2="${x(r.i)}" y1="${T - 18}" y2="${H - B}" style="stroke:${release}" opacity="0.22"><title>${esc(r.tag)}</title></line>`;
      }

      for (const r of shownTags) {
        out += `<text x="${r.x}" y="${T - 22}" style="fill:${release}" font-size="11" text-anchor="middle">${esc(r.tag)}</text>`;
      }

      if (showSetup()) {
        lines.forEach((l, n) => {
          const col = seriesColor(n);
          for (const b of breaks(l.segs).map(b => ({...b, x: x(b.i)}))) {
            out += `<line class="perf-break" x1="${b.x}" x2="${b.x}" y1="${T - 4}" y2="${H - B}" style="stroke:${col}" stroke-dasharray="1 3" opacity="0.45"/>`;
            out += `<path class="perf-break" d="M${b.x - 4} ${T - 8}h8l-4 6z" style="fill:${col}"><title>${esc(b.label)}</title></path>`;
          }
        });
      }

      const first = commits[xLo], last = commits[xHi];
      out += `<text x="${L}" y="${H - 6}" style="fill:${dim}" font-size="11">← ${short(first.sha)} ${first.time.slice(0, 10)}</text>`;
      out += `<text x="${W - R}" y="${H - 6}" style="fill:${dim}" font-size="11" text-anchor="end">${short(last.sha)} ${last.time.slice(0, 10)} · main →</text>`;

      tips = [];

      lines.forEach((l, n) => {
        const col = seriesColor(n);
        const sy = v => y(l.val(v));

        for (const seg of l.segs) {
          out += segmentSvg(seg, x, sy, col, featured ? 2 : 1.5, 0);

          for (const p of seg.pts) {
            const k = tips.length;
            const c = commits[p.i];
            const med = p.med != null ? `median ${Math.round(p.med)} µs` : '';
            const p90 = p.p90 != null ? `p90 ${Math.round(p.p90)} µs` : '';
            const fps = p.fps != null ? `${p.fps.toFixed(1)} fps` : '';
            tips.push({
              sha: c.sha,
              text: `${short(c.sha)}  ${c.subject}\n${l.rom} @ ${machineLabels.get(l.machine)}  ${[med, p90, fps].filter(Boolean).join('  ')}  (${p.n} launches)\n${paramText(p.params)}`,
            });
            out += `<circle cx="${x(p.i)}" cy="${sy(p.v)}" r="3.5" style="fill:var(--bg);stroke:${col}" data-k="${k}"/>`;
          }
        }
      });

      const big = $('big');
      big.innerHTML = out;
      big.onmouseover = e => {
        const k = e.target.dataset && e.target.dataset.k;
        if (k != null) $('tip').textContent = tips[+k].text;
      };
      big.onclick = e => {
        const k = e.target.dataset && e.target.dataset.k;
        if (k != null && data.commitUrl) window.open(data.commitUrl + tips[+k].sha, '_blank', 'noopener');
      };

      const removable = opts.addSeries && series.length > 1;
      $('legend').innerHTML = series.map((s, n) =>
        `<span class="perf-chip" style="border-color:${seriesColor(n)}">${esc(romTitle(s.rom))} · ${esc(machineLabels.get(s.machine))}${removable ? `<span class="perf-chip-x" data-n="${n}" title="remove">✕</span>` : ''}</span>`).join('');
      root.querySelectorAll('.perf-legend [data-n]').forEach(el => el.onclick = () => { series.splice(+el.dataset.n, 1); drawBig(); });
    }

    machineSel.onchange = featured ? showFeatured : drawGrid;
    const noteEl = $('note');
    const updateNote = () => {
      const note = (opts.machineNotes || {})[machineSel.value] || '';
      noteEl.textContent = note;
      noteEl.style.display = note ? '' : 'none';
    };

    machineSel.addEventListener('change', updateNote);
    updateNote();
    metricSel.onchange = () => {
      if (featured) return showFeatured();

      drawGrid();
      if (detailOpen()) drawBig();
    };

    if (featured) {
      showFeatured();
    } else {
      drawGrid();
    }

    return true;
  }

  return {mount, speedup};
})();
