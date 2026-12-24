// The headline does what it says: the BIG flies out of the word and into the kitten.
(() => {
  const box = document.getElementById("pour"), button = document.getElementById("pourbutton"), sky = box.querySelector(".lights");
  const calm = matchMedia("(prefers-reduced-motion: reduce)").matches;
  const middle = (e) => { const a = e.getBoundingClientRect(), b = box.getBoundingClientRect(); return [a.left + a.width / 2 - b.left, a.top + a.height / 2 - b.top]; };
  function pour() {
    const into = !box.classList.contains("poured");
    const big = middle(box.querySelector(".big")), cat = middle(box.querySelector(".cat .small"));
    const [from, to] = into ? [big, cat] : [cat, big];
    button.setAttribute("aria-pressed", into);
    button.querySelector("span").textContent = into ? "Give it back to the giant" : "Pour it into the kitten";
    const change = () => box.classList.toggle("poured", into);
    if (calm || !sky.animate) return change();
    for (let i = 0; i < 8; i++) {
      const light = document.createElement("i"); sky.append(light);
      const x = from[0] + (i - 3.5) * 14, top = Math.min(from[1], to[1]) - 60 - (i % 3) * 34;
      light.animate([{ transform: `translate(${x}px, ${from[1]}px) scale(.3)` }, { transform: `translate(${(x + to[0]) / 2}px, ${top}px) scale(1.1)`, offset: .5 }, { transform: `translate(${to[0]}px, ${to[1]}px) scale(.5)` }],
        { duration: 720, delay: i * 45, easing: "ease-in-out", fill: "both" }).onfinish = () => light.remove();
    }
    setTimeout(change, 520);
  }
  button.addEventListener("click", pour);
})();

// The vote. Every change goes into the page's database at once: answers/u_owner { picks, notes, updatedAt }.
(() => {
  const form = document.getElementById("form"), words = document.getElementById("words"), saved = document.getElementById("saved"), yarn = document.getElementById("yarn"), yours = document.getElementById("yours"), gap = document.getElementById("gap");
  const all = (name) => [...document.querySelectorAll(`input[name=${name}]`)], MANY = ["love", "home"];
  let before = {}; // what an earlier version of this page has stored; what this page does not ask stays in it untouched
  const touched = new Set(); // what was answered here before the old answers were back: only that wins over them
  let doc = null, chain = Promise.resolve(), later = 0, turn = 0;

  function read() {
    const one = (n) => (all(n).find((e) => e.checked) || {}).value, picks = { ...before.picks }; for (const n of ["game", "next", ...MANY]) if (all(n).length) delete picks[n];
    if (one("game")) picks.game = one("game");
    for (const n of MANY) { const some = all(n).filter((e) => e.checked).map((e) => e.value); if (some.length) picks[n] = some; }
    if (one("next")) picks.next = one("next");
    const notes = { ...before.notes }; delete notes.words; if (words.value.trim()) notes.words = words.value.trim();
    return { ...before, picks, notes, updatedAt: new Date().toISOString() };
  }
  // What one sends, in words, before one sends it. What is empty says so, and leads back to its question.
  const ASKS = ["game", "home", "love", "next"].map((n) => { const set = all(n)[0].closest("fieldset"); set.id = set.id || "ask_" + n; return [n, set, set.querySelector("legend").firstChild.textContent.trim()]; });
  function show() {
    yours.textContent = ""; let first = null;
    const row = (ask, put) => { const d = document.createElement("div"), t = document.createElement("dt"), a = document.createElement("dd"); t.textContent = ask; a.append(put); d.append(t, a); yours.append(d); };
    const back = (to, text) => { const a = document.createElement("a"); a.href = "#" + to; a.textContent = text; return a; };
    for (const [n, set, ask] of ASKS) { const some = all(n).filter((e) => e.checked).map((e) => e.nextElementSibling.nextElementSibling.textContent); if (!some.length && !first) first = [set.id, ask]; row(ask, some.length ? some.join(", ") : back(set.id, "Still empty")); }
    if (words.value.trim()) row("Your words", words.value.trim());
    gap.hidden = !first; if (first) { gap.href = "#" + first[0]; gap.textContent = "Still empty: " + first[1]; }
  }
  function thread() {
    show();
    const a = read(), n = Object.keys(a.picks).length + Object.keys(a.notes).length;
    yarn.style.width = `calc((100% - 180px) * ${[.02, .22, .42, .62, .81, 1][Math.min(n, 5)]})`;
  }
  function save() {
    thread();
    if (!doc) { saved.textContent = "Not saved yet."; return; }
    const mine = ++turn, data = read();
    saved.textContent = "Saving";
    chain = chain.then(() => doc.set(data)).then(() => { if (mine === turn) saved.textContent = "Saved."; }, () => { saved.textContent = "Not saved yet. Trying again."; clearTimeout(later); later = setTimeout(save, 3000); });
  }
  document.addEventListener("change", (e) => { if (e.target.form !== form) return; touched.add(e.target.name || "words"); clearTimeout(later); save(); });
  words.addEventListener("input", () => { touched.add("words"); clearTimeout(later); later = setTimeout(save, 400); });
  addEventListener("pagehide", () => { if (later) save(); });
  thread();

  const claude = window.claude;
  if (!claude || typeof claude.use !== "function") return;
  Promise.all([claude.use("db"), claude.use("user")]).then(async ([db, user]) => {
    if (!db) return;
    const id = user ? await user.id() : "u_owner", ref = db.doc("answers/" + id);
    const old = await ref.get();
    if (old && old.exists) {
      const d = old.data() || {}, p = d.picks || {}; before = d;
      for (const n of ["game", "next", ...MANY]) if (!touched.has(n)) all(n).forEach((e) => { e.checked = [].concat(p[n] || []).includes(e.value); });
      if (!touched.has("words")) words.value = (d.notes || {}).words || "";
      thread(); saved.textContent = "Saved.";
    }
    doc = ref;
    if (touched.size) save();
  }).catch(() => { saved.textContent = "Your answers could not be loaded. Please open the page again."; });
})();

