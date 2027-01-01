// 07 · Home-screen widgets: one render function per widget, (w, h) in cells -> HTML.
// Sizes follow Android's portrait formula: width 73n - 16 dp, height 118m - 16 dp.
const PW = w => 73 * w - 16, PH = h => 118 * h - 16;
const nf = n => Math.round(n).toLocaleString('en-US'), kg = n => n.toFixed(1).replace(/\.0$/, '');
const S0 = () => ({
  meal: 1, meals: [420, 0, 0, 180], prot: 62, undo: null,
  wo: 'today', ex: 0, done: [1, 0, 0, 0, 0], vol: 600, kgv: 100, reps: 6,
  stat: 'bench', hist: [[0, 100, 6]],
});
let S = S0();

// ---------- icons and small parts ----------
const svg = (d, s = 18) => `<svg width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${d}</svg>`;
const I = {
  plus: svg('<path d="M12 5v14M5 12h14"/>'), check: svg('<path d="M5 12.5l4.5 4.5L19 7.5"/>'),
  play: svg('<path d="M8 5.5v13l10.5-6.5z" fill="currentColor"/>', 16),
  ai: svg('<path d="M12 3.5c.8 5 3 7.500 8.500 8.500-5.500 1-7.700 3.500-8.500 8.500-.8-5-3-7.500-8.500-8.500 5.500-1 7.700-3.500 8.500-8.500z"/>'),
  code: svg('<path d="M4 6v12M8 6v12M11 6v12M15 6v12M17.500 6v12M20.500 6v12"/>'),
  cam: svg('<path d="M4 8h3.500l1.500-2.500h6L16.500 8H20v11H4z"/><circle cx="12" cy="13" r="3.300"/>'),
  mic: svg('<rect x="9" y="3.500" width="6" height="11" rx="3"/><path d="M5.500 11.500a6.500 6.500 0 0 0 13 0M12 18v3"/>'),
};
const btn = (act, cls, html, label) => `<button class="${cls}" data-a="${act}"${label ? ` aria-label="${label}"` : ''}>${html}</button>`;
const open = (where, cls, html, label) => btn('open:' + where, cls, html, label);
const num = (v, size, unit = '') => `<div class="wnum" style="font-size:${size}px">${v}${unit ? `<small>${unit}</small>` : ''}</div>`;
const gap = '<div class="wf"></div>';
const facts = a => `<div class="wfacts">${a.map(([k, v]) => `<div>${v}<small>${k}</small></div>`).join('')}</div>`;
const factRows = (a, c = 'r28') => a.map(([k, v]) => `<div class="wrow ${c}"><span class="e m s">${k}</span><span>${v}</span></div>`).join('');

// ---------- 1 · Food ----------
const MEALS = ['Breakfast', 'Lunch', 'Dinner', 'Snacks'];
const SAVED = [['Chicken rice bowl', 640, 48], ['Skyr with oats', 380, 32], ['Protein shake', 180, 30], ['Tuna wrap', 450, 35], ['Banana', 105, 1], ['Cheese bread', 320, 18], ['Lentil soup', 410, 24]];
function food(w, h) {
  const left = 2400 - S.meals.reduce((a, b) => a + b), m = MEALS[S.meal];
  const add = `entry form · ${m}`, ai = (c = 'ci') => open('Ask AI · text, dictation or photo', c, I.ai, 'Ask AI'), mic = (c = 'ci') => open('dictation · Ask AI', c, I.mic, 'Dictate'), duo = c => `<div class="wr" style="flex:none">${mic(c)}${ai(c)}</div>`;
  const mealBtns = (cols, pick) => `<div class="wmeals" style="grid-template-columns:repeat(${cols},minmax(0,1fr))">${MEALS.map((n, i) =>
    btn(pick ? 'meal:' + i : `open:entry form · ${n}`, 'meal' + (i == S.meal ? ' on' : ''), `<span class="e xs m">${n}</span><span class="e">${S.meals[i] ? nf(S.meals[i]) : '<span class="a">＋</span>'}</span>`)).join('')}</div>`;
  const tools = `<div class="wtools">${ai()}${mic()}${w > 2 ? open('photo · Ask AI', 'ci', I.cam, 'Photo') : ''}${w > 2 ? open('barcode scanner', 'ci', I.code, 'Scan barcode') : ''}</div>`;
  if (w == 1) {
    if (h == 1) return `<span class="xs m">${m}</span>${open(add, 'ci p', I.plus, 'Add ' + m)}<span class="xs">${nf(left)}</span>`;
    const top = `<div>${num(nf(left), 17)}<span class="xs m">kcal left</span></div>`;
    if (h == 2) return top + `<span class="s">${m}</span>` + open(add, 'ci p', I.plus, 'Add ' + m) + mic() + ai();
    return top + mealBtns(1) + gap + mic() + ai() + (h == 4 ? open('photo · Ask AI', 'ci', I.cam, 'Photo') + open('barcode scanner', 'ci', I.code, 'Scan barcode') : '');
  }
  const head = (size, right) => `<div class="wr b">${num(nf(left), size, w == 2 ? 'left' : 'kcal left')}${right || ''}</div>`;
  if (h == 1) {
    if (w == 2) return `<div style="flex:none"><div class="m s" style="line-height:14px">${m}</div>${head(22)}</div>` + gap.replace('wf"', 'wf" style="margin:-4px 0"') + `<div class="wr" style="flex:none">${open(add, 'pill f lo', I.plus, 'Add ' + m)}${mic('ci c32')}</div>`;
    if (w == 3) return head(26) + gap + `<div class="wr">${open(add, 'pill f', '＋ ' + m)}${mic()}${ai()}</div>`;
    return `<div class="wr b" style="height:24px;flex:none">${num(nf(left), 24, 'kcal left')}${duo('ci t')}</div>` + mealBtns(4);
  }
  if (w == 2 && h == 2) return head(25) + gap + mealBtns(2) + gap + `<div class="wr">${open('Ask AI · text, dictation or photo', 'pill q f', 'Ask AI')}${mic()}</div>`;
  if (w == 3 && h == 2) return head(30) + gap + mealBtns(2) + gap + `<div class="wr">${open('Ask AI · text, dictation or photo', 'pill q f', I.ai + 'Ask AI', 'Ask AI')}${mic()}${open('barcode scanner', 'ci', I.code, 'Scan barcode')}</div>`;
  // From here on there is room for Saved: picking a meal selects it, one tap on a saved item logs it there.
  const macros = h == 4 || (h == 3 && w == 4);
  const fixed = 24 + 30 + (w == 4 ? 46 : 98) + 20 + (h > 2 ? 36 : 0) + (macros ? 20 : 0) + 8 * (3 + (h > 2) + macros);
  const n = Math.min(SAVED.length, Math.floor((PH(h) - fixed) / 36));
  const rows = SAVED.slice(0, n).map(([name, k], i) => S.undo && S.undo.i == i
    ? btn('undo', 'wrow', `<span class="e m">Logged</span><span class="a">Undo</span>`)
    : btn('log:' + i, 'wrow', `<span class="e">${name}</span><span class="m s">${k}</span>`)).join('');
  return head(30, h == 2 ? duo() : '')
    + (macros ? `<div><div class="wr b s" style="margin-bottom:4px"><span class="m">Protein</span><span>${S.prot} / 160 g</span></div><div class="wbar"><i style="width:${Math.min(100, S.prot / 1.6)}%"></i></div></div>` : '')
    + mealBtns(w == 4 ? 4 : 2, true)
    + `<div class="wf"><div class="wr b s" style="height:20px"><span class="m e">${w == 2 ? 'Saved' : 'Saved, to ' + m}</span>${open(add, 'a', '＋ New')}</div>${rows}</div>`
    + (h > 2 ? tools : '');
}

