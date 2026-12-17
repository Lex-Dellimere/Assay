# writes random integer scripts and checks Assay and Mettle print the same for each
import os
import random
import shutil
import subprocess
import sys
import tempfile

TYPES = {
    "int8": (8, True), "int16": (16, True), "int32": (32, True), "int64": (64, True),
    "uint8": (8, False), "uint16": (16, False), "uint32": (32, False), "uint64": (64, False),
}
OPS = ["+", "-", "*", "&", "|", "^"]


def literal(r, ty):
    bits, signed = TYPES[ty]
    lo = -(1 << (bits - 1)) if signed else 0
    hi = (1 << (bits - 1)) - 1 if signed else (1 << bits) - 1
    pick = r.choice([0, 1, 2, 7, 100, lo, hi, r.randint(lo, hi)])
    return str(min(max(pick, lo), hi))


def expr(r, names, ty, depth):
    if depth == 0 or r.random() < 0.3:
        same = [n for n, t in names if t == ty]
        if same and r.random() < 0.7:
            return r.choice(same)
        if names and r.random() < 0.5:
            return "({}){}".format(ty, r.choice(names)[0])
        return literal(r, ty)
    kind = r.random()
    a = expr(r, names, ty, depth - 1)
    if kind < 0.5:
        return "({})({} {} {})".format(ty, a, r.choice(OPS), expr(r, names, ty, depth - 1))
    if kind < 0.62:
        return "({})({} {} {})".format(ty, a, r.choice(["<<", ">>"]), r.randint(0, 9))
    if kind < 0.7:
        return "({})(-({}))".format(ty, a)
    if kind < 0.78:
        return "({})(~{})".format(ty, a)
    if kind < 0.86:
        return "({})({})".format(ty, choice(r, names, ty, depth - 1, a))
    if kind < 0.94:
        return "({})({})".format(ty, switch(r, names, ty, depth - 1))
    same = [n for n, t in names if t == ty]
    if not same:
        return a
    return "({})({} / {})".format(ty, a, r.choice(same))


def bare(r, ty):
    text = literal(r, ty)
    return "0" if text.startswith("-") else text


def choice(r, names, ty, depth, a):
    cmp = r.choice(["<", "<=", ">", ">=", "==", "!="])
    arms = [expr(r, names, ty, depth), bare(r, ty)]
    r.shuffle(arms)
    cond = "{} {} {}".format(a, cmp, expr(r, names, ty, depth))
    return "if ({}) {{ {} }} else {{ {} }}".format(cond, arms[0], arms[1])


def switch(r, names, ty, depth):
    subject = r.choice(names)[0] if names else "0"
    keys = r.sample(range(10), 3)
    lo = r.randint(10, 15)
    arms = [expr(r, names, ty, depth) for _ in range(3)] + [bare(r, ty)]
    r.shuffle(arms)
    return "switch ({}) {{ case {}: {}, case {}, {}: {}, case {}..{}: {}, default: {} }}".format(
        subject, keys[0], arms[0], keys[1], keys[2], arms[1], lo, lo + r.randint(0, 5), arms[2],
        arms[3])


def program(seed):
    r = random.Random(seed)
    names = []
    lines = ["fn test(p: Pair*) -> int64 {"]
    for i in range(r.randint(2, 5)):
        ty = r.choice(list(TYPES))
        name = "v{}".format(i)
        lines.append("  var {}: {} = {};".format(name, ty, literal(r, ty)))
        names.append((name, ty))
    for k in range(r.randint(4, 10)):
        name, ty = r.choice(names)
        e = expr(r, names, ty, 3)
        if r.random() < 0.1:
            e = choice(r, names, ty, 2, name)
        if "/" in e:
            lines.append("  if ({}) {{".format(" && ".join(
                "{} != 0".format(n) for n, _ in names)))
            lines.append("    {} = {};".format(name, e))
            lines.append("  }")
        elif r.random() < 0.3:
            other, oty = r.choice(names)
            cmp = r.choice(["<", "<=", ">", ">=", "==", "!="])
            lines.append("  if ({} {} ({}){}) {{".format(name, cmp, ty, other))
            lines.append("    {} = {};".format(name, e))
            lines.append("  }")
        elif r.random() < 0.2:
            lines.append("  for i in 0..{} {{".format(r.randint(0, 4)))
            lines.append("    {} = {};".format(name, e))
            lines.append("  }")
        elif r.random() < 0.15:
            lines.append("  {} {}= {};".format(name, r.choice(OPS), e))
        elif r.random() < 0.1:
            lines.append("  {}{};".format(name, r.choice(["++", "--"])))
        else:
            lines.append("  {} = {};".format(name, e))
        lines.append("  say_int((int64){});".format(name))
    lines.append("  return 0;")
    lines.append("}")
    return "\n".join(lines) + "\n"


def main():
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    runner, count, seed = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
    prelude = open(os.path.join(root, "tests/host/prelude.mettle")).read()
    work = tempfile.mkdtemp()
    shutil.copytree(os.path.join(root, "src"), os.path.join(work, "assay"))
    bad = 0
    for k in range(count):
        text = program(seed + k)
        script = os.path.join(work, "f.as")
        open(script, "w").write(text)
        ran = subprocess.run([runner, script], capture_output=True, text=True)
        got = ran.stdout
        src = os.path.join(work, "f.mettle")
        open(src, "w").write(prelude + text)
        built = subprocess.run(
            ["mettle", "--build", src, "-I", work, "-I", os.path.join(root, "tests/host"),
             "-o", os.path.join(work, "f")], capture_output=True, text=True)
        if built.returncode != 0:
            want = "Mettle refused:\n" + built.stdout + built.stderr
        else:
            want = subprocess.run([os.path.join(work, "f")], capture_output=True,
                                  text=True).stdout
        if built.returncode != 0 and ran.returncode == 1:
            continue
        if got != want:
            bad += 1
            keep = os.path.join(work, "finding_{}".format(seed + k))
            os.makedirs(keep)
            open(os.path.join(keep, "f.as"), "w").write(text)
            open(os.path.join(keep, "assay.out"), "w").write(got)
            open(os.path.join(keep, "mettle.out"), "w").write(want)
            print("seed {} differs, kept in {}".format(seed + k, keep))
    print("{} programs, {} differ".format(count, bad))


main()
