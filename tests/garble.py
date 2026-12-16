# mutates the test scripts at random and checks the runner loads or refuses each one and never dies
import glob
import os
import random
import subprocess
import sys
import tempfile

PIECES = ["{", "}", "(", ")", ";", "\"", "'", "0x", "..", "->", "fn", "var", "if", "while", "for",
          "return", "p.", "[", "]", "-", "!", "~", "<<", "int8", "string", "uint8[]", "Pair*",
          "9999999999999999999999", "\\", "{{", "\n", "say(", "test(p)", "break;", "x"]


def mutate(r, text):
    for _ in range(r.randint(1, 4)):
        at = r.randint(0, len(text))
        kind = r.random()
        if kind < 0.4:
            text = text[:at] + r.choice(PIECES) + text[at:]
        elif kind < 0.8:
            text = text[:at] + text[at + r.randint(1, 8):]
        else:
            other = r.randint(0, len(text))
            text = text[:at] + text[other:other + 20] + text[at:]
    return text


def main():
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    runner, count, seed = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
    sources = [open(f).read() for f in sorted(glob.glob(os.path.join(root, "tests/*/*.as")))]
    work = tempfile.mkdtemp()
    script = os.path.join(work, "g.as")
    bad = 0
    for k in range(count):
        r = random.Random(seed + k)
        open(script, "w").write(mutate(r, r.choice(sources)))
        run = subprocess.run([runner, script], capture_output=True, timeout=20)
        if run.returncode not in (0, 1):
            bad += 1
            keep = os.path.join(work, "crash_{}.as".format(seed + k))
            os.rename(script, keep)
            print("seed {} ended with {}, kept in {}".format(seed + k, run.returncode, keep))
    print("{} scripts, {} crashed".format(count, bad))


main()