// ---------- 2 · Workout ----------
const EX = [['Back squat', 4, 6, 100, 'legs'], ['Romanian deadlift', 3, 8, 80, 'legs'], ['Leg press', 3, 10, 160, 'legs'], ['Calf raise', 3, 12, 60, 'legs'], ['Cable crunch', 3, 12, 35, 'core']];
const SPLIT = '<div class="wsplit"><i style="flex:13;background:var(--legs)"></i><i style="flex:3;background:var(--core)"></i></div>';
const spare = (h, used, row) => Math.max(0, Math.floor((PH(h) - 24 - used) / row));
function workout(w, h) {
  let st = S.wo; const roomy = w > 2 && h == 1 || h > 1;
  if (!roomy && (st == 'skip' || st == 'move')) st = S.from || 'today';
  const late = (S.from || st) == 'missed' || st == 'missed', when = late ? 'Missed Wed' : 'Today';
  const dot = `<i class="wdot" style="background:var(--${late ? 'warn' : 'accent'})"></i>`;
  const title = `<div class="wr"><span class="e" style="font-size:${w == 1 ? 12 : w == 2 && h == 1 ? 15 : h == 1 || w == 2 ? 17 : 22}px">Lower B</span></div>`;
  const list = (n, prog) => EX.slice(0, n).map(([x, s, r, k, c], i) => `<div class="wrow${h == 4 ? '' : ' r28'}">${w > 2 ? `<i class="wdot" style="background:var(--${c})"></i>` : ''}<span class="e${prog && i == S.ex ? ' md' : prog && S.done[i] >= s ? ' m' : ''}">${x}</span><span class="m s">${prog ? `${S.done[i]}/${s}` : `${s}${w > 2 ? ' × ' : '×'}${r}${w > 2 ? ` · ${k} kg` : ''}`}</span></div>`).join('');

  const rh = h == 4 ? 36 : 28;
  if (st == 'done') {
    const sets = S.done.reduce((a, b) => a + b), stat = [['sets', sets], ['kg volume', nf(S.vol)], ['kcal', '~' + sets * 14]];
    if (w == 1) return `<span class="ci" style="margin-top:2px">${I.check}</span><span class="s">Lower B</span>` + (h == 1 ? '<span class="xs m">done</span>' : gap + stat.slice(0, h).map(([k, v]) => `<div>${v}<div class="xs m">${k}</div></div>`).join(gap) + gap);
    const head = `<div class="wr b">${title}<span class="a">${I.check}</span></div>`;
    if (h == 1) return head + gap + (w == 2 ? `<span class="m">${sets} ${sets == 1 ? 'set' : 'sets'} logged</span>` : facts(stat));
    const n = Math.min(5, spare(h, w == 2 ? 150 : 128, rh));
    return head + `<span class="m s">Done today</span>` + (w == 2 ? `<div>${factRows(stat)}</div>` : facts(stat)) + `<div>${list(n, true)}</div>` + gap + (w == 2 && h == 2 ? '' : `<span class="m s e">${w == 2 ? 'Mon: Upper A' : 'Next: Upper A · Mon'}</span>`);
  }

  if (st == 'run') {
    const [x, sets, , , ] = EX[S.ex], d = S.done[S.ex];
    const dots = `<div class="wsets">${Array.from({ length: sets }, (_, i) => `<i class="${i < d ? 'd' : ''}"></i>`).join('')}</div>`;
    const step = (k, v, u, c = '') => `<div class="wstep wf">${btn(k + ':-1', 'ci o ' + c, '−', 'Less ' + u)}<div class="v">${v}<small>${u}</small></div>${btn(k + ':1', 'ci o ' + c, '+', 'More ' + u)}</div>`;
    const set = `${kg(S.kgv)} × ${S.reps}`;
    if (w == 1) {
      const nm = `<span class="xs ${h == 1 ? 'e' : 'wnm'}" style="max-width:47px">${x}</span>`;
      if (h == 1) return nm + btn('set', 'ci p', I.check, 'Log set') + `<span class="xs">${set}</span>`;
      if (h == 2) return nm + dots + gap + `${num(kg(S.kgv), 19)}<span class="xs m">kg</span>${num(S.reps, 19)}<span class="xs m">reps</span>` + gap + btn('set', 'ci p', I.check, 'Log set');
      const c = h == 3 ? 'ci o t' : 'ci o', v = (k, val, u) => btn(k + ':1', c, '+', 'More ' + u) + `<div>${num(val, 19)}<span class="xs m">${u}</span></div>` + btn(k + ':-1', c, '−', 'Less ' + u);
      return nm + dots + gap + v('kg', kg(S.kgv), 'kg') + gap + v('reps', S.reps, 'reps') + gap + btn('set', 'ci p', I.check, 'Log set') + (h == 4 ? gap + btn('finish', 'tx s', 'Finish') : '');
    }
    if (h == 1) {
      const head = `<div class="wr b"><span class="e md">${x}</span>${w > 2 ? dots : `<span class="m s">${d + 1}/${sets}</span>`}</div>`;
      if (w == 2) return head + gap + btn('set', 'pill', I.check + set);
      if (w == 3) return head + gap + `<div class="wr b"><span style="font-size:19px;font-weight:300">${kg(S.kgv)} kg × ${S.reps}</span>${btn('set', 'ci p', I.check, 'Log set')}</div>`;
      return head + gap + `<div class="wr" style="gap:12px">${step('kg', kg(S.kgv), 'kg', 't')}${step('reps', S.reps, 'reps', 't')}${btn('set', 'ci p', I.check, 'Log set')}</div>`;
    }
    const side = w == 4, used = (side ? 40 : 88) + 20 + 7 + 36 + 8 * 5 + (h > 2 ? 40 : 0);
    const n = Math.min(5, spare(h, used, rh));
    return `<div class="wr b"><span class="e md" style="font-size:${w == 2 ? 14 : 16}px">${x}</span>${w > 2 ? `<span class="m s">Set ${d + 1} of ${sets}</span>` : ''}</div>${dots}`
      + (side ? `<div class="wr" style="gap:22px">${step('kg', kg(S.kgv), 'kg')}${step('reps', S.reps, 'reps')}</div>` : `<div class="wr">${step('kg', kg(S.kgv), 'kg', w == 2 ? 't' : '')}</div><div class="wr">${step('reps', S.reps, 'reps', w == 2 ? 't' : '')}</div>`)
      + btn('set', 'pill', 'Log set') + (n ? `<div>${list(n, true)}</div>` : '') + gap
      + (h > 2 ? `<div class="wr">${btn('unset', 'tx', 'Undo')}${btn('finish', 'tx', 'Finish')}</div>` : '');
  }

  if (st == 'skip' || st == 'move') {
    const opts = st == 'skip' ? [['skipyes', 'Skip', 'pill'], ['back', w > 1 ? 'Keep' : 'No', 'pill q']]
      : [...(late ? [['moved:today', 'Today', 'pill q']] : []), ['moved:tomorrow', w == 1 ? 'Tmrw' : 'Tomorrow', 'pill q'], ['open:calendar · move Lower B', w == 1 ? 'Date' : w == 3 && h == 1 ? 'Other' : 'Other day', 'pill q']];
    const b = opts.map(([a, t, c]) => btn(a, c + (h == 1 ? ' f auto' : '') + (w == 1 ? ' lo s' : ''), t)).join('');
    const q = st == 'skip' ? 'Skip Lower B?' : 'Move Lower B to';
    if (w == 1) return `<span class="s">${q}</span>${gap}${b.replace(/class="/g, 'style="align-self:stretch;padding:0" class="')}${st == 'move' ? btn('back', 'tx s', 'Back') : ''}`;
    const back = st == 'move' ? btn('back', 'm s', 'Back') : '';
    if (h == 1) return `<div class="wr b"><span class="e">${q}</span>${back}</div>${gap}<div class="wr" style="gap:6px">${b}</div>`;
    return `<div class="wr b"><span style="font-size:${w == 2 ? 15 : 19}px">${q}</span></div>${st == 'skip' && !(w == 2 && h == 2) ? '<span class="m s">The order of your plan stays the same.</span>' : ''}${gap}${b}${back ? `<div class="wr" style="height:${h == 2 && late ? 14 : 24}px;margin-top:${h == 2 && late ? -4 : 0}px;justify-content:center;flex:none">${back}</div>` : ''}`;
  }

  if (st == 'rest') {
    if (w == 1) return gap + `<span class="s">${h == 1 ? 'Rest' : 'Rest day'}</span>${gap}<span class="xs m">Mon</span><span class="s">Upper A</span>` + gap + (h > 1 ? btn('open:Upper A · start early', 'ci', I.play, 'Start early') : '');
    return `<span class="m s">Rest day</span><div class="wc"><span style="font-size:${h == 1 ? 17 : 22}px">Upper A</span><span class="m s">${w == 2 && h == 1 ? 'Monday' : 'Next, on Monday'}</span></div>` + gap + (h > 1 ? btn('open:Upper A · start early', 'pill q', 'Start early') : '');
  }

  // planned today, or missed
  const acts = btn('ask:move', 'tx', 'Move') + btn('ask:skip', 'tx', 'Skip');
  if (w == 1) {
    if (h == 1) return title + btn('start', 'ci p', I.play, 'Start') + `<span class="xs m">${late ? 'Missed' : when}</span>`;
    return `${dot}${title}<span class="xs m">${when}</span>` + (h > 2 ? gap + `${SPLIT}<span class="xs m">5 exercises<br>16 sets</span>` : '') + gap + btn('start', 'ci p', I.play, 'Start') + `<div class="wc s" style="gap:2px">${acts.replace(/class="tx"/g, 'class="tx" style="height:30px;flex:none"')}</div>`;
  }
  const top = `<div class="wr s">${dot}<span class="m e">${when}</span></div>`;
  if (h == 1) return `<div class="wr b">${title}<span class="wr s" style="flex:none;gap:5px">${w == 2 ? '' : dot}<span class="${w == 2 && late ? 'md' : 'm'}">${w == 2 ? (late ? 'Wed' : 'Today') : when}</span></span></div>${gap}<div class="wr">${btn('start', 'pill f', I.play + 'Start')}${w > 2 ? acts.replace(/class="tx"/g, `class="tx" style="flex:0 0 ${w == 3 ? 38 : 52}px"`) : ''}</div>`;
  const n = Math.min(5, spare(h, 14 + 28 + 4 + 36 + (w < 4 ? 40 : 0) + 40 + (h == 4 ? 84 : 0), rh));
  const go = btn('start', 'pill' + (w == 4 ? ' f' : ''), I.play + 'Start');
  return top + title + (n ? '' : '<span class="m s">5 exercises</span>') + SPLIT + `<div>${list(n)}</div>` + gap + (h == 4 ? `<div><span class="m s">After that</span>${[['Upper A', 'Mon'], ['Lower A', 'Wed']].map(([a, b]) => `<div class="wrow r28"><span class="e">${a}</span><span class="m s">${b}</span></div>`).join('')}</div>` : '')
    + (w == 4 ? `<div class="wr">${go}${acts.replace(/class="tx"/g, 'class="tx" style="flex:0 0 56px"')}</div>` : go + `<div class="wr" style="flex:none">${acts}</div>`);
}

