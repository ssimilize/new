"""Do the systems of the open world fit together where they call each other? Reads code only, in a few seconds: run it before a commit.
    python tools/audit_calls.py [system]      sure faults, one a line (of this system: as caller or as called); exit code 1 when there are any
    python tools/audit_calls.py --review big  every door of `big` with each call of it, to judge by reading what a script cannot

It knows: doors of systems (GetSystem / ctx:Get), members of required modules, actions, events, topics, cues, replicated state,
Dependencies, and three keys of content (ways, baths, prizes). It does not know what comes back from a call, or a system that reaches a file as a parameter with another name.
A line that is meant so: write `-- audit: ok` at its end.
"""

import glob
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ALSO = {"Hero", "HeroStudio"}  # run in both games and talk to the new one

TOKEN = re.compile(
    r"(?P<c>--\[(?P<e>=*)\[.*?\](?P=e)\]|--[^\n]*)"
    r"|(?P<s>\[(?P<f>=*)\[.*?\](?P=f)\]|\"(?:\\.|[^\"\\\n])*\"|'(?:\\.|[^'\\\n])*'|`(?:\\.|[^`\\])*`)"
    r"|(?P<d>0[xXbB][0-9a-fA-F_]+|\d[\d_]*\.?\d*(?:[eE][+-]?\d+)?|\.\d+)"
    r"|(?P<n>[A-Za-z_]\w*)"
    r"|(?P<o>\.\.\.|\.\.=|\.\.|::|->|//=|//|[=~<>+\-*/%^]=|[^\s])",
    re.S,
)
KEY = set(
    "and break do else elseif end false for function if in local nil not or repeat return then true until while".split()
)
BEFORE = set("= ( , { [ + - * / % ^ .. == ~= <= >= < += -= *= /= ..= // return and or not in".split())
OPEN, SHUT = {"(": ")", "{": "}", "[": "]"}, {")", "}", "]"}


class Decl:
    def __init__(self, name, line):
        self.name, self.line, self.kinds, self.uses, self.open = name, line, [], [], False


class Use:
    __slots__ = ("file", "line", "how", "member", "args", "call", "write")

    def __init__(self, file, line, how, member, args, write):
        self.file, self.line, self.how, self.member = file, line, how, member
        self.args, self.call, self.write = args, args is not None, write


class File:
    def __init__(self, path, tree):
        self.path, self.tree = path, tree
        with open(os.path.join(ROOT, path), encoding="utf-8") as f:
            self.text = f.read()
        self.lines = self.text.split("\n")
        self.t, self.k, self.l = [], [], []
        line, last = 1, 0
        self.ok = set()
        for m in TOKEN.finditer(self.text):
            line += self.text.count("\n", last, m.start())
            last = m.start()
            if m.group("c"):
                if "audit: ok" in m.group("c"):
                    self.ok.add(line)
                continue
            kind = m.lastgroup if m.lastgroup in "sdno" else ("s" if m.group("s") else "o")
            self.t.append(m.group())
            self.k.append(kind)
            self.l.append(line)
        self.t += [""] * 6
        self.k += ["o"] * 6
        self.l += [line] * 6
        self.n = len(self.t) - 6
        self.pair()
        self.fields = {}  # a system kept under a field: shelf.Big
        self.field_uses = []  # (field, Use)
        self.direct = []  # (system, Use): ctx:Get("Big"):Size(...)
        self.got = []  # (system, line, function depth, optional check)
        self.funcs = {}  # name of a local function -> (params, token)
        self.tops = {}
        self.said = []  # (what, name, token of the opening bracket, line)
        self.stores = []  # (path, line, whole)

    def pair(self):
        """match[i]: the partner of a bracket, of function, do, if, repeat."""
        t, k = self.t, self.k
        self.match, self.ifx, self.inside = {}, set(), set()
        stack, free = [], set()
        for i in range(self.n):
            x = t[i]
            if k[i] == "s":
                continue
            if x == "=" and stack and stack[-1][0] == "{":
                self.inside.add(i)
            if x in OPEN:
                stack.append((x, i))
            elif x in SHUT:
                while stack and stack[-1][0] == "ifx":
                    stack.pop()
                if stack:
                    self.match[stack[-1][1]] = i
                    self.match[i] = stack.pop()[1]
            elif k[i] == "n" and x in KEY and (i == 0 or t[i - 1] not in (".", ":")):
                if x == "if":
                    p = t[i - 1] if i else ""
                    e = k[i - 1] != "s" and p in BEFORE
                    e = e or (p in ("then", "elseif") and stack and stack[-1][0] == "ifx") or (i - 1) in free
                    stack.append(("ifx" if e else "if", i))
                    if e:
                        self.ifx.add(i)
                elif x == "else" and stack and stack[-1][0] == "ifx":
                    stack.pop()
                    free.add(i)
                elif x in ("function", "do", "repeat"):
                    stack.append((x, i))
                elif x in ("end", "until"):
                    while stack and stack[-1][0] == "ifx":
                        stack.pop()
                    if stack:
                        self.match[stack[-1][1]] = i
                        self.match[i] = stack.pop()[1]

    def jump(self, i):
        """The token after i, over whatever opens at i."""
        if i in self.match and self.match[i] > i and self.k[i] != "s":
            return self.match[i] + 1
        return i + 1

    def split(self, a):
        """[(from, to)] of what stands between the commas inside the bracket at a."""
        z = self.match.get(a, self.n)
        parts, i, start = [], a + 1, a + 1
        while i < z:
            if self.t[i] in (",", ";") and self.k[i] == "o":
                parts.append((start, i))
                start = i + 1
            i = self.jump(i)
        if start < z:
            parts.append((start, z))
        return parts

    def table(self, a):
        """{ key: (from, to) } of the table literal at a, and whether that is all of it."""
        keys, whole = {}, True
        for i, j in self.split(a):
            if self.k[i] == "n" and self.t[i + 1] == "=":
                keys[self.t[i]] = (i + 2, j)
            elif self.t[i] == "[":
                if self.k[i + 1] == "s" and self.t[i + 2] == "]":
                    keys[self.t[i + 1][1:-1]] = (i + 4, j)
                else:
                    whole = False
        return keys, whole

    def params(self, i):
        """Names, types and the type of the answer of the function whose `(` is at i."""
        names = []
        for a, b in self.split(i):
            kind = "".join(self.t[a + 2 : b]) if self.t[a + 1] == ":" else ""
            names.append((self.t[a], kind))
        z = self.match.get(i, i)
        back = ""
        if self.t[z + 1] == ":":
            j = z + 2
            while j < self.n and (self.l[j] == self.l[z] or self.t[j - 1] in ("|", "{", ",", "(")):
                e = self.jump(j)
                back += " ".join(self.t[j:e]) + " "
                j = e
        return names, back.strip()


