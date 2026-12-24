// "Live on a giant": three toys. Four bricks, the evening at the oven, the house in the house. Nothing here needs a server.
(() => {
  const INK = "#1F1836", GOLD = "#FFE14A", LIGHT = "#FFF9EA", COST = [0, 1, 3, 8];
  const calm = matchMedia("(prefers-reduced-motion: reduce)").matches;
  const clamp = (x, a = 0, b = 1) => Math.max(a, Math.min(b, x)), mix = (a, b, t) => a + (b - a) * t, ease = (t) => t * t * (3 - 2 * t);
  const $ = (id) => document.getElementById(id);
  const pic = (name) => { const i = new Image(); i.src = `img/${name}.webp`; return i; };

  // ---- sound: made here, no files, silent until somebody touches a toy
  let air = null, quiet = false;
  const wake = () => { try { air = air || new (window.AudioContext || window.webkitAudioContext)(); if (air.state === "suspended") air.resume(); } catch { air = null; } };
  function tone(f, len, { type = "sine", vol = .2, to = f, at = 0 } = {}) {
    if (!air || quiet) return;
    const t = air.currentTime + at, o = air.createOscillator(), v = air.createGain();
    o.type = type; o.frequency.setValueAtTime(f, t); o.frequency.exponentialRampToValueAtTime(Math.max(20, to), t + len);
    v.gain.setValueAtTime(.0001, t); v.gain.exponentialRampToValueAtTime(vol, t + .006); v.gain.exponentialRampToValueAtTime(.0001, t + len);
    o.connect(v).connect(air.destination); o.start(t); o.stop(t + len + .02);
  }
  const OCTAVE = [1047, 523, 262, 131];
  const knock = (n) => { tone(OCTAVE[n], .16 + n * .1, { vol: .3, to: OCTAVE[n] * .86 }); tone(OCTAVE[n] * 2.7, .05, { type: "triangle", vol: .1 }); if (n > 1) tone(96 - n * 12, .3 + n * .14, { vol: .38, to: 34 }); };
  const pop = (n) => tone(OCTAVE[n] * .75, .16, { type: "triangle", vol: .22, to: OCTAVE[n] * 1.5 });
  const laugh = (secs) => { for (let i = 0; i * .19 < secs; i++) tone(150 - (i % 5) * 9, .15, { type: "sawtooth", vol: .07, to: 92, at: i * .19 }), tone(75, .15, { vol: .22, to: 50, at: i * .19 }); };
  document.querySelectorAll(".hush").forEach((b) => b.addEventListener("click", () => {
    quiet = !quiet; document.querySelectorAll(".hush").forEach((e) => { e.setAttribute("aria-pressed", quiet); e.textContent = quiet ? "Sound is off" : "Sound is on"; });
  }));

  // ---- a canvas that only works while one sees it
  function stage(id, draw) {
    const c = $(id), g = c.getContext("2d"), s = { c, g, w: 1, h: 1, t: 0 };
    let on = false, last = 0, d = 1;
    const size = () => { const r = c.getBoundingClientRect(); d = Math.min(devicePixelRatio || 1, 2); s.w = r.width || 1; s.h = r.height || 1; c.width = Math.round(s.w * d); c.height = Math.round(s.h * d); };
    const loop = (now) => {
      if (!on) return;
      const dt = Math.min(.05, last ? (now - last) / 1000 : .016); last = now; s.t += dt;
      g.setTransform(d, 0, 0, d, 0, 0); g.lineJoin = g.lineCap = "round"; draw(s, g, s.w, s.h, dt);
      requestAnimationFrame(loop);
    };
    size(); new ResizeObserver(size).observe(c);
    new IntersectionObserver(([e]) => { const was = on; on = e.isIntersecting; if (on && !was) { last = 0; requestAnimationFrame(loop); } }, { rootMargin: "80px" }).observe(c);
    s.at = (e) => { const r = c.getBoundingClientRect(); return [e.clientX - r.left, e.clientY - r.top]; };
    return s;
  }
  const shape = (g, pts, fill, line = 5) => { g.beginPath(); pts.forEach(([x, y], i) => i ? g.lineTo(x, y) : g.moveTo(x, y)); g.closePath(); if (fill) { g.fillStyle = fill; g.fill(); } if (line) { g.strokeStyle = INK; g.lineWidth = line; g.stroke(); } };
  const dot = (g, x, y, rx, ry, fill, line = 0) => { g.beginPath(); g.ellipse(x, y, Math.max(0, rx), Math.max(0, ry), 0, 0, 7); g.fillStyle = fill; g.fill(); if (line) { g.strokeStyle = INK; g.lineWidth = line; g.stroke(); } };
  const curve = (g, x, y, w, h, line, colour = INK) => { g.beginPath(); g.moveTo(x - w, y); g.quadraticCurveTo(x, y + h * 2, x + w, y); g.strokeStyle = colour; g.lineWidth = line; g.stroke(); };
  const bulb = (g, x, y, r, lit) => { if (lit) { dot(g, x, y, r * 1.75, r * 1.75, "rgba(255,225,74,.35)"); } dot(g, x, y, r, r, lit ? GOLD : "rgba(31,24,54,.28)", Math.max(2, r * .28)); };
  const cloud = (g, x, y, r) => { for (const [a, b, c] of [[-1, .1, .55], [-.35, -.2, .75], [.4, -.1, .65], [1, .15, .45]]) dot(g, x + a * r, y + b * r, c * r, c * r * .8, "#FFFFFF"); };
  /** Twelve or eight lamps on a string; says where each hangs. */
  function string(g, w, n, lit, top, sag) {
    const at = [...Array(n)].map((_, i) => { const f = (i + .5) / n, x = mix(w * .07, w * .93, f); return [x, top + sag * 4 * f * (1 - f) + 12]; });
    g.beginPath(); g.moveTo(-4, top - 4); g.quadraticCurveTo(w / 2, top + sag * 2 + 4, w + 4, top - 4); g.strokeStyle = INK; g.lineWidth = 3; g.stroke();
    const r = clamp(w / 90, 6.5, 11); at.forEach(([x, y], i) => bulb(g, x, y + r * .7, r, i < lit)); return at;
  }
  /** Lights on their way. */
  const flying = () => { const all = []; return {
    send(from, to, n, spread = 14) { for (let i = 0; i < n; i++) all.push({ from: [from[0] + (i - n / 2) * spread * .4, from[1]], to, t: -i * .045 }); },
    draw(g, dt) { for (let i = all.length - 1; i >= 0; i--) { const l = all[i]; l.t += dt / .42; if (l.t >= 1) { all.splice(i, 1); continue; } if (l.t < 0) continue; const e = ease(l.t); bulb(g, mix(l.from[0], l.to[0], e), mix(l.from[1], l.to[1], e) - Math.sin(e * Math.PI) * 46, 8, true); } } }; };

  // ================================================================ four bricks
  if ($("bricks")) (() => {
    const REAL = [2, 8, 26, 96], TIME = [.17, .34, .61, 1.18], TALL = [.19, .34, .6, 1], WIDE = [.78, .62, .54, .5], CLOTH = ["#F0418F", "#FFC62B", "#2F7BE0", "#E2483B"], DEEP = ["#B71F63", "#DB9100", "#1B53A6", "#A82A24"];
    const b = [0, 1, 0, 0].map((size, i) => ({ size, i, tall: TALL[size], wide: TALL[size] * WIDE[size], x: 0, v: 0, th: 0, awake: 0, no: 0, joy: 0, wait: 0, show: size }));
    const fly = flying(), say = $("bricksay"), pads = [...document.querySelectorAll("#pads button")];
    let run = null, want = null, next = null, touched = false, nose = 0, giant = { open: 0, laugh: 0, snort: 0, hop: 0 }, unit = 100, base = 300, lamps = [];
    const used = () => b.reduce((n, e) => n + COST[e.size], 0), free = () => 12 - used();
    const middle = (e) => [e.x + e.wide * unit / 2, base - e.tall * unit * .55];

    function refresh() {
      pads.forEach((p) => { const i = +p.dataset.b, n = +p.dataset.n; p.setAttribute("aria-pressed", b[i].size === n); p.classList.toggle("poor", COST[n] - COST[b[i].size] > free()); p.classList.toggle("asked", !!want && want.i === i && want.n === n); });
    }
    function become(i, n) {
      const e = b[i], d = COST[n] - COST[e.size];
      if (d > 0) fly.send(lamps[clamp(free() - 1, 0, 11)] || [100, 40], middle(e), d); else if (d < 0) fly.send(middle(e), lamps[clamp(free(), 0, 11)] || [100, 40], -d);
      e.size = n; e.wait = d > 0 ? .4 : 0; e.awake = 1.2; refresh();
      setTimeout(() => pop(n), d > 0 ? 400 : 0);
      say.textContent = `Brick ${i + 1} is as large as a ${["kitten", "horse", "house", "hill"][n]}. ${free()} lights are free.`;
    }
    function ask(i, n) { // a silhouette was touched
      wake(); touched = true;
      if (run) { next = [i, n]; if (run.phase !== "back") run.phase = "back"; return; }
      if (b[i].size === n) { want = null; b[i].awake = .8; return refresh(); }
      if (COST[n] - COST[b[i].size] > free()) { want = { i, n, t: 9 }; tone(660, .1, { vol: .12, to: 720 }); say.textContent = "Not enough free light. The others hold up a hand."; return refresh(); }
      want = null; become(i, n);
    }
    function grant() { if (want && COST[want.n] - COST[b[want.i].size] <= free()) { const { i, n } = want; want = null; setTimeout(() => { if (!run) become(i, n); }, 330); } refresh(); }

    /** Would the right face of a brick that leans by th cut into its neighbour? */
    function hits(e, th) {
      const o = b[e.i + 1]; if (!o) return false;
      const h = e.tall * unit, hh = o.tall * unit, ww = o.wide * unit, hinge = o.x + ww - (e.x + e.wide * unit), s = Math.sin(o.th), c = Math.cos(o.th);
      const low = [hinge - ww * c, ww * s], top = [hinge - ww * c + hh * s, ww * s + hh * c], tip = [h * Math.sin(th), h * Math.cos(th)];
      const side = (p, q, r) => (q[0] - p[0]) * (r[1] - p[1]) - (q[1] - p[1]) * (r[0] - p[0]);
      const cross = (p, q) => side([0, 0], tip, p) * side([0, 0], tip, q) < 0 && side(p, q, [0, 0]) * side(p, q, tip) < 0;
      const right = [hinge + hh * s, hh * c];
      return cross(low, top) || cross(top, right);
    }
    const lean = (e, most) => { let th = 0; while (th < most && !hits(e, th + .02)) th += .02; return Math.min(th, most); };

    function tickle(i, finger = 1) {
      wake(); touched = true;
      if (run) return;
      const e = b[i]; e.awake = 1.5;
      if (e.size > finger) { e.no = 1; tone(1500, .09, { type: "triangle", vol: .16, to: 1400 }); say.textContent = "Too heavy for a finger."; return; }
      const items = []; let t = 0, n = i, end = "small";
      for (;;) {
        const f = b[n], o = b[n + 1]; items.push({ i: n, at: t, T: TIME[f.size], rung: false });
        if (f.size === 3) { end = "hill"; t += .75; break; }
        t += TIME[f.size];
        if (!o) { t += TIME[f.size] * .9; break; }
        if (REAL[o.size] > REAL[f.size] * 4) { end = "heavy"; items.push({ i: n + 1, at: t, heavy: true, rung: false }); break; }
        n++;
      }
      b.forEach((o) => { o.th = 0; }); items.forEach((it) => { if (!it.heavy) it.first = Math.max(.1, lean(b[it.i], 1.5)); });
      run = { phase: "go", t: 0, items, end, stop: t, rest: 0, zip: 99 };
      tone(1900, .06, { type: "triangle", vol: .12 });
    }
    function angles() {
      b.forEach((e) => { e.th = 0; e.aim = 0; });
      for (const it of run.items) { if (it.heavy) continue; const k = Math.max(0, (run.t - it.at) / it.T); b[it.i].aim = Math.min(it.first * k * k, 1.55, b[it.i].size === 3 ? .42 : 9); }
      for (let i = 3; i >= 0; i--) if (b[i].aim) b[i].th = lean(b[i], b[i].aim);
    }
    function step(dt) {
      if (!run) return;
      if (run.phase === "go") {
        run.t += dt; angles();
        for (const it of run.items) {
          const e = b[it.i];
          if (it.heavy) { if (!it.rung && run.t >= it.at) { it.rung = true; e.no = 1; e.awake = 2.2; tone(1500, .12, { type: "triangle", vol: .2, to: 1380 }); say.textContent = "Tink. Too heavy."; pads[(e.i) * 4 + b[e.i - 1].size + 1].classList.add("blink"); setTimeout(() => pads.forEach((p) => p.classList.remove("blink")), 1900); } continue; }
          if (run.t > it.at) e.joy = 1;
          if (!it.rung && run.t >= it.at + (e.size === 3 ? .55 : it.T)) { it.rung = true; knock(e.size); if (e.size > 1) giant.hop = e.size === 3 ? 1 : .4; }
        }
        if (run.t > run.stop + .35 || (run.end === "heavy" && run.t > run.stop)) {
          run.phase = "hold"; run.rest = run.end === "hill" ? 3 : run.end === "heavy" ? 1.2 : 1.5;
          if (run.end === "hill") { giant.laugh = 3; laugh(2.7); say.textContent = "The giant laughs."; } else if (run.end === "small") { giant.snort = 1; tone(120, .3, { type: "sawtooth", vol: .06, to: 60 }); say.textContent = "Somebody below snorts."; }
        }
      } else if (run.phase === "hold") { run.rest -= dt; angles(); if (run.rest <= 0) { run.phase = "back"; } }
      else {
        const was = run.t; run.t = Math.max(0, run.t - dt * 4); angles();
        for (const it of run.items) if (!it.heavy && was > it.at + it.T && run.t <= it.at + it.T) tone(OCTAVE[b[it.i].size] * 1.2, .1, { type: "triangle", vol: .12, to: OCTAVE[b[it.i].size] * 2 });
        if (run.t <= 0) { run = null; b.forEach((e) => { e.th = 0; e.joy = 0; }); if (next) { const [i, n] = next; next = null; ask(i, n); } }
      }
    }
    const pull = (e, key, to, dt, k = 170, d = 15) => { const v = "v" + key; e[v] = (e[v] || 0) + ((to - e[key]) * k - (e[v] || 0) * d) * dt; e[key] += e[v] * dt; };

    function face(g, e, w, h, t, i) {
      const r = clamp(w * .1, 2.4, 13), y = -h * .66, awake = e.awake > 0, small = !run && !awake && i > 0 && e.size <= b[i - 1].size && e.size < 3;
      const lx = -w * .5 - w * .2, rx = -w * .5 + w * .2, thick = Math.max(2, r * .42);
      if (run && e.joy) { for (const x of [lx, rx]) curve(g, x, y + r * .5, r, -r * .8, thick); dot(g, -w / 2, y + r * 2.6, r * 1.1, r * 1.3, INK); dot(g, -w / 2, y + r * 3.1, r * .7, r * .6, "#FF7FB0"); }
      else if (awake || small) {
        const lookx = small ? .35 : 0, looky = small ? -.45 : 0;
        for (const x of [lx, rx]) { dot(g, x, y, r * 1.25, r * 1.4, "#FFF", thick * .7); dot(g, x + r * lookx, y + r * looky, r * .72, r * .85, INK); dot(g, x + r * lookx + r * .25, y + r * looky - r * .3, r * .25, r * .25, "#FFF"); }
        if (e.no > 0) dot(g, -w / 2, y + r * 2.8, r * .6, r * .75, INK); else curve(g, -w / 2, y + r * 2.6, r * .8, small ? -r * .3 : r * .5, thick);
      } else { for (const x of [lx, rx]) curve(g, x, y, r * 1.15, r * .6, thick); curve(g, -w / 2, y + r * 2.5, r * .6, r * .4, thick); }
      for (const x of [lx - r * 1.3, rx + r * 1.3]) dot(g, x, y + r * 1.9, r * .75, r * .5, "rgba(255,255,255,.4)");
      if (i === 0 && !run) { // the only hint on this toy: a nose that cannot keep still
        const itch = nose < .9 ? Math.sin(nose * 34) * (1 - nose / .9) : 0, big = touched ? 1.5 : 2.1;
        dot(g, -w / 2 + itch * r * 1.1, y + r * 1.25, r * .75 * big, r * .6 * big, "#FFE14A", thick * .8);
      }
    }
    function ground(g, w, h, t, sew) { // he is the hill: ears, a face below the row, one paw
      const breath = calm ? 0 : Math.sin(t * .8) * 2, hop = giant.laugh > 0 && !calm ? Math.abs(Math.sin(t * 17)) * 7 : 0, y = base + breath - hop;
      const ear = clamp(w * .1, 40, 120);
      for (const [x, d] of [[w * .05, 1], [w * .95, -1]]) { shape(g, [[x - ear * .75, y + 60], [x - d * ear * .1, y - ear * .95], [x + ear * .75, y + 40]], "#2F9C35", 6); shape(g, [[x - ear * .35, y + 30], [x - d * ear * .08, y - ear * .5], [x + ear * .38, y + 24]], "#FF8ABA", 0); }
      g.beginPath(); g.moveTo(-20, h + 20); g.lineTo(-20, y + 26); g.quadraticCurveTo(w / 2, y - 26, w + 20, y + 26); g.lineTo(w + 20, h + 20); g.closePath();
      g.fillStyle = "#4DBB3C"; g.fill(); g.strokeStyle = INK; g.lineWidth = 6; g.stroke();
      g.save(); g.clip(); shape(g, [[-20, h], [-20, y + 60], [w * .18, y + 24], [w * .3, h + 20]], "#43AB37", 0); shape(g, [[w * .8, h + 20], [w * .72, y + 26], [w * .94, y + 10], [w + 20, y + 70], [w + 20, h]], "#5CCB48", 0); g.restore();
      sew(y);
      const f = clamp((h - y) / 190, .8, 1.5), cx = w / 2, cy = y + (h - y) * .42, gap = clamp(w * .2, 80, 210), eye = 30 * f, lol = giant.laugh > 0;
      for (const d of [-1, 1]) {
        const x = cx + d * gap;
        if (lol && giant.laugh < 2.5) curve(g, x, cy + eye * .4, eye * 1.1, -eye * .62, 8);
        else if ((d < 0 && giant.open > .02) || lol) { const o = lol ? 1 : giant.open; dot(g, x, cy, eye * 1.15, eye * 1.2 * o, "#FFF", 6); dot(g, x + eye * .12, cy - eye * .3 * o, eye * .55, eye * .66 * o, INK); dot(g, x + eye * .32, cy - eye * .55 * o, eye * .18, eye * .2 * o, "#FFF"); }
        else { curve(g, x, cy, eye * 1.2, eye * .42, 7); for (const k of [-.7, 0, .7]) { g.beginPath(); g.moveTo(x + k * eye * 1.1, cy + eye * (.36 - Math.abs(k) * .25)); g.lineTo(x + k * eye * 1.5, cy + eye * (.72 - Math.abs(k) * .3)); g.lineWidth = 5; g.strokeStyle = INK; g.stroke(); } }
        dot(g, x + d * eye * 1.5, cy + eye * 1.15, eye * .72, eye * .46, "#FF8ABA");
      }
      const sn = giant.snort > 0 ? Math.sin(giant.snort * 30) * 5 * giant.snort : 0, ny = cy + eye * .75 + sn;
      if (lol) { shape(g, [[cx - eye * 1.5, ny + eye * .9], [cx + eye * 1.5, ny + eye * .9], [cx + eye * .95, ny + eye * 2.1], [cx, ny + eye * 2.5], [cx - eye * .95, ny + eye * 2.1]], "#7A1238", 6); dot(g, cx, ny + eye * 2, eye * .6, eye * .34, "#FF7FB0"); }
      else { curve(g, cx - eye * .5, ny + eye * .95, eye * .5, eye * .24, 6); curve(g, cx + eye * .5, ny + eye * .95, eye * .5, eye * .24, 6); }
      shape(g, [[cx - eye * .85, ny - eye * .1], [cx - eye * .45, ny - eye * .52], [cx + eye * .45, ny - eye * .52], [cx + eye * .85, ny - eye * .1], [cx + eye * .35, ny + eye * .5], [cx - eye * .35, ny + eye * .5]], "#FF7FB0", 6);
      if (giant.snort > 0) for (const k of [0, 1, 2]) dot(g, cx + eye * (1.1 + k * .5 + (1 - giant.snort) * 1.6), ny + eye * .2 - k * 7, 8 - k * 2, 7 - k * 2, "rgba(255,255,255,.75)");
      return { y, hop, nose: [cx, ny, eye] };
    }
    const st = stage("bricks", (s, g, w, h, dt) => {
      nose = (nose + dt) % (touched ? 4.5 : 1.9); step(dt);
      giant.laugh = Math.max(0, giant.laugh - dt); giant.snort = Math.max(0, giant.snort - dt * 1.2); giant.hop = Math.max(0, giant.hop - dt * 2.4);
      giant.open += ((run && run.end === "hill" && run.t > run.stop - .3 && run.phase !== "back" ? 1 : giant.peek > 0 ? .8 : 0) - giant.open) * Math.min(1, dt * 9); giant.peek = Math.max(0, (giant.peek || 0) - dt);
      if (want && (want.t -= dt) < 0) { want = null; refresh(); }
      // where they stand: close enough that one can reach the next, and room for the last one to lie down
      b.forEach((e) => { e.wait -= dt; if (e.wait <= 0) e.show = e.size; });
      const reach = b.map((e) => TALL[e.show] * (e.i === 3 ? (e.show === 3 ? .5 : 1.02) : .46)), need = b.reduce((n, e, i) => n + TALL[e.show] * WIDE[e.show] + reach[i], 0);
      base = h * .565; const u = Math.min(base - 74, (w - 26) / need); unit += (u - unit) * Math.min(1, dt * 9); if (s.t < .1) unit = u;
      let x = (w - need * u) / 2;
      b.forEach((e, i) => {
        if (s.t < .1) e.x = x; else pull(e, "x", x, dt);
        pull(e, "tall", TALL[e.show], dt, 260, 14); pull(e, "wide", TALL[e.show] * WIDE[e.show], dt, 260, 14);
        x += TALL[e.show] * WIDE[e.show] * u + reach[i] * u; e.awake -= dt; e.no = Math.max(0, e.no - dt * 1.6);
      });
      g.fillStyle = "#63C6FF"; g.fillRect(0, 0, w, h); cloud(g, w * .24, h * .22, clamp(w * .05, 20, 54)); cloud(g, w * .72, h * .16, clamp(w * .065, 24, 70));
      lamps = string(g, w, 12, free(), 14, clamp(h * .03, 8, 24));
      let level = base; const foot = (e) => { const f = (e.x + e.wide * unit / 2 + 20) / (w + 40); return level + 26 - 104 * f * (1 - f); };
      // the threads say which patch belongs to which brick; they lie on the hill, below its face
      const land = ground(g, w, h, s.t, (y) => { level = y; b.forEach((e, i) => { const cx = e.x + e.wide * unit / 2, px = w * (i + .5) / 4, y0 = foot(e) + 4; g.beginPath(); g.moveTo(cx, y0); g.bezierCurveTo(cx, y0 + (h - y0) * .5, px, y0 + (h - y0) * .45, px, h); g.setLineDash([11, 8]); g.strokeStyle = CLOTH[i]; g.lineWidth = 4; g.stroke(); g.setLineDash([]); }); });
      const hill = run && run.items.find((it) => !it.heavy && b[it.i].size === 3);
      b.forEach((e, i) => {
        const W = e.wide * unit, H = e.tall * unit, hop = giant.laugh > 0 && !calm ? Math.abs(Math.sin(s.t * 13 + i * 1.3)) * (12 + 10 / (e.size + 1)) : !touched && !calm && i === 0 && nose < .34 ? Math.sin(nose / .34 * Math.PI) * 9 : giant.hop > 0 && !calm && !e.th ? Math.sin(giant.hop * Math.PI) * 10 : 0;
        const y = foot(e) - hop, shake = e.no > 0 ? Math.sin(e.no * 26) * e.no * 3.5 : 0;
        g.save(); g.translate(e.x + W + shake, y); g.rotate(e.th);
        const r = Math.min(W, H) * .2, line = clamp(H * .035, 3, 6);
        g.beginPath(); g.roundRect(-W, -H, W, H, r); g.fillStyle = CLOTH[i]; g.fill();
        g.save(); g.clip(); g.fillStyle = DEEP[i]; g.globalAlpha = .5; g.fillRect(-W * .16, -H, W, H); g.fillRect(-W, -H * .09, W, H); g.globalAlpha = 1; g.restore();
        g.beginPath(); g.roundRect(-W, -H, W, H, r); g.strokeStyle = INK; g.lineWidth = line; g.stroke();
        if (H > 50) { g.beginPath(); g.roundRect(-W + line * 1.7, -H + line * 1.7, W - line * 3.4, H - line * 3.4, r * .7); g.setLineDash([7, 6]); g.strokeStyle = LIGHT; g.lineWidth = 2.2; g.stroke(); g.setLineDash([]); }
        face(g, e, W, H, s.t, i);
        g.restore();
        if (want && want.i !== i && COST[e.size] > 0) { const wave = Math.sin(s.t * 9 + i) * 5, hx = e.x + W / 2 + wave, hy = y - H - 24; g.beginPath(); g.moveTo(e.x + W / 2, y - H); g.lineTo(hx, hy); g.strokeStyle = INK; g.lineWidth = 11; g.stroke(); g.strokeStyle = GOLD; g.lineWidth = 6; g.stroke(); bulb(g, hx, hy, 11, true); }
      });
      if (hill) { // the paw comes out of the slope and catches it
        const e = b[hill.i], up = ease(clamp((run.t - hill.at - .1) / .4)), th = e.th, X = e.x + e.wide * unit, Y = foot(e), k = e.tall * unit, hx = X + Math.sin(th) * k * .66 + k * .1, hy = mix(Y + 90, Y - Math.cos(th) * k * .6, up), px = X + k * .4;
        g.save(); g.beginPath(); g.rect(0, 0, w, Y + 14 + (px - X) * .06); g.clip();
        for (const [lw, col] of [[k * .2 + 11, INK], [k * .2, "#4DBB3C"]]) { g.beginPath(); g.moveTo(px, Y + 60); g.quadraticCurveTo(px + k * .06, mix(Y + 60, hy + k * .2, up), hx + k * .02, hy); g.strokeStyle = col; g.lineWidth = lw; g.stroke(); }
        dot(g, hx, hy, k * .15, k * .16, "#4DBB3C", 6); for (const [a, c] of [[-.12, -.12], [0, -.17], [.12, -.11]]) dot(g, hx + a * k, hy + c * k, k * .055, k * .06, "#FFF9EA", 5); dot(g, hx, hy + k * .02, k * .07, k * .055, "#FF8ABA");
        g.restore(); dot(g, px, Y + 14, k * .16 * up, 7 * up, "#2F7F2B");
      }
      fly.draw(g, dt);
      s.c.dataset.state = b.map((e) => e.size).join("") + " " + free() + " " + (run ? run.phase + " " + run.end : want ? "asks" : "still"); s.nose = land.nose;
    });
    const find = ([x, y]) => { if (y > base + 16) return -1; let best = -1, near = 1e9; b.forEach((e, i) => { const cx = e.x + e.wide * unit / 2, d = Math.max(0, Math.abs(x - cx) - Math.max(e.wide * unit / 2, 22)); if (d < near && y > base - Math.max(e.tall * unit, 44) - 34) { near = d; best = i; } }); return near < 14 ? best : -1; };
    st.c.addEventListener("pointermove", (e) => { st.c.style.cursor = find(st.at(e)) >= 0 ? "pointer" : ""; });
    st.c.addEventListener("click", (e) => {
      const p = st.at(e), i = find(p); wake();
      if (i < 0) { if (Math.hypot(p[0] - st.nose[0], p[1] - st.nose[1]) < st.nose[2] * 2.4 && !run) { giant.snort = 1; giant.peek = .9; tone(120, .3, { type: "sawtooth", vol: .06, to: 60 }); } return; }
      if (want && !run && i !== want.i && COST[b[i].size] > 0) { become(i, 0); return grant(); }
      tickle(i);
    });
    st.c.addEventListener("keydown", (e) => { if (e.key === "Enter" || e.key === " ") { e.preventDefault(); tickle(0); } });
    pads.forEach((p) => p.addEventListener("click", () => { const i = +p.dataset.b, n = +p.dataset.n; if (want && i !== want.i && COST[n] < COST[b[i].size] && !run) { become(i, n); return grant(); } ask(i, n); }));
    refresh();
  })();

  // ================================================================ the evening at the oven
  const face = (g, x, y, r, asleep) => { for (const d of [-1, 1]) { if (asleep) curve(g, x + d * r * 1.7, y, r, r * .5, r * .42); else { dot(g, x + d * r * 1.7, y, r, r * 1.15, "#FFF", r * .32); dot(g, x + d * r * 1.7 + r * .15, y - r * .1, r * .5, r * .62, INK); } dot(g, x + d * r * 3, y + r * 1.5, r * .8, r * .5, "#FF8ABA"); } curve(g, x, y + r * 1.4, r * .8, r * .6, r * .42); };
  /** The four works of the oven: x, y is the middle of the foot, s the height. */
  const WORKS = [
    (g, x, y, s) => { // a biscuit as fine as lace: one sees the sky through it
      const cy = y - s / 2, r = s * .44; for (let i = 0; i < 12; i++) dot(g, x + Math.cos(i * .5236) * r, cy + Math.sin(i * .5236) * r, s * .13, s * .13, "#E9A44C", s * .05);
      g.beginPath(); g.arc(x, cy, r, 0, 7); for (let i = 0; i < 6; i++) { const a = i * 1.047, q = r * .55; g.moveTo(x + Math.cos(a) * q + r * .2, cy + Math.sin(a) * q); g.arc(x + Math.cos(a) * q, cy + Math.sin(a) * q, r * .2, 0, 7, true); } g.moveTo(x + r * .16, cy); g.arc(x, cy, r * .16, 0, 7, true);
      g.fillStyle = "#F7C173"; g.fill("evenodd"); g.strokeStyle = INK; g.lineWidth = s * .035; g.stroke();
    },
    (g, x, y, s, t) => { // three buns on a tray
      for (const [d, k] of [[-1, 0], [1, 0], [0, 1]]) { const bx = x + d * s * .5, by = y - s * (.22 + k * .3), r = s * .36; shape(g, [[bx - r, by], [bx - r * .86, by - r * .7], [bx - r * .3, by - r * 1.15], [bx + r * .4, by - r * 1.1], [bx + r * .9, by - r * .62], [bx + r, by], [bx + r * .6, by + r * .3], [bx - r * .6, by + r * .3]], "#E8963A", s * .05); shape(g, [[bx - r * .6, by - r * .62], [bx - r * .2, by - r * .98], [bx + r * .34, by - r * .92], [bx + r * .1, by - r * .55]], "#F8C67A", 0); if (k) face(g, bx, by - r * .32, r * .15, false); }
      shape(g, [[x - s * 1.05, y - s * .16], [x + s * 1.05, y - s * .16], [x + s * .9, y], [x - s * .9, y]], "#7DB9E8", s * .05);
      for (const d of [-.5, 0, .5]) { g.beginPath(); for (let i = 0; i <= 8; i++) g[i ? "lineTo" : "moveTo"](x + d * s + Math.sin(i * .9 + t * 3 + d) * s * .05, y - s * (1.05 + i * .05)); g.strokeStyle = "rgba(255,255,255,.85)"; g.lineWidth = s * .05; g.stroke(); }
    },
    (g, x, y, s, t, jump) => { // five layers, and somebody jumps out
      const up = jump ? Math.abs(Math.sin(t * 2.6)) : 0, im = CATS[4];
      if (jump && im.naturalWidth) { const h = s * .36, w = h * im.naturalWidth / im.naturalHeight; g.drawImage(im, x - w / 2, y - s * .86 - h * (.45 + up * .7), w, h); }
      ["#FF8ABA", "#FFF3D3", "#6A3FB8", "#FFC62B", "#FF8ABA"].forEach((c, i) => { const w = s * (.52 - i * .075), y0 = y - i * s * .17; shape(g, [[x - w, y0], [x - w, y0 - s * .17], [x + w, y0 - s * .17], [x + w, y0]], c, s * .028); g.beginPath(); for (let k = 0; k <= 6; k++) { const px = x - w + (2 * w) * k / 6; g[k ? "quadraticCurveTo" : "moveTo"](...(k ? [px - w / 6, y0 - s * .06, px, y0 - s * .15] : [px, y0 - s * .15])); } g.strokeStyle = "#FFF9EA"; g.lineWidth = s * .03; g.stroke(); });
      face(g, x, y - s * .28, s * .038, false);
    },
    (g, x, y, s, t, live) => { // the cake one lives in
      const w = s * .52; shape(g, [[x - w, y], [x - w * .95, y - s * .52], [x + w * .95, y - s * .52], [x + w, y]], "#F3BE6E", s * .022); shape(g, [[x - w * .97, y - s * .2], [x + w * .97, y - s * .2], [x + w * .96, y - s * .28], [x - w * .96, y - s * .28]], "#FF8ABA", 0);
      g.beginPath(); g.moveTo(x - w * 1.12, y - s * .5); for (let i = 0; i < 7; i++) { const px = x - w * 1.12 + w * 2.24 * (i + 1) / 7; g.quadraticCurveTo(px - w * .16, y - s * (i % 2 ? .4 : .34), px, y - s * .5); } g.lineTo(x + w * .74, y - s * .76); g.lineTo(x + w * .2, y - s * .86); g.lineTo(x - w * .4, y - s * .84); g.lineTo(x - w * .82, y - s * .72); g.closePath(); g.fillStyle = "#FFF3F8"; g.fill(); g.strokeStyle = INK; g.lineWidth = s * .022; g.stroke();
      [["#F0418F", -.5, .66], ["#2F7BE0", .1, .76], ["#FFC62B", .55, .64], ["#5FC93F", -.15, .62]].forEach(([c, a, k], i) => { g.save(); g.translate(x + w * a, y - s * k); g.rotate(i); g.fillStyle = c; g.fillRect(-s * .03, -s * .009, s * .06, s * .018); g.restore(); });
      dot(g, x, y - s * .9, s * .075, s * .075, live ? "#FF4B4B" : "#E2283B", s * .02); if (live) dot(g, x, y - s * .9, s * .13, s * .13, "rgba(255,120,90,.25)"); g.beginPath(); g.moveTo(x, y - s * .97); g.quadraticCurveTo(x + s * .02, y - s * 1.04, x + s * .08, y - s * 1.05); g.strokeStyle = "#1C7A4C"; g.lineWidth = s * .02; g.stroke();
      g.beginPath(); g.roundRect(x - s * .1, y - s * .27, s * .2, s * .27, [s * .1, s * .1, 0, 0]); g.fillStyle = "#8A4A20"; g.fill(); g.strokeStyle = INK; g.lineWidth = s * .02; g.stroke(); dot(g, x + s * .055, y - s * .12, s * .015, s * .015, GOLD);
      for (const d of [-1, 1]) { g.beginPath(); g.roundRect(x + d * s * .3 - s * .075, y - s * .27, s * .15, s * .14, s * .02); g.fillStyle = live ? "#FFE98A" : "#BFE7FF"; g.fill(); g.lineWidth = s * .018; g.stroke(); g.beginPath(); g.moveTo(x + d * s * .3, y - s * .27); g.lineTo(x + d * s * .3, y - s * .13); g.stroke(); }
    },
  ];
  const CATS = ["cat_1_stand", "cat_2_stand", "cat_3_stand", "cat_4_stand", "hero_tinyterror", "cat_1_giggle"].map(pic);
  if ($("evening")) (() => {
    const range = $("who"), go = $("night"), say = $("tomorrow"), fly = flying(), F = [1 / 24, 1 / 12, 3 / 8, 1], CAT = [.13, .24, .39, .55];
    const TEXT = ["A biscuit as fine as lace, in twenty minutes", "Three warm buns, in forty minutes", "A party cake with somebody in it, in three hours", "A cake one can live in, in the morning"];
    let size = 0, tall = CAT[0], v = 0, phase = "evening", n = 0, grown = 0, gv = 0, lamps = [], wob = 0;
    const at = (w, h) => ({ y: h * .86, mx: w * .29, ox: w - clamp(w * .16, 62, 170), bx: w * clamp(.6 + 60 / w, .6, .74), by: h * .44, r: clamp(Math.min(w * .21, h * .2), 70, 150) });
    function set(k) {
      wake(); if (k === size && phase === "evening") return;
      if (phase !== "evening") return;
      const d = COST[k] - COST[size], p = at(st.w, st.h), me = [p.mx, p.y - tall * st.h * .6];
      if (d > 0) fly.send(lamps[clamp(8 - COST[size] - 1, 0, 7)] || me, me, d); else fly.send(me, lamps[clamp(8 - COST[k] - 1, 0, 7)] || me, -d);
      size = k; wob = 1; pop(k); range.value = k; range.setAttribute("aria-valuetext", ["kitten", "horse", "house", "hill"][k]); say.textContent = TEXT[k];
    }
    const sky = [[242, 141, 74], [29, 31, 92], [255, 190, 205]];
    const st = stage("evening", (s, g, w, h, dt) => {
      const p = at(w, h), k = Math.max(w, 1);
      if (phase === "night") { const was = n; n = Math.min(1, n + dt / (calm ? 1.2 : 3.4)); if (was < F[size] && n >= F[size]) { grown = .01; knock(size); tone(OCTAVE[size] * 1.5, .5, { vol: .14, at: .12 }); } if (n >= 1) { phase = "morning"; go.querySelector("span").textContent = "Another evening"; go.disabled = false; say.textContent = ["A biscuit. A shy one sits still for it.", "Three buns. A herd walks after the smell.", "A party cake. Tomorrow's visitors come now.", "A cake stands there. It has windows."][size]; tone(784, .3, { vol: .12 }); tone(1047, .5, { vol: .12, at: .16 }); } }
      const dark = phase === "night" ? ease(clamp(Math.min(n / .18, (1 - n) / .14))) : 0, dawn = phase === "morning" ? 1 : phase === "night" ? ease(clamp((n - .82) / .18)) : 0;
      const c = sky[0].map((a, i) => Math.round(mix(mix(a, sky[2][i], phase === "evening" ? 0 : dawn), sky[1][i], dark)));
      g.fillStyle = `rgb(${c})`; g.fillRect(0, 0, w, h);
      if (dark > .05) for (let i = 0; i < 34; i++) dot(g, (i * 173.7) % w, 60 + (i * 97.3) % (h * .5), 1.6 + (i % 3), 1.6 + (i % 3), `rgba(255,249,234,${dark * (.5 + .5 * Math.sin(s.t * 2 + i))})`);
      // the way from evening to morning, and how much of it the work needs
      const way = (f) => [mix(w * .08, w * .92, f), h * .11 - Math.sin(f * Math.PI) * h * .055 + 40];
      const path = (a, b, dash, col, lw) => { g.beginPath(); for (let i = 0; i <= 40; i++) g[i ? "lineTo" : "moveTo"](...way(mix(a, b, i / 40))); g.setLineDash(dash); g.strokeStyle = col; g.lineWidth = lw; g.stroke(); g.setLineDash([]); };
      path(0, 1, [3, 12], "rgba(255,249,234,.75)", 4); path(0, F[size], [], INK, 12); path(0, F[size], [], "#F0418F", 7);
      const sun = (x, y, r) => { for (let i = 0; i < 10; i++) { const a = i * .628 + s.t * .2; shape(g, [[x + Math.cos(a - .2) * r * 1.1, y + Math.sin(a - .2) * r * 1.1], [x + Math.cos(a) * r * 1.55, y + Math.sin(a) * r * 1.55], [x + Math.cos(a + .2) * r * 1.1, y + Math.sin(a + .2) * r * 1.1]], "#FF9A2B", 2.5); } dot(g, x, y, r, r, GOLD, 4); };
      const r = clamp(w * .022, 12, 22), here = way(phase === "evening" ? 0 : n); if (phase !== "evening" && phase !== "morning") { dot(g, ...here, r * 1.2, r * 1.2, "#FFF3D3", 4); dot(g, here[0] + r * .4, here[1] - r * .25, r * .3, r * .3, "#E3D3B0"); } else sun(...here, r); if (phase === "evening") { const m = way(1); sun(m[0], m[1], r * .7); const mo = way(.5); dot(g, ...mo, r * .7, r * .7, "#FFF3D3", 3); }
      dot(g, w * .2, h * 1.02, w * .5, h * .3, dark > .5 ? "#1E5B3A" : "#3E9C46"); dot(g, w * .85, h * 1.05, w * .5, h * .36, dark > .5 ? "#1A5034" : "#379140");
      g.fillStyle = dark > .5 ? "#2A7A3C" : "#5FC93F"; g.fillRect(0, p.y - 6, w, h); g.beginPath(); g.moveTo(-5, p.y - 6); g.lineTo(w + 5, p.y - 6); g.strokeStyle = INK; g.lineWidth = 5; g.stroke();
      const busy = phase === "evening" || (phase === "night" && n < F[size]), back = phase !== "evening" && n >= F[size] && size > 1;
      lamps = string(g, w, 8, 8 - (phase === "morning" && size < 2 ? 0 : COST[size]), 8, 8);
      // the oven
      const o = clamp(w * .15, 92, 190), ox = p.ox, oy = p.y + 10, hot = busy ? .6 + .4 * Math.sin(s.t * 7) : .2;
      shape(g, [[ox + o * .12, oy - o], [ox + o * .14, oy - o * 1.42], [ox + o * .38, oy - o * 1.42], [ox + o * .36, oy - o * .9]], "#B5481F", 5); if (busy) for (let i = 0; i < 3; i++) { const q = (s.t * .35 + i / 3) % 1; dot(g, ox + o * .26 + Math.sin(q * 6) * 8, oy - o * (1.5 + q * .5), 6 + q * 12, 5 + q * 10, `rgba(255,255,255,${.6 * (1 - q)})`); }
      shape(g, [[ox - o * .56, oy], [ox - o * .52, oy - o * .55], [ox - o * .3, oy - o * .92], [ox + o * .08, oy - o * 1.06], [ox + o * .4, oy - o * .86], [ox + o * .54, oy - o * .5], [ox + o * .56, oy]], "#E2683B", 5); shape(g, [[ox - o * .52, oy - o * .55], [ox - o * .3, oy - o * .92], [ox + o * .08, oy - o * 1.06], [ox - o * .1, oy - o * .7]], "#F58A58", 0);
      face(g, ox, oy - o * .68, o * .055, !busy); g.beginPath(); g.roundRect(ox - o * .3, oy - o * .42, o * .6, o * .42, [o * .24, o * .24, 0, 0]); g.fillStyle = `rgb(${Math.round(150 + hot * 105)},${Math.round(50 + hot * 110)},30)`; g.fill(); g.lineWidth = 5; g.stroke();
      // the thing that stands there afterwards
      if (grown > 0) { gv += ((1 - grown) * 120 - gv * 11) * dt; grown += gv * dt; const H = [.13, .15, .42, .56][size] * h * Math.max(.05, grown), x = size === 3 ? w * .56 : w * .52; if (size < 2) shape(g, [[x - 34, p.y + 14], [x - 28, p.y - 22], [x + 28, p.y - 22], [x + 34, p.y + 14]], "#A9683A", 5); const y = size < 2 ? p.y - 22 : p.y + 14; WORKS[size](g, x, y, H, s.t, true);
        if (back) { const im = CATS[5], ch = h * .13, cw = ch * im.naturalWidth / (im.naturalHeight || 1), cy = y - H * (size === 3 ? .8 : 1.02) - (size === 2 ? h * .1 : 0); if (im.naturalWidth && size === 3) { g.drawImage(im, x + H * .1, cy - ch, cw, ch); if (dark > .1) for (let i = 0; i < 3; i++) { const q = (s.t * .4 + i / 3) % 1; g.font = `900 ${14 + q * 16}px "Londrina Solid", sans-serif`; g.fillStyle = `rgba(255,249,234,${1 - q})`; g.fillText("z", x + H * .1 + cw * .8 + q * 26, cy - ch - q * 40); } } } }
      // Big Mama
      v += ((CAT[size] - tall) * 200 - v * 15) * dt; tall += v * dt; wob = Math.max(0, wob - dt * 2);
      const im = CATS[size]; if (im.naturalWidth && !(back && size === 3)) { const q = back ? CAT[0] : tall, H = q * h, me = back ? CATS[0] : im, W = H * me.naturalWidth / me.naturalHeight, b = busy && phase === "night" ? Math.abs(Math.sin(s.t * 6)) * 6 : 0, sq = 1 + Math.sin(s.t * 2.2) * .012 + wob * .05 * Math.sin(s.t * 30); g.save(); g.translate(clamp(p.mx, W / 2 + 6, w), p.y + 22 - b); g.scale(1 / sq, sq); g.drawImage(me, -W / 2, -H, W, H); g.restore(); s.cat = [clamp(p.mx, W / 2 + 6, w), p.y + 22 - H / 2, Math.max(W / 2, 30), Math.max(H / 2, 30)]; }
      // what she is thinking of
      if (phase === "evening") { const y = p.by + Math.sin(s.t * 1.3) * 4, big = p.r; const from = [Math.min(p.mx + tall * h * .3, p.bx - big * .7), Math.min(p.y - tall * h * .8, p.y - 60)]; for (const [f, q] of [[.18, 6], [.42, 10], [.66, 15]]) dot(g, mix(from[0], p.bx - big * .5, f), mix(from[1], y + big * .55, f), q, q, LIGHT, 4);
        g.beginPath(); for (let i = 0; i < 9; i++) { const a = i / 9 * 6.283; g.moveTo(p.bx + Math.cos(a) * big * .82 + big * .34, y + Math.sin(a) * big * .7); g.arc(p.bx + Math.cos(a) * big * .82, y + Math.sin(a) * big * .7, big * .34, 0, 7); } g.strokeStyle = INK; g.lineWidth = 10; g.stroke(); g.fillStyle = LIGHT; g.fill(); dot(g, p.bx, y, big * .95, big * .82, LIGHT);
        const q = [.75, .72, 1.02, 1.28][size] * big * (1 + wob * .12 * Math.sin(wob * 9)); WORKS[size](g, p.bx, y + big * [.4, .42, .62, .62][size], q, s.t, false); }
      if (dark > 0) { g.fillStyle = `rgba(20,18,60,${dark * .28})`; g.fillRect(0, 0, w, h); }
      fly.draw(g, dt); s.c.dataset.state = `${size} ${phase}`;
    });
    range.addEventListener("input", () => { if (phase === "morning") reset(); set(+range.value); });
    const reset = () => { phase = "evening"; n = 0; grown = 0; gv = 0; go.querySelector("span").textContent = "Good night"; range.disabled = false; say.textContent = TEXT[size]; };
    go.addEventListener("click", () => { wake(); if (phase === "morning") return reset(); if (phase !== "evening") return; phase = "night"; n = 0; go.disabled = true; range.disabled = true; say.textContent = "Good night."; tone(392, .5, { vol: .12 }); tone(262, .9, { vol: .12, at: .3 }); });
    const inside = (e) => { const [x, y] = st.at(e), c = st.cat; return c && phase === "evening" && Math.abs(x - c[0]) < c[2] && Math.abs(y - c[1]) < c[3]; };
    st.c.addEventListener("pointermove", (e) => { st.c.style.cursor = inside(e) ? "pointer" : ""; });
    st.c.addEventListener("click", (e) => { if (inside(e)) set((size + 1) % 4); });
    new MutationObserver(() => { if (st.c.dataset.state.endsWith("morning")) range.disabled = false; }).observe(st.c, { attributes: true, attributeFilter: ["data-state"] });
    say.textContent = TEXT[0]; range.value = 0;
  })();

  // ================================================================ a house in a house in a house in a house
  if ($("rooms")) (() => {
    // everything in the points of the cut-out: 1140 wide, 1074 high, foot at 1062
    const house = pic("house"), S = .088, MOUTH = [[440, 792], [796, 784], [779, 910], [754, 980], [694, 1032], [640, 1050], [594, 1046], [534, 1000], [484, 910]], M0 = [622, 868], C = [570, 640], FIX = C.map((c, i) => (M0[i] - S * c) / (1 - S)), LAST = 3.5;
    const WALL = [null, ["#FFB3D1", "#FF9CC3", "#B5481F"], ["#8CCBFF", "#74BCF7", "#6A3FB8"], ["#FFD766", "#FFCB42", "#C5302F"]];
    const go = $("goin"); let t = 0, to = 0, from = 0, k = 1, dur = 1, after = 0, mouse = [0, 0];
    const st = stage("rooms", (s, g, w, h, dt) => {
      if (k < 1) { k = Math.min(1, k + dt / dur); t = mix(from, to, ease(k)); } after = to === LAST && k >= 1 ? after + dt : 0;
      const u = Math.min(h * .78 / 1074, w * .94 / 1140);
      const level = (n) => {
        if (n > 3) { // the last window: somebody as small as you looks back
          g.fillStyle = "#12102E"; g.fillRect(-4000, -4000, 9000, 9000); const lid = (s.t % 3.4) < .16 ? .08 : 1, lx = clamp(mouse[0], -1, 1) * 26, ly = clamp(mouse[1], -1, 1) * 18;
          dot(g, 620, 890, 118, 92 * lid, "#FFF9EA", 12); if (lid === 1) { dot(g, 620 + lx, 890 + ly, 56, 64, "#F2A900", 8); dot(g, 620 + lx * 1.15, 890 + ly * 1.15, 26, 46, INK); dot(g, 640 + lx, 866 + ly, 13, 13, "#FFF"); } return;
        }
        const d = t - n, z = u * Math.pow(S, -d), px = FIX[0] + Math.pow(S, d) * (C[0] - FIX[0]), py = FIX[1] + Math.pow(S, d) * (C[1] - FIX[1]);
        g.save(); g.setTransform(g.base.a * z, 0, 0, g.base.a * z, g.base.a * (w / 2 - px * z), g.base.a * (h / 2 - py * z));
        if (n === 0) { g.fillStyle = "#63C6FF"; g.fillRect(-9000, -9000, 19000, 19000); cloud(g, -700, 80, 230); cloud(g, 1750, 250, 270); dot(g, -900, 1300, 1300, 560, "#43AB37"); dot(g, 2100, 1330, 1300, 620, "#3E9C46"); g.fillStyle = "#5FC93F"; g.fillRect(-9000, 1050, 19000, 9000); }
        else { const [a, c, f] = WALL[n]; g.fillStyle = a; g.fillRect(-4000, -4000, 9000, 9000); g.fillStyle = c; for (let i = -9; i < 14; i++) g.fillRect(i * 240, -3000, 120, 4040); g.fillStyle = f; g.fillRect(-4000, 1040, 9000, 5000); g.fillStyle = INK; g.fillRect(-4000, 1028, 9000, 14); dot(g, 570, 1190, 860, 110, "#FFF3D3", 10); dot(g, 570, 1190, 700, 80, a);
          for (const x of [-560, 1700]) { g.beginPath(); g.roundRect(x - 190, 240, 380, 420, [190, 190, 10, 10]); g.fillStyle = "#1D1F5C"; g.fill(); g.strokeStyle = INK; g.lineWidth = 26; g.stroke(); g.strokeStyle = "#FFF9EA"; g.lineWidth = 12; g.stroke(); g.beginPath(); g.moveTo(x, 240); g.lineTo(x, 660); g.moveTo(x - 190, 460); g.lineTo(x + 190, 460); g.stroke(); dot(g, x + 70, 360, 34, 34, "#FFF3D3"); } }
        dot(g, 620, 1068, 520, 40, "rgba(31,24,54,.22)"); if (house.naturalWidth) g.drawImage(house, 0, 0, 1140, 1074);
        const open = ease(clamp((d - .03) / .22)); if (open > 0) { g.beginPath(); MOUTH.forEach(([x, y], i) => { const X = 622 + (x - 622) * open, Y = 1000 + (y - 1000) * open; i ? g.lineTo(X, Y) : g.moveTo(X, Y); }); g.closePath(); g.save(); g.clip(); level(n + 1); g.restore(); g.beginPath(); MOUTH.forEach(([x, y], i) => { const X = 622 + (x - 622) * open, Y = 1000 + (y - 1000) * open; i ? g.lineTo(X, Y) : g.moveTo(X, Y); }); g.closePath(); g.strokeStyle = "#101C3A"; g.lineWidth = 16; g.stroke(); }
        g.restore();
      };
      g.base = g.getTransform(); level(Math.max(0, Math.min(3, Math.floor(t - .002))));
      // and above you it becomes dark
      const drop = ease(clamp((after - 1.5) / .9)); if (drop > 0) { const R = Math.max(w, 500) * .62, y = -R + drop * R * .62; dot(g, w / 2, y, R * 1.25, R, "#F2A93B", 8); const ew = clamp(w * .2, 80, 190), ey = y + R * .52, lid = (s.t % 4.1) < .16 ? .1 : 1; dot(g, w / 2, ey, ew, ew * .52 * lid, "#FFF9EA", 8); if (lid === 1) { dot(g, w / 2, ey + ew * .14, ew * .34, ew * .36, "#8A4DE0", 5); dot(g, w / 2, ey + ew * .18, ew * .15, ew * .27, INK); dot(g, w / 2 + ew * .13, ey, ew * .08, ew * .08, "#FFF"); } }
      s.c.dataset.state = `${t.toFixed(2)} ${drop > .9 ? "seen" : ""}`;
    });
    function press() {
      wake(); if (k < 1) return; from = t; k = 0;
      if (to === LAST) { to = 0; dur = calm ? .4 : 1.8; OCTAVE.forEach((f, i) => tone(f, .25, { type: "triangle", vol: .16, at: i * .16, to: f * .8 })); }
      else { to = Math.min(LAST, Math.round(to) + 1); if (to > 3) to = LAST; dur = calm ? .4 : 1.7; const i = clamp(Math.ceil(to) - 1, 0, 3); tone(OCTAVE[3 - i], .5, { vol: .28, to: OCTAVE[3 - i] * 1.12 }); tone(OCTAVE[3 - i] * 1.5, .4, { type: "triangle", vol: .1, at: .1 }); }
      go.querySelector("span").textContent = to === LAST ? "Out again" : to === 0 ? "Go in" : to === 3 ? "Look in" : "Go in again";
    }
    go.addEventListener("click", press); st.c.addEventListener("click", press);
    st.c.addEventListener("pointermove", (e) => { const p = st.at(e); mouse = [p[0] / st.w * 2 - 1, p[1] / st.h * 2 - 1]; });
  })();
})();