// ---------- 3 · Statistics ----------
const ST = {
  bench: { opt: 'Exercise', t: 'Bench press', s: 'Bench', v: '90', u: 'kg', d: '+7.5', p: '3 months', l: [82.5, 82.5, 80, 85, 85, 82.5, 85, 87.5, 85, 87.5, 87.5, 90], pr: [3, 7, 11], f: [['1 rep', '90 kg'], ['5 reps', '82.5 kg'], ['10 reps', '70 kg']], more: [['Best volume', '2,940 kg'], ['Workouts', '12'], ['Last done', 'Tue']], where: 'Bench press · progress' },
  weight: { opt: 'Body weight', t: 'Body weight', s: 'Weight', v: '82.4', u: 'kg', d: '−1.8', p: '3 months', l: [84.2, 84, 84.1, 83.7, 83.5, 83.6, 83.2, 83, 83.1, 82.8, 82.6, 82.4], g: 80, f: [['Target', '80 kg'], ['To go', '2.4 kg'], ['Per week', '−0.15']], more: [['Highest', '84.2 kg'], ['Lowest', '82.4 kg'], ['Weigh-ins', '61']], where: 'Body' },
  kcal: { opt: 'Calories & protein', t: 'Average kcal', s: 'kcal/day', v: '2,310', u: 'kcal', d: '−90', p: '7 days', b: [2280, 2410, 2150, 2390, 2620, 2240, 2080], g: 2400, x: 'SSMTWTF', f: [['Protein', '148 g'], ['On target', '5 of 7'], ['Target', '2,400']], more: [['Carbs', '241 g'], ['Fat', '78 g'], ['Highest', '2,620']], where: 'Food · trends' },
  balance: { opt: 'Energy balance', t: 'Energy balance', s: 'Balance', v: '−340', u: 'kcal', d: 'a day', p: '7 days', b: [-420, -180, -510, -360, 120, -470, -560], x: 'SSMTWTF', f: [['Eaten', '2,310'], ['Burned', '2,650'], ['Week', '−2,380']], more: [['From workouts', '640 kcal'], ['Days below', '6 of 7'], ['Goal', '−350']], where: 'Energy · in and out' },
  workouts: { opt: 'Workouts', t: 'Workouts', s: 'Workouts', v: '3', u: 'this week', d: 'of 4', p: '8 weeks', b: [3, 4, 2, 4, 4, 3, 4, 3], x: ['44', '45', '46', '47', '48', '49', '50', '51'], f: [['Average', '3.4'], ['Sets', '52'], ['Volume', '18.2 t']], more: [['Best week', '4'], ['This month', '9'], ['This year', '148']], where: 'Training · weeks' },
  records: { opt: 'Records', t: 'Latest record', s: 'Bench', v: '90', u: 'kg', d: '+2.5', p: 'Bench press', r: [['Bench press', '90 kg', 'Tue'], ['Back squat', '107.5 kg', '4 Dec'], ['Deadlift', '140 kg', '27 Nov'], ['Pull-up', '11 reps', '20 Nov'], ['Overhead press', '55 kg', '9 Nov'], ['Leg press', '180 kg', '2 Nov'], ['Row', '75 kg', '28 Oct'], ['Calf raise', '70 kg', '21 Oct']], f: [], more: [], where: 'Records' },
};
function plot(c, W, H, axis) {
  const B = axis && c.x ? 14 : axis ? 5 : 2, T = 5, ys = c.l || c.b, all = c.g ? [...ys, c.g] : ys;
  let lo = c.b ? Math.min(0, ...all) : Math.min(...all), hi = c.b ? Math.max(0, ...all) : Math.max(...all);
  const L = axis && c.l ? 26 : 2, y = v => T + (H - B - T) * (hi - v) / (hi - lo || 1), n = ys.length;
  let s = '';
  if (axis && c.l) [lo, hi].forEach(g => s += `<line x1="${L}" x2="${W}" y1="${y(g)}" y2="${y(g)}" stroke="var(--line)"/><text x="0" y="${y(g) + 3.5}" font-size="10" fill="var(--mute)">${kg(g)}</text>`);
  if (c.g) s += `<line x1="${L}" x2="${W}" y1="${y(c.g)}" y2="${y(c.g)}" stroke="var(--mute)" stroke-dasharray="3 3" opacity=".7"/>`;
  if (c.l) {
    const x = i => L + 2 + (W - L - 7) * i / (n - 1), pts = ys.map((v, i) => `${x(i).toFixed(1)},${y(v).toFixed(1)}`).join(' ');
    s += `<polyline points="${pts}" fill="none" stroke="var(--accent)" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"/>`;
    (c.pr || []).forEach(i => s += `<circle cx="${x(i)}" cy="${y(ys[i])}" r="${axis ? 4 : 3}" fill="var(--amber)" stroke="var(--bg)" stroke-width="1.5"/>`);
    if (!c.pr) s += `<circle cx="${x(n - 1)}" cy="${y(ys[n - 1])}" r="3.5" fill="var(--accent)" stroke="var(--bg)" stroke-width="1.5"/>`;
  } else {
    const bw = W / n, t = Math.min(22, bw - 2);
    ys.forEach((v, i) => {
      const a = Math.min(y(v), y(0)), hh = Math.max(2, Math.abs(y(v) - y(0)));
      s += `<rect x="${(i * bw + (bw - t) / 2).toFixed(1)}" y="${a.toFixed(1)}" width="${t.toFixed(1)}" height="${hh.toFixed(1)}" rx="${Math.min(3, t / 3)}" fill="var(--${(c.g ? v > c.g * 1.05 : lo < 0 && v > 0) ? 'amber' : 'accent'})" opacity="${i == n - 1 || lo < 0 || c.g ? 1 : .5}"/>`;
      if (B > 2) s += `<text x="${(i + .5) * bw}" y="${H - 1}" font-size="10" text-anchor="middle" fill="var(--mute)">${c.x[i]}</text>`;
    });
    if (lo < 0) s += `<line x1="0" x2="${W}" y1="${y(0)}" y2="${y(0)}" stroke="var(--mute)" opacity=".6"/>`;
  }
  return `<svg width="${W}" height="${H}" viewBox="0 0 ${W} ${H}" role="img" aria-label="${c.t}, ${c.p}">${s}</svg>`;
}
function stats(w, h, key) {
  const c = ST[key || S.stat], iw = PW(w) - (w == 1 ? 10 : 28), ih = PH(h) - (w == 1 ? 20 : 24);
  const recs = n => c.r.slice(0, n).map(([a, b, d]) => `<div class="wrow${h == 4 ? '' : ' r28'}"><span class="e">${a}</span><span>${b}</span>${w > 2 ? `<span class="m s" style="width:42px;text-align:right">${d}</span>` : ''}</div>`).join('');
  if (w == 1) {
    const top = `<span class="xs m">${c.s}</span>${num(c.v, c.v.length > 4 ? 17 : 21)}<span class="xs m">${c.u}</span>`;
    if (h == 1) return top + `<span class="s">${c.d}</span>`;
    const f = c.r ? c.r.slice(1, h + 1).map(r => [r[0].split(' ').pop(), r[1]]) : [...c.f, ...c.more].slice(0, h == 2 ? 0 : h == 3 ? 3 : 5);
    return top + `<span class="s">${c.d}</span>` + (c.r ? '' : gap + plot(c, iw, h == 2 ? 62 : 74)) + gap + f.map(([k, v]) => `<div class="s">${v}<div class="xs m">${k}</div></div>`).join(gap);
  }
  const val = s => `<div class="wr" style="align-items:baseline">${num(c.v, s, c.u)}${w > 2 || h == 1 && (c.v + c.u + c.d).length < 10 ? `<span class="s e">${c.d}</span>` : ''}</div>`;
  const name = `<div class="wr b s"><span class="m e">${c.t}</span>${w > 2 ? `<span class="m">${c.p}</span>` : ''}</div>`;
  if (h == 1) {
    if (w == 2) return name + val(c.v.length > 4 ? 21 : 25) + gap + (c.r ? `<span class="s m">${c.p}</span>` : plot(c, iw, 18));
    if (c.r) return name + gap + `<div class="wr b">${val(30)}</div>` + gap;
    return name + `<div class="wr b wf" style="align-items:flex-end"><div>${num(c.v, 27)}<span class="s m">${c.u}</span><span class="s"> ${c.d}</span></div>${plot(c, iw - 88, ih - 24)}</div>`;
  }
  const big = w == 2 ? (c.v.length > 4 ? 26 : 34) : 42, head = name + val(big) + (w == 2 ? `<span class="s e">${c.d} <span class="m">· ${c.p}</span></span>` : '');
  if (c.r) return head + `<div>${recs(spare(h, 15 + big + 24 + (w == 2 ? 22 : 0), h == 4 ? 36 : 28))}</div>`;
  const ex = w == 2 ? (h == 2 ? [] : h == 3 ? c.f : [...c.f, ...c.more]) : c.f;
  const fh = h == 2 ? 0 : w == 2 ? ex.length * 28 : 34 + (h == 4 ? 92 : 0);
  return head + plot(c, iw, ih - 15 - big - 18 - (w == 2 ? 23 : 0) - (fh ? fh + 18 : 0), true)
    + (fh ? gap + (w == 2 ? `<div>${factRows(ex)}</div>` : facts(c.f) + (h == 4 ? `<div>${factRows(c.more)}</div>` : '')) : '');
}