class World:
    def __init__(self):
        self.files, self.by_tree = [], {}
        self.names = {}  # id -> Name
        on = open(os.path.join(ROOT, "content/Release.luau"), encoding="utf-8").read()
        wild = re.search(r"wild = \{(.*?)\n\t\}", on, re.S).group(1)
        self.set = set(re.findall(r'"(\w+)"', wild))
        old = set(re.findall(r'"(\w+)"', re.search(r"sky = \{(.*?)\n\t\}", on, re.S).group(1)))
        for d in sorted(glob.glob(os.path.join(ROOT, "systems/*/"))):
            ident = os.path.basename(os.path.dirname(d))
            name = "".join(p[:1].upper() + p[1:] for p in ident.split("_"))
            self.names[ident] = name
            if name in old:
                self.add(ident, name, light=True)  # off, but its shared files are still there for whoever reads them
                continue
            if name not in self.set and name not in ALSO:
                # neither list: runs in both games. Worlds and clothes are only read by name
                if not re.search(r"Bag|Home|Mount|Land", self.peek(ident)):
                    self.add(ident, name, light=True)
                    continue
                self.set.add(name)
            self.add(ident, name)
        for folder, base in (("content", ("RS", "Content")), ("packages", ("RS", "Packages")), ("core/client", ("SPS", "Core")), ("core/server", ("SSS", "Core"))):
            for p in glob.glob(os.path.join(ROOT, folder, "**/*.luau"), recursive=True):
                r = os.path.relpath(p, ROOT).replace("\\", "/")
                if ".spec." not in r:
                    self.note(r, base, r[len(folder) + 1 :], light=True)
        self.set |= ALSO

    def peek(self, ident):
        p = os.path.join(ROOT, "systems", ident, "src/server/init.luau")
        if not os.path.exists(p):
            return ""
        with open(p, encoding="utf-8") as f:
            return f.read()

    def add(self, ident, name, light=False):
        for side, top in (("shared", "RS"), ("server", "SSS"), ("client", "SPS")):
            base = "systems/%s/src/%s" % (ident, side)
            for p in sorted(glob.glob(os.path.join(ROOT, base, "**/*.luau"), recursive=True)):
                r = os.path.relpath(p, ROOT).replace("\\", "/")
                self.note(r, (top, "Systems", name), r[len(base) + 1 :], light, name, side)

    def note(self, path, base, rest, light=False, system=None, side=None):
        parts = rest[:-5].split("/")
        parts[-1] = parts[-1].split(".")[0]
        if parts[-1] == "init":
            parts.pop()
        tree = base + tuple(parts)
        self.by_tree[tree] = (path, light, system, side)

    def load(self):
        self.parsed = {}
        for tree, (path, light, system, side) in self.by_tree.items():
            if not light:
                self.file(tree)
        # what they require (content, packages, core), one after the other
        for f in list(self.parsed.values()):
            Reader(self, f)
            self.files.append(f)

    def file(self, tree):
        f = self.parsed.get(tree)
        if not f:
            path, light, system, side = self.by_tree[tree]
            f = File(path, tree)
            f.system, f.side, f.light = system, side, light
            self.parsed[tree] = f
        return f


