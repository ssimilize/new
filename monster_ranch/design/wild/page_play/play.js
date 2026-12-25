// The answers go into the page's database at once: answers/u_owner { picks, notes, updatedAt }.
(() => {
  const form = document.getElementById("form"), words = document.getElementById("words"), saved = document.getElementById("saved");
  const all = (name) => [...form.querySelectorAll(`input[name=${name}]`)];
  const names = [...new Set([...form.querySelectorAll("input")].map((e) => e.name))];
  const touched = new Set(); // answered here before the old answers were back: only that wins over them
  let doc = null, before = {}, chain = Promise.resolve(), later = 0, turn = 0;

  function read() {
    const picks = {};
    for (const n of names) {
      const some = all(n).filter((e) => e.checked).map((e) => e.value);
      if (some.length) picks[n] = all(n)[0].type === "radio" ? some[0] : some;
    }
    const notes = words.value.trim() ? { words: words.value.trim() } : {};
    return { ...before, picks, notes, updatedAt: new Date().toISOString() };
  }
  function save() {
    if (!doc) { saved.textContent = "Not saved yet."; return; }
    const mine = ++turn, data = read();
    saved.textContent = "Saving";
    chain = chain.then(() => doc.set(data)).then(() => { if (mine === turn) saved.textContent = "Saved."; }, () => {
      saved.textContent = "Not saved yet. Trying again."; clearTimeout(later); later = setTimeout(save, 3000);
    });
  }
  form.addEventListener("change", (e) => { touched.add(e.target.name || "words"); clearTimeout(later); save(); });
  words.addEventListener("input", () => { touched.add("words"); clearTimeout(later); later = setTimeout(save, 400); });

  const claude = window.claude;
  if (!claude || typeof claude.use !== "function") return;
  Promise.all([claude.use("db"), claude.use("user")]).then(async ([db, user]) => {
    if (!db) return;
    const ref = db.doc("answers/" + (user ? await user.id() : "u_owner")), old = await ref.get();
    if (old && old.exists) {
      const d = old.data() || {}, p = d.picks || {}; before = d;
      for (const n of names) if (!touched.has(n)) all(n).forEach((e) => { e.checked = [].concat(p[n] || []).includes(e.value); });
      if (!touched.has("words")) words.value = (d.notes || {}).words || "";
      saved.textContent = "Saved.";
    }
    doc = ref;
    if (touched.size) save();
  }).catch(() => { saved.textContent = "Your answers could not be loaded. Please open the page again."; });
})();
