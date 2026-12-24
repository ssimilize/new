"""Commit only your own files on the shared branch, one session at a time.

  python tools/commit.py "What changed, in plain words" <file or folder> ...

Paths are relative to where you stand. Files outside the list stay as they are, also when somebody has staged them.
Never pushes. After the commit it says which of these Luau files are not formatted or have an error selene finds: mend them with the next step.
"""
import msvcrt, os, re, subprocess, sys, tempfile, time

TRAILER = "Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>"


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    message, paths = sys.argv[1], sys.argv[2:]
    home = os.path.join(tempfile.gettempdir(), "monster_ranch_slots")
    os.makedirs(home, exist_ok=True)
    with open(os.path.join(home, "git.lock"), "a+") as lock:
        while True:
            try:
                lock.seek(0)
                msvcrt.locking(lock.fileno(), msvcrt.LK_NBLCK, 1)
                break
            except OSError:
                time.sleep(0.3)
        added = subprocess.run(["git", "add", "-A", "--"] + paths, capture_output=True, text=True)
        if added.returncode:
            sys.exit(added.stderr)
        if subprocess.run(["git", "diff", "--cached", "--quiet", "--"] + paths).returncode == 0:
            sys.exit("nothing to commit in these paths")
        done = subprocess.run(
            ["git", "commit", "-q", "-m", message + "\n\n" + TRAILER, "--only", "--"] + paths, capture_output=True, text=True
        )
        if done.returncode:
            sys.exit(done.stderr or done.stdout)
        print(subprocess.run(["git", "log", "--oneline", "-1", "--stat"], capture_output=True, text=True).stdout[-1500:])
        mine = subprocess.run(["git", "show", "--format=", "--name-only", "--relative", "HEAD"], capture_output=True, text=True).stdout.split("\n")
    unclean([p for p in mine if p.endswith(".luau") and os.path.exists(p)])


def unclean(files):
    """Gate M1.1 is red as long as one file is not formatted or has an error; whoever commits hears it at once (24 Dec 2026: 8 and 11 at a time)."""
    home = os.path.join(os.path.expanduser("~"), ".rokit", "bin")
    if not files or len(files) > 120:
        return
    try:
        said = subprocess.run([os.path.join(home, "stylua.exe"), "--check"] + files, capture_output=True, text=True, encoding="utf-8", timeout=20).stdout
        loose = sorted(set(re.findall(r"^Diff in (.+?):?$", said or "", re.M)))
        if loose:
            print("not formatted, run: stylua " + " ".join('"%s"' % p for p in loose))
        said = subprocess.run([os.path.join(home, "selene.exe"), "--display-style", "quiet"] + files, capture_output=True, text=True, encoding="utf-8", timeout=20)
        for line in [l for l in (said.stdout or "").split("\n") if ": error" in l][:12]:
            print(line[:220])
    except (OSError, subprocess.TimeoutExpired):
        pass


main()