class Reader:
    """One pass with scopes: who is who, and what is asked of it."""

    def __init__(self, world, f):
        self.w, self.f = world, f
        f.decls = []
        f.globals = {}
        self.scopes = [{}]
        self.run()

    def find(self, name):
        for s in reversed(self.scopes):
            if name in s:
                return s[name]
        d = self.f.globals.get(name)
        if not d:
            d = self.f.globals[name] = Decl(name, 0)
            if name == "script":
                d.kinds.append(("path", self.f.tree))
        return d

    def declare(self, name, line, scope=None):
        d = Decl(name, line)
        (scope if scope is not None else self.scopes[-1])[name] = d
        self.f.decls.append(d)
        return d

    def value(self, i):
        """What the expression at i is, as far as it matters, and where it ends."""
        f = self.f
        t, k = f.t, f.k
        if t[i] == "(" and t[i + 1] == "require" and t[i + 2] == "::":
            i = f.match[i]
            at = i + 1
            kind = self.path(at + 1)
            return self.module(kind, f.match.get(at, at) + 1)
        if t[i] == "require" and t[i + 1] == "(":
            kind = self.path(i + 2)
            return self.module(kind, f.match.get(i + 1, i) + 1)
        if t[i] == "{":
            return ("table", i), f.jump(i)
        if t[i] == "function":
            return ("function", i), f.jump(i)
        if k[i] != "n" or t[i] in KEY and t[i] != "nil":
            return None, i
        if t[i] == "nil":
            return ("nil",), i + 1
        # ctx:GetSystem("X"), self.ctx:Get("X")
        j = i + 1
        while t[j] == "." and k[j + 1] == "n":
            j += 2
        if t[j] == ":" and t[j + 1] in ("GetSystem", "Get") and t[j + 2] == "(" and k[j + 3] == "s" and t[j + 4] == ")":
            if re.search(r"ctx|context|kernel", t[j - 1], re.I):
                return ("system", t[j + 3][1:-1]), j + 5
        p = self.path(i)
        if p:
            return ("path", p), None
        if j > i + 1 and t[j - 1] in self.w.set and t[j] not in (".", ":", "(", "[") and t[j - 3] not in ("Content", "Systems", "UI"):
            if t[j - 1] not in ("Hero", "Hud"):  # these names mean other things too
                return ("named", t[j - 1]), j  # local Mount = shelf.Mount
        if t[i + 1] in (",", "}", ";") or f.l[i + 1] != f.l[i] and t[i + 1] not in BEFORE and t[i + 1] not in (".", ":", "("):
            return ("alias", self.find(t[i])), i + 1  # Big = Big
        return None, i

    def module(self, tree, j):
        if tree and self.f.t[j] == ".":
            return ("part", tree, self.f.t[j + 1]), j + 2
        if tree:
            return ("module", tree), j
        return ("unknown",), j

    def path(self, i):
        f = self.f
        t, k = f.t, f.k
        if t[i] == "(" :
            return self.path(i + 1)
        tree = None
        if t[i] == "game" and t[i + 1] == ":" and t[i + 2] == "GetService":
            tree = {"ReplicatedStorage": ("RS",), "ServerScriptService": ("SSS",)}.get(t[i + 4][1:-1])
            i += 6
        elif k[i] == "n":
            d = self.find(t[i])
            for kind in d.kinds:
                if kind[0] == "path":
                    tree = kind[1]
            if t[i] == "ReplicatedStorage":
                tree = ("RS",)
            i += 1
            if tree is None:
                while t[i] == "." and k[i + 1] == "n":
                    if t[i + 1] == "PlayerScripts":
                        tree = ("SPS",)
                    i += 2
                    if tree:
                        break
        if tree is None:
            return None
        while True:
            if t[i] == "." and k[i + 1] == "n":
                tree = tree[:-1] if t[i + 1] == "Parent" else tree + (t[i + 1],)
                i += 2
            elif t[i] == ":" and t[i + 1] in ("WaitForChild", "FindFirstChild") and k[i + 3] == "s":
                tree += (t[i + 3][1:-1],)
                i += 5
            else:
                break
        return tree

    def bind(self, decl, kind):
        if kind and kind[0] != "nil":
            decl.kinds.append(kind)
        elif not kind:
            decl.kinds.append(("other",))

    def run(self):
        f = self.f
        t, k, l = f.t, f.k, f.l
        i = 0
        ends = {}  # token -> how many scopes end here
        pending = None
        while i < f.n:
            if i in ends:
                for _ in range(ends.pop(i)):
                    self.scopes.pop()
            x = t[i]
            if k[i] == "s" or k[i] == "d":
                i += 1
                continue
            if x == "local" and t[i + 1] == "function":
                d = self.declare(t[i + 2], l[i])
                d.kinds.append(("function", i + 1))
                f.funcs.setdefault(t[i + 2], i + 1)
                i += 1
                continue
            if x == "function":
                j, target = i + 1, None
                if t[j] != "(":
                    chain = [t[j]]
                    how = None
                    while t[j + 1] in (".", ":"):
                        how = t[j + 1]
                        chain.append(t[j + 2])
                        j += 2
                    if t[j + 1] == "<":
                        while t[j + 1] != "(":
                            j += 1
                    j += 1
                    if len(chain) == 2:
                        owner = self.find(chain[0])
                        names, back = f.params(j)
                        owner.uses.append(("def", how, chain[1], names, back, l[i], i))
                        target = how
                elif t[j] == "<":
                    while t[j] != "(":
                        j += 1
                scope = {}
                self.scopes.append(scope)
                f.tops[i] = scope
                if target == ":":
                    self.declare("self", l[i], scope)
                for name, _ in f.params(j)[0] if t[j] == "(" else []:
                    self.declare(name, l[i], scope)
                e = f.match.get(i, f.n)
                ends[e] = ends.get(e, 0) + 1
                i = f.match.get(j, j) + 1
                continue
            if x in ("do", "repeat"):
                self.scopes.append(pending or {})
                pending = None
                e = f.match.get(i, f.n)
                ends[e] = ends.get(e, 0) + 1
                i += 1
                continue
            if x == "if" and i not in f.ifx and i in f.match:
                self.scopes.append({})
                e = f.match[i]
                ends[e] = ends.get(e, 0) + 1
                i += 1
                continue
            if x == "for":
                j, pending = i + 1, {}
                while t[j] not in ("in", "="):
                    if k[j] == "n" and t[j - 1] in ("for", ","):
                        self.declare(t[j], l[j], pending)
                    j += 1
                i = j + 1
                continue
            if x == "local":
                j, names = i + 1, []
                while True:
                    names.append((t[j], l[j]))
                    j += 1
                    if t[j] == ":":
                        j += 1
                        first = True
                        while j < f.n and t[j] not in (",", "="):
                            if not first and l[j] != l[j - 1] and t[j - 1] not in ("|", "&", "->"):
                                break
                            first = False
                            j = f.jump(j)
                    if t[j] != ",":
                        break
                    j += 1
                kinds = []
                if t[j] == "=":
                    kinds = self.values(j + 1)
                    # uses inside the right side belong to the outer scope: read them first
                    self.late = [(n, ln, kinds[a] if a < len(kinds) else (None if kinds and kinds[-1] is None else ("nil",))) for a, (n, ln) in enumerate(names)]
                    for a, (n, ln, kind) in enumerate(self.late):
                        d = self.declare(n, ln)
                        self.bind(d, kind)
                    i = j + 1
                else:
                    for n, ln in names:
                        self.declare(n, ln)
                    i = j
                continue
            if x == "=" and k[i] == "o":
                self.assign(i)
                i += 1
                continue
            if k[i] == "n" and x not in KEY and t[i - 1] not in (".", ":") :
                self.use(i)
            i += 1

    def values(self, i):
        out = []
        while True:
            kind, j = self.value(i)
            if j is None:  # a path: find its end
                j = i
                while self.f.t[j] not in (",",) and self.f.l[j] == self.f.l[i] and j < self.f.n:
                    j = self.f.jump(j)
            elif kind and self.f.t[j] == "::":
                j += 2
            elif kind and self.f.t[j] in (".", ":", "(", "or", "and", "[") and self.f.l[j] == self.f.l[max(j - 1, 0)]:
                kind = ("other",)  # part of something longer
            out.append(kind)
            if kind is None:
                # over an unknown expression up to the next comma of the same line
                while j < self.f.n and self.f.t[j] != "," and (j == i or self.f.l[j] == self.f.l[j - 1]):
                    j = self.f.jump(j)
            if self.f.t[j] != ",":
                return out
            i = j + 1

    def assign(self, i):
        f = self.f
        t, k = f.t, f.k
        targets, j = [], i - 1
        in_table = i in f.inside
        while True:
            if t[j] == "]":
                a = f.match.get(j, j)
                if t[a + 1 : j] and k[a + 1] == "s" and a + 2 == j and k[a - 1] == "n":
                    targets.append((t[a - 1], t[a + 1][1:-1]))
                    j = a - 2
                else:
                    if k[a - 1] == "n":
                        d = self.find(t[a - 1])
                        d.open = True
                        targets.append(None)
                        j = a - 2
                        # a[b].c[d] = : only the last matters
                    else:
                        return
            elif k[j] == "n" and t[j] not in KEY:
                if t[j - 1] == ".":
                    base = t[j - 2] if t[j - 3] not in (".", ":") else None
                    targets.append((base, t[j]))
                    j -= 3
                    while t[j] in (".", ":"):
                        j -= 2
                else:
                    targets.append((None, t[j]))
                    j -= 1
            else:
                return
            if in_table or t[j] != ",":
                break
            j -= 1
        kinds = self.values(i + 1)
        targets.reverse()
        for a, target in enumerate(targets):
            if not target:
                continue
            kind = kinds[a] if a < len(kinds) else None
            base, name = target
            if in_table or t[i - 2] == ".":
                if kind and kind[0] in ("system", "alias"):
                    f.fields.setdefault(name, set()).add(kind[1])
                elif not in_table or kind:
                    f.fields.setdefault(name, set()).add(None)
            if base is None and not in_table:
                self.bind(self.find(name), kind)
            elif base:
                d = self.find(base)
                if kind and kind[0] == "function":
                    names, back = f.params(kind[1] + 1)
                    d.uses.append(("def", ".", name, names, back, f.l[i], kind[1]))
                else:
                    d.uses.append(("def", ".", name, None, "", f.l[i], i))

    def use(self, i):
        f = self.f
        t, k, l = f.t, f.k, f.l
        if t[i + 1] == "=" and t[i - 1] in ("{", ",", ";") :
            return
        d = self.find(t[i])
        j = i + 1
        chain = []
        while t[j] in (".", ":") and k[j + 1] == "n" and (t[j] == "." or t[j + 2] in ("(", "{") or k[j + 2] == "s"):
            chain.append((t[j], t[j + 1], j + 1))
            j += 2
            if t[j - 2] == ":":
                break
        if not chain:
            if t[i - 1] in ("(", ",") and t[i + 1] in (",", ")"):
                d.uses.append(("given", i))
            if t[i + 1] == "[" :
                d.uses.append(("index", i))
            if t[i + 1] == "(":
                self.direct_call(i, j)
            return
        first = chain[0]
        d.uses.append(("use", self.make(first, len(chain) == 1, l[i])))
        for n in range(len(chain) - 1):
            f.field_uses.append((chain[n][1], self.make(chain[n + 1], n + 2 == len(chain), l[i]), chain[n - 1][1] if n else t[i]))
        how, name, at = chain[-1]
        if how == ":" and t[at + 1] == "(":
            self.said_call(chain, at, i)

    def make(self, link, last, line):
        f = self.f
        how, name, at = link
        args = None
        if last and f.t[at + 1] == "(":
            args = f.split(at + 1)
        elif last and (f.t[at + 1] == "{" or f.k[at + 1] == "s") and f.l[at + 1] == f.l[at]:
            args = [(at + 1, f.jump(at + 1))]
        return Use(f, f.l[at], how, name, args, f.t[at + 1] == "=")

    def direct_call(self, i, j):
        pass

    def said_call(self, chain, at, i):
        f = self.f
        t, k, l = f.t, f.k, f.l
        name = t[at]
        owner = chain[-2][1] if len(chain) > 1 else t[i]
        parts = f.split(at + 1)
        if name in ("GetSystem", "Get", "HasSystem") and parts and k[parts[0][0]] == "s" and re.search(r"ctx|context", owner, re.I):
            system = t[parts[0][0]][1:-1]
            end = f.match[at + 1] + 1
            f.got.append((system, l[at], name, len(self.scopes)))
            if t[end] in (".", ":") and k[end + 1] == "n":
                link = (t[end], t[end + 1], end + 1)
                args = f.split(end + 2) if t[end + 2] == "(" else None
                f.direct.append((system, Use(f, l[end + 1], t[end], t[end + 1], args, False)))
        what = {
            ("Net", "Request"): "request", ("Net", "RequestOnce"): "request", ("Net", "On"): "on",
            ("Net", "Handle"): "handle", ("Net", "Fire"): "fire", ("Net", "FireAll"): "fireall", ("Net", "Stream"): "stream",
            ("Bus", "Publish"): "publish", ("Bus", "Subscribe"): "subscribe",
            ("Cue", "Publish"): "cue", ("Cue", "Subscribe"): "hear",
            ("Store", "Get"): "store", ("Store", "Watch"): "store", ("Store", "Use"): "store",
        }.get((owner, name))
        if not what and name == "Use" and re.search(r"ctx|context", owner, re.I):
            what = "store"
        if not what and name in ("Dirty", "DirtySession", "DirtyGlobal") and re.search(r"ctx|context", owner, re.I):
            what = name
        if what:
            f.said.append((what, parts, l[at], dict((n, s[n]) for s in self.scopes for n in s)))


