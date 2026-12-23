"""Commit only your own files on the shared branch, one session at a time.

  python tools/commit.py "What changed, in plain words" <file or folder> ...

Paths are relative to where you stand. Files outside the list stay as they are, also when somebody has staged them.
Never pushes.
"""
import msvcrt, os, subprocess, sys, tempfile, time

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


main()
