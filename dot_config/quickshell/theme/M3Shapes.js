.pragma library

// Official Material 3 Expressive Cookie / Scallop analytical Bezier path generator
// (`r(theta) = R * (1 + amp * cos(lobes * theta))`, 4 cubic Hermite-to-Bezier segments per lobe).
function scallopPath(size, lobes, amp) {
    const s = Math.max(8, size || 40);
    const k = Math.max(4, lobes || 8);
    const a = (amp !== undefined) ? amp : 0.10;
    const cx = s / 2;
    const cy = s / 2;
    const R = (s / 2) / (1 + a);
    const segs = k * 4;
    const dth = (Math.PI * 2) / segs;

    function pt(th) {
        const r = R * (1 + a * Math.cos(k * th));
        const dr = -R * a * k * Math.sin(k * th);
        const c = Math.cos(th);
        const sn = Math.sin(th);
        return {
            x: cx + r * c,
            y: cy + r * sn,
            tx: dr * c - r * sn,
            ty: dr * sn + r * c
        };
    }

    const p0 = pt(0);
    let d = "M " + p0.x.toFixed(2) + "," + p0.y.toFixed(2);
    let prev = p0;
    const scale = dth / 3;
    for (let i = 1; i <= segs; i++) {
        const cur = (i === segs) ? p0 : pt(i * dth);
        const c1x = prev.x + prev.tx * scale;
        const c1y = prev.y + prev.ty * scale;
        const c2x = cur.x - cur.tx * scale;
        const c2y = cur.y - cur.ty * scale;
        d += " C " + c1x.toFixed(2) + "," + c1y.toFixed(2)
           + " " + c2x.toFixed(2) + "," + c2y.toFixed(2)
           + " " + cur.x.toFixed(2) + "," + cur.y.toFixed(2);
        prev = cur;
    }
    return d + " Z";
}
