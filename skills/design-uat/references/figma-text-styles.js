// Read-only. Run via use_figma (skillNames "figma-use"). Set FRAME_IDS first.
// Returns every visible text in each frame: "text|size|weight|#hex" (segments joined by " + ").
const FRAME_IDS = { /* name: 'node:id' */ };
const hex = c => '#' + [c.r, c.g, c.b].map(v => Math.round(v * 255).toString(16).padStart(2, '0')).join('');
const out = {};
for (const [k, id] of Object.entries(FRAME_IDS)) {
  const n = await figma.getNodeByIdAsync(id);
  if (!n) { out[k] = 'missing'; continue; }
  const rows = [];
  for (const t of n.findAllWithCriteria({ types: ['TEXT'] })) {
    let vis = t.visible, p = t.parent;
    while (vis && p && p !== n) { if (p.visible === false) vis = false; p = p.parent; }
    if (!vis) continue;
    const segs = t.getStyledTextSegments(['fontSize', 'fontName', 'fills']);
    rows.push(segs.map(s => {
      const f = s.fills && s.fills[0];
      return `${s.characters.slice(0, 40).replace(/\n/g, '/')}|${s.fontSize}|${s.fontName.style}|${f && f.type === 'SOLID' ? hex(f.color) : (f ? f.type : '')}`;
    }).join(' + '));
  }
  out[k] = rows;
}
return out;