def exports(world, tree, seen=()):
    """{ member: (how, params, back, line) }, closed: whether that is all a module gives."""
    f = world.parsed.get(tree)
    if not f:
        if tree not in world.by_tree:
            return None, False
        f = world.file(tree)
        Reader(world, f)
    if hasattr(f, "exp"):
        return f.exp
    f.exp = ({}, False)
    # the last return of the file, outside of every function
    i, last = 0, None
    while i < f.n:
        if f.t[i] == "return" and f.k[i] == "n" and f.t[i - 1] != ".":
            last = i
        i = f.jump(i) if f.t[i] in ("function", "do", "{", "(", "[", "repeat", "if") else i + 1
    if last is None:
        return f.exp
    out, closed = {}, True
    a = last + 1
    if f.t[a] == "table" and f.t[a + 2] == "freeze":
        a += 4
    if f.t[a] == "{":
        keys, closed = f.table(a)
        for key, (i, j) in keys.items():
            out[key] = member(f, i, j)
    elif f.k[a] == "n" and f.t[a] not in KEY and f.t[a + 1] in ("", "::", ")"):
        ds = [d for d in f.decls if d.name == f.t[a]]
        if len(ds) != 1:
            return f.exp
        d = ds[0]
        closed = not d.open
        for kind in d.kinds:
            if kind[0] == "table":
                keys, whole = f.table(kind[1])
                closed = closed and whole
                for key, (i, j) in keys.items():
                    out[key] = member(f, i, j)
            elif kind[0] in ("module",):
                more, all_ = exports(world, kind[1])
                out.update(more or {})
                closed = closed and all_
            else:
                closed = False
        for u in d.uses:
            if u[0] == "def":
                out[u[2]] = (u[1], u[3], u[4], u[5], f)
            elif u[0] == "given":
                # given to somebody who may put more on it
                i = u[1]
                before = f.t[i - 2]
                if before == ")":  # require(X)(Land)
                    kind, _ = None, None
                    r = f.match.get(i - 2)
                    if r and f.t[r - 1] == "require":
                        p = Reader.path(ReaderAt(world, f), r + 1)
                        if p in world.by_tree:
                            world.file(p)
                            g = world.parsed[p]
                            if not hasattr(g, "decls"):
                                Reader(world, g)
                            for dd in g.decls:
                                for kk in dd.kinds:
                                    if kk[0] == "table":
                                        for key, (x, y) in g.table(kk[1])[0].items():
                                            out.setdefault(key, (":", None, "", g.l[x], g))
                            continue
                elif before in ("freeze", "Tag", "print", "type", "clone", "assert", "insert"):
                    continue
                closed = False
    else:
        closed = False
    for i in range(f.n):
        if f.t[i] == "type" and f.k[i + 1] == "n" and f.t[i + 2] in ("=", "<"):
            out.setdefault(f.t[i + 1], (".", None, "", f.l[i], f))
    f.exp = (out, closed)
    return f.exp