// ---------- 4 · Month heat map (today is Fri 18 Dec 2026) ----------
// o = on target, a = over, u = under, n = nothing logged; capital letter = with a workout
const DEC = 'OouOaoOoOuOoaOoOo' + 'u', NOV = 'oOoOuaoOoOoOnoUoOoaOoOoOouOoOa';
const CLS = { o: 'on', a: 'over', u: 'under', n: 'none' };
const cell = (k, now) => k == null ? '<div class="wcell out"></div>' : k == 'f' ? '<div class="wcell fut"></div>' : `<div class="wcell ${CLS[k.toLowerCase()]}${now ? ' now' : ''}">${k != k.toLowerCase() ? '<i></i>' : ''}</div>`;
const monthCells = (data, start, days) => [...Array(start).fill(null), ...Array.from({ length: days }, (_, i) => data[i] || 'f'), ...Array((42 - start - days) % 7).fill(null)];
const WEEK = [...DEC.slice(13), 'f', 'f']; // Mon 14 to Sun 20
const LEG = `<div class="wleg"><span><b style="background:var(--accent)"></b>On target</span><span><b style="background:var(--amber)"></b>Over</span><span><b style="background:var(--m1)"></b>Under</span><span><b style="background:var(--text);width:5px;height:5px;border-radius:50%"></b>Workout</span></div>`;
function heat(w, h) {
  const cnt = [...DEC].filter(k => k != k.toLowerCase()).length, wk = WEEK.filter(k => k != 'f' && k != k.toLowerCase()).length, on = [...DEC.toLowerCase()].filter(k => k == 'o').length;
  const L = 'MTWTFSS', wrap = x => `<button class="wc wf" style="align-self:stretch;gap:inherit;align-items:inherit" data-a="open:Month overview">${x}</button>`;
  if (w == 1) {
    if (h == 1) return wrap(`<span class="xs m">Week</span>${num(wk, 28)}<span class="xs m">workouts</span><div class="wcal" style="gap:1.5px;height:9px;align-self:stretch">${WEEK.map(k => cell(k.toLowerCase())).join('')}</div>`);
    const weeks = h == 2 ? [WEEK] : [[...DEC.slice(6, 13)], WEEK];
    return wrap((h > 2 ? `<div>${num(wk, 24)}<span class="xs m">workouts</span></div>` : '') + `<div class="wf" style="align-self:stretch;display:grid;grid-template-columns:10px repeat(${weeks.length},1fr);gap:3px;align-items:stretch">${[...L].map((l, i) => `<span class="xs m" style="align-self:center">${l}</span>${weeks.map((a, j) => cell(a[i], j == weeks.length - 1 && i == 4)).join('')}`).join('')}</div>` + (h == 4 ? `<div>${on}<div class="xs m">on target</div></div>` : ''));
  }
  const names = `<div class="wcal xs m" style="text-align:center;flex:none">${[...L].map(l => `<span>${l}</span>`).join('')}</div>`;
  if (h == 1) return wrap(`<div class="wr b s"><span class="m">This week</span><span>${wk}${w > 2 ? ' workouts' : ' <span class="m">of 4</span>'}</span></div>${names}<div class="wcal wf" style="gap:${w == 2 ? 2 : 4}px">${WEEK.map((k, i) => cell(k, i == 4)).join('')}</div>`);
  const cal = (c, max, avg, today) => { const rows = c.length / 7; return `<div class="wr wf" style="align-items:stretch;gap:10px;flex:30;max-height:${rows * max}px"><div class="wcal wf" style="grid-template-rows:repeat(${rows},1fr);gap:${w == 2 ? 2 : 3}px">${c.map((k, i) => cell(k, i == today)).join('')}</div>${avg ? `<div class="s" style="width:36px;display:grid;grid-template-rows:repeat(${rows},1fr);align-items:center;text-align:right">${avg.map(a => `<span class="${a == '–' ? 'm' : ''}">${a}</span>`).join('')}</div>` : ''}</div>`; };
  const head = `<div class="wr b"><div class="wr" style="align-items:baseline;gap:5px">${num(cnt, w == 2 ? 26 : 32)}<span class="m s">workouts</span></div>${w > 2 ? '<span class="m s">December</span>' : ''}</div>`;
  const nm = w == 4 ? `<div class="wr" style="gap:10px"><div class="wf">${names}</div><span class="xs m" style="width:36px;text-align:right">kcal</span></div>` : names;
  const st = [['On target', w == 2 ? `${on}/18` : `${on} of 18`], ['Protein', '146 g'], ['Weight', '−0.6 kg']];
  return wrap(head + nm + cal(monthCells(DEC, 1, 31), w == 2 ? 24 : 54, w == 4 && ['2,290', '2,340', '2,310', '–', '–'], 18)
    + (w == 2 && h == 4 ? `<span class="m s">November</span>${cal(monthCells(NOV, 6, 30), 18)}` : '')
    + (h > 2 ? gap + (w == 2 ? `<div>${factRows(st)}</div>` : LEG + facts(st)) : ''));
}

