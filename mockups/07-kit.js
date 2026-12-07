// 07 · Calm Timeline – shared kit: line chart helper + light/dark row cloning.
// Page scripts run before DOMContentLoaded, so content they build is cloned into the dark row.
function chart(el, o) {
  const W = 304, H = o.h || 150, P = 8, series = o.line || o.dots, n = series.length;
  const x = i => P + (W - 2 * P) * i / (n - 1), y = v => H - P - (H - 2 * P) * (v - o.min) / (o.max - o.min);
  const pts = a => a.map((v, i) => v == null ? '' : x(i).toFixed(1) + ',' + y(v).toFixed(1)).filter(Boolean).join(' ');
  let s = `<svg width="${W}" height="${H}" style="display:block;overflow:visible">`;
  (o.grid || []).forEach(g => s += `<line x1="0" x2="${W}" y1="${y(g)}" y2="${y(g)}" class="g"/><text x="0" y="${y(g) - 5}" class="gt">${g}</text>`);
  if (o.fill && o.line) s += `<polygon points="${x(0)},${H} ${pts(o.line)} ${x(n - 1)},${H}" class="f"/>`;
  if (o.line2) s += `<polyline points="${pts(o.line2)}" class="l2"/>`;
  if (o.dots) o.dots.forEach((v, i) => v != null && (s += `<circle cx="${x(i)}" cy="${y(v)}" r="2.2" class="d"/>`));
  if (o.line) s += `<polyline points="${pts(o.line)}" class="l"/>`;
  (o.pr || []).forEach(i => s += `<circle cx="${x(i)}" cy="${y(o.line[i])}" r="3" class="p"/>`);
  if (o.mark != null) { const a = o.line || o.dots; s += `<circle cx="${x(o.mark)}" cy="${y(a[o.mark])}" r="4.5" class="m"/>`; }
  el.innerHTML = s + '</svg>';
}
window.addEventListener('DOMContentLoaded', () => {
  const r = document.querySelector('.row'), dk = r.cloneNode(true);
  dk.dataset.theme = 'dark'; dk.querySelector('.rowlabel').textContent = 'Dark'; r.after(dk);
  document.querySelectorAll('.tg button').forEach(b => b.onclick = () => {
    document.querySelectorAll('.row').forEach(x => x.style.display = (b.dataset.m == 'both' || x.dataset.theme == b.dataset.m) ? 'flex' : 'none');
    document.querySelectorAll('.tg button').forEach(y => y.classList.toggle('on', y == b));
  });
});