// The blanket: touch a land, and it says its name and its feeling.
(() => {
  const all = [...document.querySelectorAll("#blanket polygon")], feel = document.getElementById("feel");
  const tell = (e) => { all.forEach((o) => o.classList.toggle("here", o === e)); feel.innerHTML = ""; const b = document.createElement("b"), s = document.createElement("span"); b.textContent = e.getAttribute("aria-label"); s.textContent = e.dataset.feel; feel.append(b, " ", s); };
  all.forEach((e) => { e.addEventListener("click", () => tell(e)); e.addEventListener("keydown", (k) => { if (k.key === "Enter" || k.key === " ") { k.preventDefault(); tell(e); e.focus(); } }); });
  if (all[4]) tell(all[4]);
})();

// The toys: a picture until somebody taps it. Then the toy itself, until it is out of sight: a finger that scrolls never sticks in it unasked.
const known = (box) => { let won = null; try { won = localStorage.getItem("webring.done"); } catch { /* a frame without storage */ } const again = box.dataset.seen; box.dataset.seen = 1; return again || won; };
document.querySelectorAll(".arena.play").forEach((box) => {
  const button = box.querySelector("button"); let frame = null;
  const seen = "IntersectionObserver" in window && new IntersectionObserver((all) => { if (frame && !all[all.length - 1].isIntersecting) { frame.remove(); frame = null; box.classList.remove("on"); button.querySelector("span").textContent = "Play"; } });
  if (seen) seen.observe(box);
  box.addEventListener("click", () => {
    if (frame) return;
    button.querySelector("span").textContent = "Coming";
    frame = document.createElement("iframe"); frame.title = box.dataset.title; frame.allow = "autoplay"; frame.src = box.dataset.src + (box.dataset.first && !known(box) ? box.dataset.first : "");
    const mine = frame, since = Date.now(), shows = () => { try { const w = mine.contentWindow, toy = w.webring || w.webnight; return toy && toy.G.mode && toy.G.mode !== "load" && !toy.G.opening; } catch { return Date.now() - since > 3000; } }; // the picture stays until the toy has something to show
    frame.addEventListener("load", () => { const look = () => { if (frame !== mine) return; if (!shows() && Date.now() - since < 15000) return setTimeout(look, 80); setTimeout(() => { if (frame === mine) { box.classList.add("on"); frame.focus(); } }, 120); }; look(); }); box.append(frame);
  });
  button.setAttribute("aria-label", "Play: " + box.dataset.title.replace(", to play", ""));
});

// The labels at the top: pictures above the place may still be loading while it scrolls there, so it looks twice whether it has arrived.
for (const link of document.querySelectorAll(".fresh a")) link.addEventListener("click", () => {
  const place = document.querySelector(link.getAttribute("href"));
  for (const wait of [900, 1700]) setTimeout(() => { if (Math.abs(place.getBoundingClientRect().top) > 4) place.scrollIntoView(); }, wait);
});