// ---------- 5 · Muscle balance ----------
const MS = { Chest: 12, Shoulders: 9, Triceps: 8, Biceps: 3, Forearms: 0, Abs: 3, Obliques: 2, Quads: 14, Hamstrings: 6, Glutes: 10, Calves: 0, Back: 11, Traps: 4, 'Lower back': 5 };
// Coral in four shades: the darker (on dark: brighter), the more sets. --s0 to --s3 in the CSS, no grey.
const shade = n => `var(--s${n == 0 ? 0 : n < 5 ? 1 : n < 10 ? 2 : 3})`;
const DELT = 'M33 37C25 37 21 43 21 52C25 52 30 49 33 44Z', ARM = 'M21 54C26 54 29 51 31 50C31 58 29 66 26 72C22 72 19 70 18 68C18 62 19 57 21 54Z', FORE = 'M17 71C20 73 23 74 26 74C25 84 21 94 17 101L12 99C12 89 14 78 17 71Z', CALF = 'M34 149C31 160 32 176 36 194L42 194C45 180 46 162 44 149C41 151 37 151 34 149Z';
const FRONT = [['Traps', 'M45 30L34 36L45 37Z'], ['Shoulders', DELT], ['Chest', 'M49 39L35 38C33 44 33 50 36 54C41 57 47 56 49 53Z'], ['Biceps', ARM], ['Forearms', FORE], ['Abs', 'M49 57L41 58C40 68 41 82 43 95L49 99Z'], ['Obliques', 'M39 57L35 57C36 66 36 76 34 86C36 91 39 94 41 95C39 82 38 68 39 57Z'], ['Quads', 'M33 90C29 104 29 124 34 143C38 147 43 146 45 143C48 128 49 114 48 102C43 99 37 96 33 90Z'], ['Calves', CALF]];
const BACK = [['Traps', 'M49 29L45 30L34 36L42 46L49 60Z'], ['Shoulders', DELT], ['Back', 'M41 47L34 42C33 52 35 66 38 78L49 84L49 62Z'], ['Triceps', ARM], ['Forearms', FORE], ['Lower back', 'M38 80L49 86L49 97L36 92Z'], ['Glutes', 'M35 94L49 99L49 116C43 121 34 119 31 113C31 106 32 99 35 94Z'], ['Hamstrings', 'M31 117C36 122 43 122 48 119C48 130 46 138 44 145C40 147 36 146 34 144C31 135 30 126 31 117Z'], ['Calves', CALF]];
const body = (parts, H) => { const half = parts.map(([n, d]) => `<path d="${d}" fill="${shade(MS[n])}"><title>${n}: ${MS[n]} sets</title></path>`).join('') + '<ellipse cx="13" cy="106" rx="3.5" ry="5" fill="var(--s0)"/><ellipse cx="38" cy="200" rx="5" ry="4" fill="var(--s0)"/>'; return `<svg width="${(H * 84 / 202).toFixed(1)}" height="${H}" viewBox="8 4 84 202" role="img" aria-label="${parts === FRONT ? 'Front' : 'Back'} of the body"><ellipse cx="50" cy="16" rx="9" ry="11" fill="var(--s0)"/>${half}<g transform="matrix(-1 0 0 1 100 0)">${half}</g></svg>`; };
const LOW = Object.entries(MS).filter(([n]) => n != 'Forearms').sort((a, b) => a[1] - b[1]);
function muscle(w, h) {
  const wrap = x => `<button class="wc wf" style="align-self:stretch;gap:inherit;align-items:inherit" data-a="open:Exercises · Calves">${x}</button>`;
  const rows = n => `<div>${LOW.slice(0, n).map(([m, s]) => `<div class="wrow r28"><i class="wdot" style="background:${shade(s)}"></i><span class="e">${m}</span>${w > 2 && h > 2 && w != 4 ? `<div class="wbar" style="width:50px;background:var(--s0)"><i style="width:${s / .14}%;background:var(--s3)"></i></div>` : ''}<span class="m s">${s}</span></div>`).join('')}</div>`;
  const key = `<div class="wleg"><span>Sets</span>${[['0', 0], ['1–4', 1], ['5–9', 5], ['10+', 10]].map(([t, n]) => `<span><b style="background:${shade(n)}"></b>${t}</span>`).join('')}</div>`;
  if (w == 1) {
    if (h == 1) return wrap(body(BACK, 58) + `<span class="xs">Calves</span>`);
    if (h == 2) return wrap(gap + body(FRONT, 86) + body(BACK, 86) + gap);
    return wrap(body(FRONT, 104) + body(BACK, 104) + gap + `<span class="xs m">Least sets</span>` + LOW.slice(0, h == 3 ? 1 : 4).map(([m, s]) => `<div class="s">${m}<div class="xs m">${s}</div></div>`).join(''));
  }
  const least = `<div class="wc wf" style="gap:2px"><span class="m s">${w == 2 ? 'Least' : 'Least trained'}</span><span class="e" style="font-size:${w == 2 ? 14 : 19}px">Calves</span><span class="m s">0 sets</span></div>`;
  if (h == 1) return wrap(`<div class="wr wf" style="gap:${w == 2 ? 12 : 14}px">${w > 2 ? body(FRONT, 78) : ''}${body(BACK, 78)}${w == 4 ? `<div class="wf">${rows(2)}<div class="xs m" style="margin-top:4px">Least sets, 7 days</div></div>` : least}</div>`);
  const head = `<div class="wr b s"><span class="m">${w == 2 ? 'Last 7 days' : 'Muscles, last 7 days'}</span></div>`;
  if (w == 4) { const H = h == 2 ? 142 : 168; return wrap(head + `<div class="wr wf" style="gap:${h == 2 ? 14 : 10}px;justify-content:${h == 2 ? 'flex-start' : 'space-evenly'}">${body(FRONT, h == 2 ? H : h == 3 ? 168 : 236)}${body(BACK, h == 2 ? H : h == 3 ? 168 : 236)}${h == 2 ? `<div class="wf">${rows(5)}</div>` : ''}</div>` + (h > 2 ? rows(h == 3 ? 2 : 4) : '') + key); }
  const H = w == 2 ? 112 : h == 2 ? 142 : h == 3 ? 166 : 196;
  return wrap(head + (w == 2 && h == 2 ? gap : '') + `<div class="wr" style="justify-content:space-evenly;gap:4px;flex:none">${body(FRONT, H)}${body(BACK, H)}</div>` + gap
    + (h == 2 ? (w == 2 ? '<span class="e s"><span class="m">Least:</span> Calves</span>' : key) : rows(w == 2 ? (h == 3 ? 5 : 9) : h == 3 ? 3 : 6) + (w > 2 ? key : '')));
}