class ReaderAt(Reader):
    def __init__(self, world, f):
        self.w, self.f = world, f
        self.scopes = [{}]
        for d in f.decls:
            self.scopes[0].setdefault(d.name, d)


def member(f, i, j):
    if f.t[i] == "function":
        names, back = f.params(i + 1)
        return (".", names, back, f.l[i], f)
    if f.k[i] == "n" and i + 1 == j:
        at = f.funcs.get(f.t[i])
        if at is not None:
            names, back = f.params(at + 2)
            return (".", names, back, f.l[at], f)
    return (".", None, "", f.l[i], f)


def contract(world, name):
    tree = ("RS", "Systems", name, "Contract")
    if tree not in world.by_tree:
        return None
    f = world.file(tree)
    if not hasattr(f, "decls"):
        Reader(world, f)
    # the returned table
    best = None
    for i in range(f.n):
        if f.t[i] == "return" and f.t[i + 1] == "{" and "State" in f.table(i + 1)[0] or f.t[i] == "return" and f.t[i + 1] == "{" and "Actions" in f.table(i + 1)[0] or f.t[i] == "return" and f.t[i + 1] == "{" and "Cues" in f.table(i + 1)[0]:
            best = i + 1
    c = {"Actions": {}, "Events": {}, "Topics": {}, "Cues": {}, "State": {}}
    if best is None:
        return c
    keys = f.table(best)[0]
    for kind in ("Events", "Topics", "Cues"):
        if kind in keys:
            for i, _ in f.split(keys[kind][0]):
                c[kind][f.t[i][1:-1]] = f.l[i]
    for root, (i, _) in (f.table(keys["State"][0])[0] if "State" in keys else {}).items():
        c["State"][root] = f.t[i] == "true"
    for action, (i, _) in (f.table(keys["Actions"][0])[0] if "Actions" in keys else {}).items():
        args = f.table(i)[0].get("args")
        schema = None
        if args:
            a = args[0]
            if f.t[a : a + 3] == ["T", ".", "none"]:
                schema = {}
            elif f.t[a : a + 3] == ["T", ".", "struct"] and f.t[a + 4] == "{":
                schema = {key: f.t[x : x + 3] != ["T", ".", "optional"] for key, (x, _) in f.table(a + 4)[0].items()}
        c["Actions"][action] = (schema, f.l[i])
    return c


