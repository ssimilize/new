"""Adds lines to src/shared/Text.luau:  python systems/hero_studio/tools/say.py < file      each line: English | Spanish | Portuguese"""
import io, pathlib, sys
PATH = pathlib.Path(__file__).resolve().parents[1] / "src/shared/Text.luau"
text = PATH.read_text(encoding="utf8")
rows = [[cell.strip() for cell in line.split("|")] for line in io.TextIOWrapper(sys.stdin.buffer, encoding="utf8") if line.strip()]
quote = lambda s: '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'
for place, name in ((1, "es"), (2, "pt")):
    head = f"\t{name} = {{\n"
    assert text.count(head) == 1, name
    at = text.index(head) + len(head)
    end = text.index("\n\t},", at)
    known = text[at:end]
    new = "".join(f"\t\t[{quote(r[0])}] = {quote(r[place])},\n" for r in rows if f"[{quote(r[0])}] =" not in known)
    text = text[:at] + new + text[at:]
PATH.write_text(text, encoding="utf8", newline="\n")
print(len(rows), "lines")