// ---------- page ----------
const W = { food, workout, stats, heat, muscle };
const INFO = [
  ['food', '1 · Food', 'Logs a Saved item to the picked meal with one tap, with Undo. ＋ opens the entry form for that meal, since Android widgets can’t hold text fields. The microphone is in every size except 1×1 and opens Ask AI already listening; the star opens it for text or a photo. Both are hidden while AI is off.'],
  ['workout', '2 · Workout', 'Start, log every set, finish, skip or move, all from the home screen. Skip and Move need 2×2 or 3×1; weight and reps can be changed from 2×2 and 4×1, smaller sizes log the prefilled values.', [['today', 'Due today'], ['missed', 'Missed'], ['skip', 'Skip?'], ['move', 'Move'], ['run', 'Running'], ['done', 'Finished'], ['rest', 'Rest day']]],
  ['stats', '3 · Statistics', 'Each one shows what you pick when you place it, so you can have several. Amber dots on a curve are records, amber columns are over target, the dashed line is the target.', Object.entries(ST).map(([k, v]) => [k, v.opt])],
  ['heat', '4 · Month', 'Your days at a glance: on target, over or under, with a dot for each workout. One row always means one week.'],
  ['muscle', '5 · Muscle balance', 'Sets per muscle in the last 7 days. Coral in four shades: the stronger, the more sets. The palest shade means none.'],
];
const box = (k, w, h, arg, slot) => `<div class="w ${w == 1 ? 'n' : ''}" data-k="${k}" data-w="${w}" data-h="${h}" data-arg="${arg || ''}" style="width:${PW(w)}px;height:${PH(h)}px;${slot ? `grid-column:span ${w};grid-row:span ${h}` : ''}"></div>`;
// Sizes the user dropped.
const SLIM = ['1x2', '1x3', '1x4', '2x3', '2x4'];
const DROPPED = { food: SLIM, workout: SLIM, stats: SLIM, heat: SLIM, muscle: ['1x1', '1x2', '1x3', '1x4', '2x1', '2x4'] };
const matrix = k => { let s = ''; for (let h = 1; h < 5; h++) for (let w = 1; w < 5; w++) if (!(DROPPED[k] || []).includes(w + 'x' + h)) s += `<div style="grid-area:${h}/${w}"><div class="wsize">${w}×${h}</div>${box(k, w, h)}</div>`; return `<div class="wgrid">${s}</div>`; };
const themes = f => `<div class="wthemes">${['light', 'dark'].map(t => `<div class="wpane" data-theme="${t}">${f()}</div>`).join('')}</div>`;
const phone = a => `<div class="wphone"><div class="wstat"><span>12:40</span><span>86%</span></div><div class="wslots">${a.map(x => box(x[0], x[1], x[2], x[3], true)).join('')}</div></div>`;
document.getElementById('main').innerHTML = `<section id="home"><div class="whead"><h2>On the home screen</h2><p>Two example pages. The widgets are live here too: press Start, log a set or add a saved meal.</p></div>${themes(() => `<div class="wphones">${phone([['food', 4, 2], ['workout', 2, 2], ['muscle', 2, 2], ['stats', 4, 1, 'bench']])}${phone([['workout', 4, 2], ['stats', 2, 2, 'weight'], ['stats', 2, 2, 'kcal'], ['heat', 4, 1]])}</div>`)}</section>`
  + INFO.map(([k, t, p, o]) => `<section id="${k}"><div class="whead"><h2>${t}</h2><p>${p}</p>${o ? `<div class="wopts" data-for="${k}">${o.map(([v, l]) => `<button data-v="${v}">${l}</button>`).join('')}</div>` : ''}</div>${themes(() => matrix(k))}</section>`).join('');