class Audit:
    def __init__(self, world):
        self.w = world
        self.faults, self.calls = [], []
        self.doors = set()
        self.contracts = {n: contract(world, n) for n in world.names.values() if ("RS", "Systems", n, "Contract") in world.by_tree}
        self.count = {}
        self.systems()
        self.modules()
        self.wires()
        self.state()
        self.needs()
        self.keys()

    def bad(self, f, line, text, who=None):
        if line not in f.ok:
            self.faults.append((f.path, line, text, {f.system, who}))

    def tally(self, what):
        self.count[what] = self.count.get(what, 0) + 1

    def api(self, system, side):
        tree = (("SPS" if side == "client" else "SSS"), "Systems", system)
        if tree not in self.w.by_tree:
            return None, None
        out, closed = exports(self.w, tree)
        out = dict(out)
        for f in self.w.files:
            if f.system == system and f.side == side and f.tree != tree:
                for d in f.decls:
                    if d.name == system:
                        for u in d.uses:
                            if u[0] == "def":
                                out.setdefault(u[2], (u[1], u[3], u[4], u[5], f))
        return out, closed

    def systems(self):
        self.apis = {}
        for s in self.w.set:
            for side in ("server", "client"):
                self.apis[s, side] = self.api(s, side)
        kept = {}
        for f in self.w.files:
            for field, kinds in f.fields.items():
                for kind in kinds:
                    if isinstance(kind, Decl):  # what the local one was that is put there
                        named = {k[1] for k in kind.kinds if k[0] == "system"}
                        kind = named.pop() if len(named) == 1 else field if not kind.kinds and kind.name == field else None
                    kept.setdefault((f.system, f.side, field), set()).add(kind)
            if re.search(r"\w+\[\w+\] = ctx:GetSystem\(\w+\)", f.text):  # for _, name in { ... } do shelf[name] = ctx:GetSystem(name)
                for field in re.findall(r'"(\w+)"', f.text):
                    kept.setdefault((f.system, f.side, field), set()).add(field)
        for f in self.w.files:
            if f.side not in ("server", "client"):
                continue
            for system, u in f.direct:
                self.ask(f, system, u)
            for d in list(f.decls) + list(f.globals.values()):
                kinds = {k for k in d.kinds}
                named = {k[1] for k in kinds if k[0] in ("system", "named")}
                only = not any(k[0] == "system" for k in kinds)  # by its name alone: then only what is called with a colon
                if len(named) == 1 and len(kinds) == 1:
                    system = named.pop()
                elif not kinds and d.name in self.w.set and d.name != f.system:
                    system = d.name  # a parameter with the name of a system
                else:
                    continue
                for u in d.uses:
                    if u[0] == "use" and (not only or u[1].how == ":"):
                        self.ask(f, system, u[1])
            for field, u, base in f.field_uses:
                if field in self.w.set and u.call and u.how == ":" and base not in ("Content", "Systems", "UI") and kept.get((f.system, f.side, field)) == {field}:
                    self.ask(f, field, u)

    def ask(self, f, system, u):
        if system not in self.w.set:
            if system in self.w.names.values() and u.call:
                self.calls.append((system, f.side, u, None, "off in this game"))
            return
        api, closed = self.apis[system, f.side]
        self.tally("calls")
        self.doors.add((system, f.side, u.member))
        note = ""
        door = api.get(u.member) if api else None
        if api is None:
            note = "%s has no %s side" % (system, f.side)
        elif not door:
            note = "%s has no %s on the %s" % (system, u.member, f.side)
        elif u.call and door[1] is not None:
            names = [n for n, _ in door[1]]
            n = len(u.args)
            many = names and names[-1] == "..."
            loose = u.args and self.loose(f, u.args[-1])
            has = len(names) - (1 if door[0] == "." and u.how == ":" else 0)
            if door[0] == ":" and u.how == ".":
                note = "%s.%s is made with a colon and called with a point" % (system, u.member)
            elif door[0] == "." and u.how == ":" and (not names or names[0] not in ("self", "_", "_self")):
                note = "%s.%s is made with a point and called with a colon" % (system, u.member)
            elif n > has and not many and not (loose and n - 1 <= has):
                note = "%s:%s takes %d (%s), given %d" % (system, u.member, has, ", ".join(names), n)
            elif n < has and not loose:
                missing = [x for x in door[1][-(has - n):] if x[1] and not x[1].endswith("?") and x[1] != "any" and x[0] != "..."]
                if missing:
                    note = "%s:%s is not given %s" % (system, u.member, ", ".join("%s: %s" % x for x in missing))
        self.calls.append((system, f.side, u, door, note))
        if note and not (u.write and not u.call):
            asked = not door and re.search(r"\b%s\.%s\s+(then|and)\b" % (system, u.member), f.lines[u.line - 1])
            if (u.call or door) and not asked:  # Mount.Lead and Mount:Lead(): only a question; `if X.Y then X:Y()`: it knows
                self.bad(f, u.line, note, system)

    def loose(self, f, part):
        """The last argument can be several values: a call, or ..."""
        a, b = part
        return f.t[b - 1] == ")" or f.t[b - 1] == "..."

    def keys(self):
        def read(path):
            with open(os.path.join(ROOT, path), encoding="utf-8") as f:
                return f.read()

        def said(path, text, pattern, good, note, who):
            for m in re.finditer(pattern, text):
                line = text.count("\n", 0, m.start()) + 1
                if m.group(1) not in good and "audit: ok" not in text.split("\n")[line - 1]:
                    self.faults.append((path, line, note % m.group(1), who))
                self.tally("keys")

        ways = set(re.findall(r'id = "(\w+)"', read("content/Ways.luau"))) | {"mama"}
        for f in self.w.files:
            if f.side == "server" and f.system in self.w.set:
                said(f.path, f.text, r'\b(?:way|WAY) = "(\w+)"', ways, 'content/Ways has no "%s": Friends:Join stops with an error', {f.system})
        stuffs = set(re.findall(r'^\t\tid = "(\w+)"', read("content/Stuffs.luau"), re.M))
        for p in sorted(glob.glob(os.path.join(ROOT, "content/lands/*.luau"))):
            p = os.path.relpath(p, ROOT).replace("\\", "/")
            said(p, read(p), r"\bbath (\w+) -?\d", stuffs, 'the id of a bath is its stuff, and content/Stuffs has no "%s": Mount stops with an error in it', {"Land", "Mount"})
        cast, sizes = "systems/folk/src/shared/Cast.luau", "systems/home/src/shared/Measure.luau"
        if os.path.exists(os.path.join(ROOT, cast)):
            known = set(re.findall(r'\["([^"]+)"\]', read(sizes)))
            said(cast, read(cast), r'prize = "([^"]+)"', known, 'home/Measure has no "%s": Home:Add answers nil, the prize is lost', {"Folk", "Home"})

    def modules(self):
        # what another file writes into a module is there as well
        given = {}
        for f in self.w.files:
            for d in list(f.decls) + list(f.globals.values()):
                for kind in d.kinds:
                    if kind[0] == "module":
                        given.setdefault(kind[1], set()).update(u[1].member for u in d.uses if u[0] == "use" and u[1].write)
        for f in self.w.files:
            for d in list(f.decls) + list(f.globals.values()):
                mods = {k for k in d.kinds}
                if len(mods) != 1:
                    continue
                kind = next(iter(mods))
                if kind[0] == "part":
                    out, closed = exports(self.w, kind[1])
                    if out is None:
                        if kind[1] and kind[1][0] in ("RS", "SPS", "SSS") and len(kind[1]) > 2 and not self.folder(kind[1]):
                            self.bad(f, d.line, "no module %s" % ".".join(kind[1]))
                    elif closed and kind[2] not in out:
                        self.bad(f, d.line, "%s has no %s" % (".".join(kind[1][1:]), kind[2]), self.of(kind[1]))
                if kind[0] != "module":
                    continue
                out, closed = exports(self.w, kind[1])
                if out is None:
                    if len(kind[1]) > 2 and not self.folder(kind[1]):
                        self.bad(f, d.line, "no module %s" % ".".join(kind[1]))
                    continue
                for u in d.uses:
                    if u[0] != "use":
                        continue
                    u = u[1]
                    self.tally("members")
                    door = out.get(u.member)
                    if u.write and not u.call:
                        continue
                    if not door:
                        if closed and u.member not in given.get(kind[1], ()):
                            self.bad(f, u.line, "%s has no %s" % (".".join(kind[1][1:]), u.member), self.of(kind[1]))
                        continue
                    if u.call and door[1] is not None:
                        names = [n for n, _ in door[1]]
                        many = names and names[-1] == "..."
                        loose = u.args and self.loose(f, u.args[-1])
                        has = len(names)
                        if door[0] == ":" and u.how == ".":
                            has += 1
                        elif door[0] == "." and u.how == ":":
                            has -= 1
                        n = len(u.args)
                        if n > has and not many and not (loose and n - 1 <= has):
                            self.bad(f, u.line, "%s%s%s takes %d (%s), given %d" % (d.name, u.how, u.member, has, ", ".join(names), n), self.of(kind[1]))
                        elif n < has and not loose:
                            missing = [x for x in door[1][-(has - n):] if x[1] and not x[1].endswith("?") and x[1] != "any" and x[0] != "..."]
                            if missing:
                                self.bad(f, u.line, "%s%s%s is not given %s" % (d.name, u.how, u.member, ", ".join("%s: %s" % x for x in missing)), self.of(kind[1]))

    def of(self, tree):
        return tree[2] if len(tree) > 2 and tree[1] == "Systems" else None

    def folder(self, tree):
        n = len(tree)
        return any(x[:n] == tree for x in self.w.by_tree)

    def full(self, f, part):
        if f.k[part[0]] != "s" or part[1] != part[0] + 1:
            return None
        name = f.t[part[0]][1:-1]
        return name if "." in name else "%s.%s" % (f.system, name)

    def fields_of(self, f, part, index, scope):
        """Which fields a listener reads of its argument number `index`; None when not to be seen."""
        a = part[0]
        if f.k[a] == "n" and f.t[a] not in KEY and part[1] == a + 1:
            d = scope.get(f.t[a])
            at = [k[1] for k in d.kinds if k[0] == "function"] if d else []
            if len(at) != 1:
                return None
            a = at[0]
        if f.t[a] != "function" or a not in f.tops:
            return None
        j = a + 1
        while f.t[j] != "(":
            j += 1
        names = f.params(j)[0]
        if index >= len(names) or names[index][0] in ("_", "..."):
            return {}
        d = f.tops[a].get(names[index][0])
        if any(u[0] in ("given", "index") for u in d.uses) or d.kinds:
            self.partly = True
        else:
            self.partly = False
        return {u[1].member: u[1].line for u in d.uses if u[0] == "use"}

    def literal(self, f, part):
        if part and f.t[part[0]] == "{" and f.match.get(part[0]) == part[1] - 1:
            keys, whole = f.table(part[0])
            return set(keys) if whole else None
        return None

    def wires(self):
        kinds = {"request": "Actions", "handle": "Actions", "on": "Events", "fire": "Events", "fireall": "Events", "stream": "Events",
                 "publish": "Topics", "subscribe": "Topics", "cue": "Cues", "hear": "Cues"}
        said = {}
        self.said = said
        for f in self.w.files:
            for what, parts, line, scope in f.said:
                if what not in kinds:
                    continue
                at = 1 if what in ("fire", "stream") else 0
                if len(parts) <= at:
                    continue
                name = self.full(f, parts[at])
                if not name or not f.system:
                    continue
                self.tally(kinds[what])
                system, short = name.split(".", 1)
                if system == "Kernel":
                    continue
                c = self.contracts.get(system)
                if c is None:
                    if system not in self.w.names.values():
                        self.bad(f, line, "no system %s (%s)" % (system, name))
                    elif what not in ("subscribe", "hear", "on") or system in self.w.set:
                        self.bad(f, line, "%s: %s is off in this game" % (name, system))
                    continue
                if short not in c[kinds[what]]:
                    self.bad(f, line, "%s: %s is not in the Contract of %s (%s)" % (what, short, system, kinds[what]), system)
                    continue
                payload = {"request": 1, "fire": 2, "fireall": 1, "publish": 2, "cue": 1}.get(what)
                keys = None
                if payload:
                    keys = self.literal(f, parts[payload]) if len(parts) > payload else set()
                else:
                    keys = self.fields_of(f, parts[1], {"handle": 1, "on": 0, "subscribe": 1, "hear": 0}.get(what, 0), scope) if len(parts) > 1 else None
                said.setdefault((kinds[what], name), []).append((what, f, line, keys, getattr(self, "partly", False)))
        for (kind, name), rows in sorted(said.items()):
            system, short = name.split(".", 1)
            c = self.contracts[system]
            senders = [r for r in rows if r[0] in ("request", "fire", "fireall", "stream", "publish", "cue")]
            hearers = [r for r in rows if r[0] in ("handle", "on", "subscribe", "hear")]
            if kind == "Actions":
                schema = c["Actions"][short][0]
                for what, f, line, keys, partly in rows:
                    if schema is None or keys is None:
                        continue
                    if what == "request":
                        for key in keys - set(schema):
                            self.bad(f, line, "request %s sends %s, the Contract does not know it" % (name, key), system)
                        for key, must in schema.items():
                            if must and key not in keys:
                                self.bad(f, line, "request %s does not send %s, the Contract wants it" % (name, key), system)
                    else:
                        for key, at in keys.items():
                            if key not in schema:
                                self.bad(f, at, "handler of %s reads %s, the Contract does not let it through" % (name, key), system)
                if not any(r[0] == "handle" for r in rows):
                    self.bad(rows[0][1], rows[0][2], "nobody handles the action %s" % name, system)
            else:
                known = set()
                sure = bool(senders)
                for r in senders:
                    if r[3] is None:
                        sure = False
                    else:
                        known |= set(r[3])
                if not senders and hearers:
                    if system in self.w.set and not self.spoken(system, short):
                        for r in hearers:
                            self.bad(r[1], r[2], "%s is heard, but nobody ever says it" % name, system)
                elif sure and not (kind == "Cues" and not known):
                    for what, f, line, keys, partly in hearers:
                        for key, at in (keys or {}).items():
                            if key not in known:
                                self.bad(f, at, "%s carries no %s (%s)" % (name, key, ", ".join(sorted(known)) or "nothing"), system)

    def spoken(self, system, short):
        """Somewhere in the system with a name that is put together or passed on."""
        return any(f.system == system and re.search(r'"%s"' % short, f.text) and not f.path.endswith("Contract.luau")
                   and re.search(r'(Publish|Fire|FireAll|Stream)\([^)]*(?<!Subscribe\()"?%s|"%s"\s*[,)\]}]' % (short, short), f.text) for f in self.w.files)

    def state(self):
        for f in self.w.files:
            for what, parts, line, _ in f.said:
                if what in ("Dirty", "DirtySession", "DirtyGlobal"):
                    root = {"Dirty": "profile", "DirtySession": "session", "DirtyGlobal": "global"}[what]
                    c = self.contracts.get(f.system)
                    if not c or not c["State"].get(root):
                        self.bad(f, line, "%s, but the Contract of %s has no State.%s" % (what, f.system, root))
                if what != "store" or not parts or f.k[parts[0][0]] != "s":
                    continue
                path = f.t[parts[0][0]][1:-1]
                whole = parts[0][1] == parts[0][0] + 1
                bits = path.split(".")
                if bits[0] not in ("profile", "session", "global") or len(bits) < 2:
                    continue
                self.tally("state")
                system = bits[1]
                if system not in self.w.set:
                    if system in self.w.names.values() and system not in self.contracts:
                        self.bad(f, line, "%s: %s is off in this game, always nil" % (path, system))
                    continue
                c = self.contracts.get(system)
                if not c or not c["State"].get(bits[0]):
                    self.bad(f, line, "%s: %s does not send its %s" % (path, system, bits[0]), system)
                    continue
                if len(bits) > 2 and bits[2] and (whole or len(bits) > 3):
                    if not any(g.system == system and g.side == "server" and re.search(r"\b%s\b" % re.escape(bits[2]), self.bare(g)) for g in self.w.files):
                        self.bad(f, line, "%s: the server of %s never names %s" % (path, system, bits[2]), system)

    def bare(self, g):
        if not hasattr(g, "code"):
            g.code = " ".join(g.t)
        return g.code

    def needs(self):
        self.deps = {}
        for f in self.w.files:
            if f.path.endswith("server/init.luau") or f.path.endswith("client/init.luau"):
                deps = {"Dependencies": [], "OptionalDependencies": []}
                for i in range(f.n):
                    if f.t[i] in deps and f.t[i + 1] == "=" and f.t[i + 2] == "{":
                        deps[f.t[i]] = [f.t[a][1:-1] for a, _ in f.split(i + 2)]
                self.deps[f.system, f.side] = deps
        for f in self.w.files:
            if f.side == "server":
                deps = self.deps.get((f.system, "server"))
                for system, line, how, _ in f.got:
                    if how == "Get":
                        self.bad(f, line, 'ctx:Get("%s") on the server: there it is ctx:GetSystem' % system)
                    elif how == "GetSystem" and deps and system not in deps["Dependencies"] + deps["OptionalDependencies"]:
                        self.bad(f, line, "GetSystem(%s) is in neither Dependencies nor OptionalDependencies: an error" % system)
            elif f.side == "client":
                for system, line, how, _ in f.got:
                    if how in ("GetSystem", "HasSystem"):
                        self.bad(f, line, "ctx:%s on the client: there it is ctx:Get" % how)
        for side in ("server", "client"):
            done, way = set(), []

            def visit(s):
                if s in way:
                    f = self.w.parsed[("SSS" if side == "server" else "SPS"), "Systems", s]
                    self.bad(f, 1, "cycle of Dependencies on the %s: %s" % (side, " > ".join(way[way.index(s):] + [s])))
                    return
                if s in done or (s, side) not in self.deps:
                    return
                way.append(s)
                for d in self.deps[s, side]["Dependencies"]:
                    if d not in self.w.set:
                        self.bad(self.w.parsed[("SSS" if side == "server" else "SPS"), "Systems", s], 1, "depends on %s, which is off in this game: never starts" % d)
                    visit(d)
                way.pop()
                done.add(s)

            for s in sorted(self.w.set):
                visit(s)


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    world = World()
    world.load()
    audit = Audit(world)
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    ask = args[0] if args else None
    name = world.names.get(ask, ask) if ask else None
    if "--review" in sys.argv:
        review(audit, name)
        return 0
    faults = sorted({(p, l, t) for p, l, t, who in audit.faults if not name or name in who})
    for p, line, text in faults:
        print("%s:%d  %s" % (p, line, text))
    print("%d faults; looked at %s" % (len(faults), ", ".join("%d %s" % (n, k) for k, n in sorted(audit.count.items()))))
    return 1 if faults else 0


def review(audit, name):
    rows = {}
    for system, side, u, door, note in audit.calls:
        if name in (None, system):
            rows.setdefault((system, side, u.member), (door, []))[1].append((u, note))
    for (system, side, m), (door, uses) in sorted(rows.items(), key=lambda r: r[0]):
        if door:
            sign = "(%s)%s" % (", ".join(n + (": " + t if t else "") for n, t in door[1]) if door[1] is not None else "?", " -> " + door[2] if door[2] else "")
            print("\n%s %s%s%s%s  %s:%d" % (side, system, door[0], m, sign, door[4].path.split("/src/")[-1], door[3]))
        else:
            print("\n%s %s ? %s" % (side, system, m))
        for u, note in uses:
            print("   %s:%d  %s%s" % (u.file.path.replace("systems/", "").replace("/src", ""), u.line, u.file.text.split("\n")[u.line - 1].strip()[:150], "   !! " + note if note else ""))
    for (kind, full), said in sorted(audit.said.items()):
        if name in (None, full.split(".")[0]):
            print("\n%s %s" % (kind, full))
            for what, f, line, keys, partly in said:
                print("   %-9s %s:%d  %s%s" % (what, f.path.replace("systems/", "").replace("/src", ""), line, "?" if keys is None else ", ".join(sorted(keys)), " ..." if partly and what in ("handle", "on", "subscribe", "hear") else ""))


if __name__ == "__main__":
    sys.exit(main())