function render() {
  document.querySelectorAll('.w').forEach(e => e.innerHTML = W[e.dataset.k](+e.dataset.w, +e.dataset.h, e.dataset.arg));
  document.querySelectorAll('.wopts button').forEach(b => { const on = (b.parentNode.dataset.for == 'stats' ? S.stat : S.wo) == b.dataset.v; b.classList.toggle('on', on); b.setAttribute('aria-pressed', on); });
}
let timer;
const toast = t => { const e = document.getElementById('toast'); e.textContent = t; e.classList.add('on'); clearTimeout(timer); timer = setTimeout(() => e.classList.remove('on'), 2200); };
const prefill = () => { const e = EX[S.ex]; S.kgv = e[3]; S.reps = e[2]; };
const fresh = () => { Object.assign(S, { ex: 0, done: [0, 0, 0, 0, 0], vol: 0, hist: [] }); prefill(); };
const A = {
  open: x => toast('Opens the app: ' + x),
  meal: i => S.meal = +i,
  log: i => { const [n, k, p] = SAVED[i]; S.meals[S.meal] += k; S.prot += p; S.undo = { i: +i, m: S.meal, k, p }; toast(`${n} logged to ${MEALS[S.meal]}`); },
  undo: () => { const u = S.undo; S.meals[u.m] -= u.k; S.prot -= u.p; S.undo = null; },
  start: () => { fresh(); S.wo = 'run'; S.from = null; },
  ask: x => { S.from = S.wo; S.wo = x; },
  back: () => { S.wo = S.from || 'today'; S.from = null; },
  skipyes: () => { S.wo = 'rest'; S.from = null; toast('Lower B skipped'); },
  moved: d => { S.wo = d == 'today' ? 'today' : 'rest'; S.from = null; toast('Lower B moved to ' + d); },
  kg: d => S.kgv = Math.max(0, S.kgv + 2.5 * d), reps: d => S.reps = Math.max(1, S.reps + +d),
  set: () => { (S.hist = S.hist || []).push([S.ex, S.kgv, S.reps]); S.done[S.ex]++; S.vol += S.kgv * S.reps; if (S.done[S.ex] >= EX[S.ex][1]) { if (S.ex == EX.length - 1) S.wo = 'done'; else { S.ex++; prefill(); } } },
  unset: () => { const l = (S.hist || []).pop(); if (!l) return toast('Nothing to undo'); [S.ex, S.kgv, S.reps] = l; S.done[S.ex]--; S.vol -= S.kgv * S.reps; },
  finish: () => S.wo = 'done',
};
document.addEventListener('click', e => {
  const o = e.target.closest('.wopts button');
  if (o) { if (o.parentNode.dataset.for == 'stats') S.stat = o.dataset.v; else { S.from = null; S.wo = o.dataset.v; if (S.wo == 'done') Object.assign(S, { done: EX.map(x => x[1]), vol: 12540 }); if (S.wo == 'run') { fresh(); A.set(); } } return render(); }
  const b = e.target.closest('[data-a]'); if (!b) return;
  const i = b.dataset.a.indexOf(':'), a = b.dataset.a; A[i < 0 ? a : a.slice(0, i)](i < 0 ? '' : a.slice(i + 1)); render();
});
document.querySelectorAll('#theme button').forEach(b => b.onclick = () => {
  document.querySelectorAll('.wpane').forEach(p => p.style.display = b.dataset.m == 'both' || p.dataset.theme == b.dataset.m ? '' : 'none');
  document.querySelectorAll('#theme button').forEach(x => x.classList.toggle('on', x == b));
});
render();
