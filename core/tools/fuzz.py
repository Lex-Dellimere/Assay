#!/usr/bin/env python3
# random program fuzzer for the assay tool: python3 fuzz.py COUNT SEED
import collections
import copy
import itertools
import os
import random
import re
import subprocess
import sys
import threading
import time
from concurrent.futures import ThreadPoolExecutor

CORE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = '/tmp/claude-1000/assay-fuzz'
SOURCE = os.path.join(CORE, 'build/linux/release/assay')
if not os.path.exists(SOURCE):
    SOURCE = os.path.join(CORE, 'build/linux/debug/assay')
BIN = os.path.join(OUT, 'assay_%d' % os.getpid())
WORK = os.path.join(OUT, 'work')
TIMEOUT = 20
MAXV = 2 ** 63 - 2
STEP_LIMIT = 3000000
SHRINK_SECONDS = int(os.environ.get('SHRINK_SECONDS', '90'))

NUM_KINDS = {'num', 'name', 'len', 'bytes', 'bin', 'neg', 'inv', 'wrap', 'clamp', 'call'}
TEST_KINDS = {'cmp', 'and', 'or', 'not', 'truth'}
BITS_KINDS = {'hex', 'text'}
EXPR_KINDS = NUM_KINDS | TEST_KINDS | BITS_KINDS
CMP_OPS = ['=', '/=', '<', '<=', '>', '>=']
DEF_WORDS = ['calc', 'mix', 'fold', 'step', 'pick', 'sum', 'scale', 'mask', 'span', 'gauge']


class Dom(Exception):
    pass


class Ret(Exception):
    def __init__(self, value):
        Exception.__init__(self)
        self.value = value


def lit(v, fmt=None):
    if v < 0:
        return ['neg', ['num', -v, fmt or 'd']]
    return ['num', v, fmt or 'd']


def within(iv, lim):
    return -lim <= iv[0] and iv[1] <= lim


def mag(x):
    return max(abs(x[1][0]), abs(x[1][1]))


def union(a, b):
    return (min(a[0], b[0]), max(a[1], b[1]))


def sbits(iv):
    k = iv[1].bit_length()
    if iv[0] < 0:
        k = max(k, (~iv[0]).bit_length())
    return k


def ivop(op, a, b):
    if op == '+':
        return (a[0] + b[0], a[1] + b[1])
    if op == '-':
        return (a[0] - b[1], a[1] - b[0])
    if op == '*':
        c = [x * y for x in a for y in b]
        return (min(c), max(c))
    if op == '/':
        return (a[0] // b[1], a[1] // b[0])
    if op == 'mod':
        return (0, min(a[1], b[1] - 1))
    if op == '<<':
        c = [x << k for x in a for k in b]
        return (min(c), max(c))
    if op == '>>':
        c = [x >> k for x in a for k in b]
        return (min(c), max(c))
    if a[0] >= 0 and b[0] >= 0:
        k = max(a[1].bit_length(), b[1].bit_length())
        if op == '&':
            return (0, min(a[1], b[1]))
        if op == '|':
            return (max(a[0], b[0]), (1 << k) - 1)
        return (0, (1 << k) - 1)
    if op == '&':
        if a[0] >= 0:
            return (0, a[1])
        if b[0] >= 0:
            return (0, b[1])
    k = max(sbits(a), sbits(b))
    return (-(1 << k), (1 << k) - 1)


# generator

class Gen:
    def __init__(self, rng):
        self.rng = rng
        self.lim = rng.choice([2 ** 12, 2 ** 24, 2 ** 40, 2 ** 62, MAXV, 2 ** 62, 2 ** 31])
        self.defs = []
        self.counter = 0
        self.rets = []
        self.bits = None
        self.avoid = rng.random() < float(os.environ.get('FUZZ_AVOID', '0.6'))
        self.bool_names = []

    def fresh(self, prefix):
        self.counter += 1
        if self.avoid:
            prefix = {'x': 'val', 't': 'tab', 'r': 'sel', 'b': 'nb', 'a': 'acc', 'i': 'idx',
                      'p': 'piece', 'f': 'flag'}.get(prefix, prefix)
        return '%s%d' % (prefix, self.counter)

    def fmt(self):
        return self.rng.choice(['d', 'd', 'd', 'd', 'x', 'b', 'xu'])

    def num(self, v):
        return (lit(v, self.fmt()), (v, v))

    def interesting(self, lim):
        r = self.rng
        t = r.random()
        if t < 0.35:
            v = r.choice([0, 1, 1, 2, 3, 4, 5, 7, 8, 10, 15, 16, 31, 32, 63, 100, 255, 256])
        elif t < 0.5:
            v = r.choice([1000, 4095, 4096, 65535, 65536, 2 ** 31 - 1, 2 ** 32 - 1])
        elif t < 0.7:
            k = r.randint(1, 62)
            v = r.choice([1 << k, (1 << k) - 1, (1 << k) + 1])
        else:
            v = r.randint(0, 2 ** r.randint(1, 40))
        if r.random() < 0.06:
            v = r.choice([MAXV, MAXV - 1, 2 ** 62, 2 ** 62 - 1, 2 ** 62 + 1, 2 ** 63 - 3])
        if r.random() < 0.25:
            v = -v
        while abs(v) > lim:
            v = v // 2
        return v

    def atom(self, scope, lim):
        r = self.rng
        names = list(scope)
        if names and r.random() < 0.65:
            n = r.choice(names)
            return (['name', n], scope[n])
        if self.bits and r.random() < 0.15:
            return (['len', self.bits['name']], (0, self.bits['maxbytes'] * 8))
        return self.num(self.interesting(lim))

    def fit(self, x, lim):
        e, iv = x
        lim = max(lim, 1)
        if within(iv, lim):
            return x
        r = self.rng
        if r.random() < 0.55:
            maxn = min(62, (lim + 1).bit_length() - 1)
            maxn = max(maxn, 1)
            n = r.randint(max(1, maxn - 8), maxn)
            if (1 << n) - 1 > lim:
                n = 1
            return (['wrap', e, n], (0, (1 << n) - 1))
        lo = r.choice([0, -lim, -(lim // 2), -(lim // 1000), 1, -1])
        lo = max(-lim, lo)
        hi = r.choice([lim, lim // 2, lim // 1000, 255, 1 << 20, 1])
        if self.avoid:
            hi = min(hi, 2 ** 31 - 1)
        hi = min(lim, max(hi, lo))
        a = min(max(iv[0], lo), hi)
        b = min(max(iv[1], lo), hi)
        return (['clamp', e, lit(lo), lit(hi)], (a, b))

    def nonneg(self, x, lim):
        if x[1][0] >= 0:
            return x
        r = self.rng
        t = r.random()
        if t < 0.4:
            n = r.randint(1, min(62, max(1, lim.bit_length() - 1)))
            return (['wrap', x[0], n], (0, (1 << n) - 1))
        if t < 0.7:
            hi = max(1, min(lim, max(x[1][1], 1) if r.random() < 0.5 else 2 ** r.randint(1, 30)))
            if self.avoid:
                hi = min(hi, 2 ** 31 - 1)
            return (['clamp', x[0], lit(0), lit(hi)], (0, min(max(x[1][1], 0), hi)))
        k = r.randint(1, min(40, max(1, lim.bit_length() - 1)))
        mask = (1 << k) - 1
        return (['bin', '&', x[0], lit(mask)], (0, mask))

    def positive(self, x, lim):
        if x[1][0] >= 1:
            return x
        r = self.rng
        t = r.random()
        if t < 0.4 or x[1][1] < 1:
            hi = r.choice([1, 2, 3, 7, 10, 255, 1000, 65536, 2 ** 20])
            hi = max(1, min(hi, lim))
            a = min(max(x[1][0], 1), hi)
            b = min(max(x[1][1], 1), hi)
            return (['clamp', x[0], lit(1), lit(hi)], (a, b))
        if t < 0.65 and x[1][0] >= 0 and x[1][1] < lim:
            return (['bin', '+', x[0], lit(1)], (x[1][0] + 1, x[1][1] + 1))
        if t < 0.85:
            k = r.randint(1, min(30, max(1, lim.bit_length() - 2)))
            mask = (1 << k) - 1
            return (['bin', '+', ['bin', '&', x[0], lit(mask)], lit(1)], (1, mask + 1))
        n = r.randint(1, min(20, max(1, lim.bit_length() - 1)))
        w = (['wrap', x[0], n], (0, (1 << n) - 1))
        return (['bin', '|', w[0], lit(1)], (1, (1 << n) - 1))

    def gen_shift(self, scope, kmax, depth):
        r = self.rng
        kmax = max(0, min(kmax, 62))
        if self.avoid:
            kmax = min(kmax, 31)
        t = r.random()
        if t < 0.4 or kmax == 0:
            v = r.randint(0, kmax) if r.random() < 0.7 else r.choice([0, kmax])
            return self.num(v)
        e = self.expr(scope, depth, self.lim)
        if t < 0.65:
            return (['clamp', e[0], lit(0), lit(kmax)],
                    (min(max(e[1][0], 0), kmax), min(max(e[1][1], 0), kmax)))
        if t < 0.85:
            j = 0
            while (1 << (j + 1)) - 1 <= kmax:
                j += 1
            if j == 0:
                return self.num(0)
            return (['bin', '&', e[0], lit((1 << j) - 1)], (0, (1 << j) - 1))
        j = 0
        while (1 << (j + 1)) - 1 <= kmax:
            j += 1
        if j == 0:
            return self.num(0)
        return (['wrap', e[0], j], (0, (1 << j) - 1))

    def combine(self, op, a, b, scope, depth, lim):
        if op in ('/', 'mod'):
            a = self.nonneg(a, lim)
            b = self.positive(b, lim)
        if op in ('<<', '>>'):
            if op == '<<':
                m = max(1, mag(a))
                while (lim // m) < 1:
                    a = self.fit(a, max(1, lim >> 8))
                    m = max(1, mag(a))
                kmax = (lim // m).bit_length() - 1
            else:
                kmax = 31 if self.avoid else 62
            b = self.gen_shift(scope, kmax, depth)
        for _ in range(8):
            iv = ivop(op, a[1], b[1])
            if within(iv, lim):
                return (['bin', op, a[0], b[0]], iv)
            if op in ('+', '-'):
                a = self.fit(a, lim // 2)
                b = self.fit(b, lim // 2)
            elif op == '*':
                ma = mag(a)
                mb = mag(b)
                if ma >= mb:
                    a = self.fit(a, max(1, lim // max(1, mb)))
                else:
                    b = self.fit(b, max(1, lim // max(1, ma)))
            elif op == '<<':
                a = self.fit(a, max(1, lim >> max(1, b[1][1])))
            elif op in ('/', 'mod'):
                a = self.nonneg(self.fit(a, lim), lim)
            else:
                a = self.fit(a, lim)
                b = self.fit(b, lim)
        a = self.num(1)
        b = self.num(1)
        return (['bin', '+', a[0], b[0]], (2, 2))

    def to_range(self, x, lo, hi):
        if lo <= x[1][0] and x[1][1] <= hi:
            return x
        r = self.rng
        if lo == 0 and hi >= 1 and hi & (hi + 1) == 0 and r.random() < 0.5:
            n = hi.bit_length()
            return (['wrap', x[0], n], (0, hi))
        a = min(max(x[1][0], lo), hi)
        b = min(max(x[1][1], lo), hi)
        return (['clamp', x[0], lit(lo), lit(hi)], (a, b))

    def call(self, scope, depth, lim):
        d = self.rng.choice(self.defs)
        args = []
        for (lo, hi) in d['ranges']:
            e = self.expr(scope, depth - 1, lim)
            args.append(self.to_range(e, lo, hi)[0])
        return (['call', d['name'], args], d['ret'])

    def expr(self, scope, depth, lim):
        r = self.rng
        if depth <= 0 or r.random() < 0.2:
            return self.atom(scope, lim)
        ops = ['+', '+', '+', '-', '-', '*', '*', '/', 'mod', '<<', '>>', '&', '&', '|', '^']
        t = r.random()
        if t < 0.12:
            x = self.expr(scope, depth - 1, lim)
            return (['neg', x[0]], (-x[1][1], -x[1][0]))
        if t < 0.2:
            x = self.expr(scope, depth - 1, lim)
            return (['inv', x[0]], (-x[1][1] - 1, -x[1][0] - 1))
        if t < 0.34:
            x = self.expr(scope, depth - 1, lim)
            n = r.choice([1, 2, 3, 4, 5, 7, 8, 12, 16, 20, 31, 32, 40, 61, 62])
            return (['wrap', x[0], n], (0, (1 << n) - 1))
        if t < 0.46:
            x = self.expr(scope, depth - 1, lim)
            lo = r.choice([0, 0, 1, -1, -5, 10, -100, 255, -(2 ** 20)])
            hi = lo + r.choice([0, 1, 5, 100, 255, 65535, 2 ** 24, 2 ** 40])
            if self.avoid:
                hi = min(hi, 2 ** 31 - 1)
            hi = min(hi, lim)
            lo = max(lo, -lim)
            lo = min(lo, hi)
            a = min(max(x[1][0], lo), hi)
            b = min(max(x[1][1], lo), hi)
            return (['clamp', x[0], lit(lo, self.fmt()), lit(hi, self.fmt())], (a, b))
        if t < 0.54 and self.defs:
            return self.call(scope, depth, lim)
        a = self.expr(scope, depth - 1, lim)
        b = self.expr(scope, depth - 1, lim)
        return self.combine(r.choice(ops), a, b, scope, depth - 1, lim)

    def test(self, scope, depth):
        r = self.rng
        t = r.random()
        if self.bool_names and r.random() < 0.15:
            e = ['name', r.choice(self.bool_names)]
            return ['not', e] if r.random() < 0.3 else e
        if depth <= 0 or t < 0.55:
            a = self.expr(scope, 2, self.lim)
            if r.random() < 0.3:
                b = self.num(self.interesting(self.lim))
            else:
                b = self.expr(scope, 2, self.lim)
            return ['cmp', r.choice(CMP_OPS), a[0], b[0]]
        if t < 0.75:
            return ['and', self.test(scope, depth - 1), self.test(scope, depth - 1)]
        if t < 0.9:
            return ['or', self.test(scope, depth - 1), self.test(scope, depth - 1)]
        if t < 0.97:
            return ['not', self.test(scope, depth - 1)]
        return ['truth', r.random() < 0.5]

    # statements

    def small_expr(self, scope, hi_cap):
        e = self.expr(scope, 2, self.lim)
        return self.to_range(e, 0, hi_cap)

    def heads_for(self, iv):
        r = self.rng
        lo, hi = iv
        heads = []
        if hi < lo:
            return [['other']]
        size = hi - lo + 1
        if size <= 14 and r.random() < 0.75:
            i = lo
            while i <= hi:
                step = r.choice([1, 1, 1, 2, 3])
                if step == 1 or i == hi:
                    heads.append(['val', lit(i, self.fmt())])
                    i += 1
                else:
                    j = min(i + step - 1, hi)
                    heads.append(['range', lit(i, self.fmt()), lit(j, self.fmt())])
                    i = j + 1
            if r.random() < 0.25:
                v = r.randint(lo, hi)
                heads.insert(0, ['val', lit(v)])
            if r.random() < 0.55:
                heads.append(['other'])
            return heads
        cuts = sorted(set([lo, hi] + [self.cut(lo, hi) for _ in range(r.randint(0, 3))]))
        for k in range(len(cuts) - 1):
            a = cuts[k]
            b = cuts[k + 1] - 1 if k + 2 < len(cuts) else cuts[k + 1]
            if b < a:
                b = a
            heads.append(['range', lit(a, self.fmt()), lit(b, self.fmt())])
        if r.random() < 0.3:
            heads.insert(0, ['val', lit(self.cut(lo, hi))])
        heads.append(['other'])
        return heads

    def cut(self, lo, hi):
        r = self.rng
        if r.random() < 0.5:
            return r.randint(lo, hi)
        span = hi - lo
        k = r.randint(0, max(0, span.bit_length()))
        return min(hi, lo + (1 << k))

    def row_value(self, scope, can, depth):
        r = self.rng
        t = r.random()
        if t < 0.7 or depth <= 0:
            x = self.expr(scope, 2, self.lim)
            return [['expr', x[0]]], x[1]
        if t < 0.88:
            s2 = dict(scope)
            x1 = self.expr(scope, 2, self.lim)
            name = self.fresh('r')
            s2[name] = x1[1]
            x2 = self.expr(s2, 2, self.lim)
            return [['bind', name, x1[0]], ['expr', x2[0]]], x2[1]
        t2, iv = self.table(scope, can, True, depth - 1)
        return [['tab', t2]], iv

    def row_stmt(self, scope, can, depth, ctx):
        r = self.rng
        t = r.random()
        if t < 0.25:
            return [['nothing']]
        if t < 0.45:
            x = self.expr(scope, 2, self.lim)
            self.rets.append(x[1])
            return [['ret', x[0]]]
        if t < 0.8 and can:
            n = r.choice(sorted(can))
            x = self.expr(scope, 2, self.lim)
            scope[n] = x[1]
            return [['bind', n, x[0]]]
        if t < 0.9 and depth > 0:
            t2, _ = self.table(scope, can, False, depth - 1)
            return [['tab', t2]]
        if depth > 0 and ctx['loops'] < 2:
            return self.loop(scope, can, depth - 1, ctx)
        return [['nothing']]

    def table(self, scope, can, value, depth, ctx=None):
        r = self.rng
        ctx = ctx or {'loops': 0, 'mult': 1}
        form = r.choices(['num', 'bool', 'tests'], [5, 2, 3])[0]
        if form == 'num':
            s = self.expr(scope, 2, self.lim)
            if s[1][1] - s[1][0] > 40 and r.random() < 0.6:
                if r.random() < 0.5:
                    k = r.randint(1, 3)
                    mask = (1 << k) - 1
                    s = (['bin', '&', s[0], lit(mask)], (0, mask))
                else:
                    lo = r.randint(-3, 3)
                    hi = lo + r.randint(1, 8)
                    s = self.to_range(s, lo, hi)
            subject = s[0]
            heads = self.heads_for(s[1])
        elif form == 'bool':
            subject = self.test(scope, 2)
            heads = r.choice([[['yes'], ['no']], [['no'], ['yes']], [['yes'], ['other']],
                              [['no'], ['other']]])
        else:
            subject = None
            heads = []
            for _ in range(r.randint(1, 3)):
                heads.append(['test', self.test(scope, 2)])
            if r.random() < 0.05:
                t0 = self.test(scope, 1)
                heads = [['test', t0], ['test', ['not', t0]]]
            else:
                heads.append(['other'])
        bind_new = None
        if not value and r.random() < 0.15 and heads[-1][0] in ('other', 'no', 'yes') and \
                (heads[-1][0] == 'other' or len(heads) == 2):
            bind_new = self.fresh('b')
        rows = []
        results = []
        ivs = None
        for h in heads:
            rs = dict(scope)
            rc = set(can)
            if value:
                body, iv = self.row_value(rs, rc, depth)
                ivs = iv if ivs is None else union(ivs, iv)
                rows.append(['row'] + h + [body])
                continue
            if bind_new:
                x = self.expr(rs, 2, self.lim)
                body = [['bind', bind_new, x[0]]]
                rs[bind_new] = x[1]
                results.append(rs)
                rows.append(['row'] + h + [body])
                continue
            body = self.row_stmt(rs, rc, depth, ctx)
            falls = not (body[0][0] == 'ret')
            if falls:
                results.append(rs)
            rows.append(['row'] + h + [body])
        node = ['table', subject, [self.pad_row(x) for x in rows]]
        if value:
            return node, ivs
        if not results:
            results = [dict(scope)]
        for n in list(scope):
            iv = results[0][n]
            for rs in results[1:]:
                iv = union(iv, rs[n])
            scope[n] = iv
        if bind_new:
            iv = results[0][bind_new]
            for rs in results[1:]:
                iv = union(iv, rs[bind_new])
            scope[bind_new] = iv
            can.add(bind_new)
        return node, scope

    def pad_row(self, row):
        # a row is ['row', kind, a, b, body]; heads have 1 to 2 extra parts
        kind = row[1]
        body = row[-1]
        if kind in ('val', 'test'):
            return ['row', kind, row[2], None, body]
        if kind == 'range':
            return ['row', kind, row[2], row[3], body]
        return ['row', kind, None, None, body]

    def loop(self, scope, can, depth, ctx, force=None):
        r = self.rng
        mult = ctx['mult']
        kinds = ['for', 'for', 'rep']
        if self.bits:
            b = self.bits
            if (b['maxbytes'] * 8 // b['width']) * mult <= 3000:
                kinds += ['bits', 'bits', 'bits']
        kind = force or r.choice(kinds)
        pre = []
        var = None
        var_iv = None
        header = None
        if kind == 'for':
            lo_x, hi_x = self.loop_bounds(scope)
            K = max(0, hi_x[1][1] - lo_x[1][0] + 1)
            var = self.fresh('i')
            var_iv = (lo_x[1][0], max(lo_x[1][0], hi_x[1][1]))
            header = ['for', var, lo_x[0], hi_x[0]]
        elif kind == 'rep':
            c = self.rng.choice([0, 1, 2, 3, 5, 8, 10, 20, 40, 100])
            if r.random() < 0.5:
                cx = self.num(c)
            else:
                cx = self.to_range(self.expr(scope, 2, self.lim), 0, c)
            K = cx[1][1]
            header = ['rep', cx[0]]
        else:
            b = self.bits
            K = b['maxbytes'] * 8 // b['width']
            var = self.fresh('p')
            var_iv = (0, (1 << b['width']) - 1)
            header = ['bits', var, b['name'], b['width'], b['order']]
        while K * mult > 1500 and K > 1 and kind != 'bits':
            K = max(1, K // 4)
            if kind == 'for':
                lo_x = self.num(1)
                hi_x = self.num(K)
                var_iv = (1, K)
                header = ['for', var, lo_x[0], hi_x[0]]
            else:
                cx = self.num(K)
                header = ['rep', cx[0]]
        cands = [n for n in sorted(can) if n in scope]
        carried = []
        want = r.choice([1, 1, 1, 2])
        for _ in range(want):
            if cands and r.random() < 0.4:
                n = cands.pop(r.randrange(len(cands)))
                init_iv = scope[n]
            else:
                n = self.fresh('a')
                init = self.expr({}, 1, self.lim) if r.random() < 0.15 else self.num(
                    r.choice([0, 0, 0, 1, 2, -1, 100, 255]))
                pre.append(['bind', n, init[0]])
                scope[n] = init[1]
                can.add(n)
                init_iv = init[1]
            mode = r.choice(['add', 'add', 'wrap', 'clamp', 'wrap'])
            carried.append({'name': n, 'mode': mode, 'init': init_iv})
        bscope = dict(scope)
        for c in carried:
            n = c['name']
            if c['mode'] == 'add':
                bscope.pop(n, None)
            elif c['mode'] == 'wrap':
                w = r.choice([1, 3, 8, 8, 16, 16, 24, 32, 40, 62])
                c['w'] = w
                c['inv'] = union(c['init'], (0, (1 << w) - 1))
                bscope[n] = c['inv']
            else:
                lo = r.choice([0, -100, 5, -1, -2 ** 20])
                hi = lo + r.choice([0, 1, 255, 1000, 2 ** 20, 2 ** 40])
                if self.avoid:
                    hi = min(hi, 2 ** 31 - 1)
                hi = min(hi, self.lim)
                c['lo'] = lo
                c['hi'] = hi
                c['inv'] = union(c['init'], (lo, hi))
                bscope[n] = c['inv']
        if var:
            bscope[var] = var_iv
        bcan = set()
        body = []
        sub = {'loops': ctx['loops'] + 1, 'mult': mult * max(1, K)}
        for _ in range(r.choice([0, 0, 1, 1, 2])):
            body += self.stmt(bscope, bcan, depth - 1, sub)
        for c in carried:
            n = c['name']
            body_stmt, inv = self.update(c, bscope, K, var, depth)
            body += body_stmt
            c['inv'] = inv
            bscope[n] = inv
        for c in carried:
            scope[c['name']] = c['inv']
            can.add(c['name'])
        header.append(body)
        return pre + [header]

    def loop_bounds(self, scope):
        r = self.rng
        t = r.random()
        if t < 0.4:
            lo = r.choice([0, 1, 1, 2, -2])
            hi = lo + r.choice([0, 1, 2, 3, 5, 10, 12, 30])
            return self.num(lo), self.num(hi)
        if t < 0.5:
            return self.num(r.randint(3, 9)), self.num(r.randint(-1, 4))
        names = [n for n in scope if scope[n][0] >= 0 and scope[n][1] <= 200]
        if names and t < 0.75:
            n = r.choice(names)
            return self.num(r.choice([0, 1])), (['name', n], scope[n])
        cap = r.choice([3, 8, 20, 100])
        e = self.to_range(self.expr(scope, 2, self.lim), 0, cap)
        return self.num(r.choice([0, 1])), e

    def update(self, c, bscope, K, var, depth):
        r = self.rng
        n = c['name']
        ref = (['name', n], bscope.get(n, c['init']))
        cond = r.random() < 0.2
        if c['mode'] == 'add':
            sc = {k: v for k, v in bscope.items() if k != n}
            e = self.expr(sc, 2, self.lim)
            k = max(1, K)
            room = max(1, (self.lim - mag((None, c['init']))) // k)
            e = self.fit(e, room)
            sign = '+' if r.random() < 0.8 else '-'
            if sign == '+':
                add = e[1]
            else:
                add = (-e[1][1], -e[1][0])
            node = ['bind', n, ['bin', sign, ['name', n], e[0]]]
            if cond:
                add = union(add, (0, 0))
            lo0, hi0 = c['init']
            inv = (min(lo0, lo0 + k * add[0]), max(hi0, hi0 + k * add[1]))
            if cond:
                return [self.cond_update(node, bscope)], inv
            return [node], inv
        base_e = self.expr(bscope, 2, self.lim)
        op = r.choice(['+', '-', '*', '^', '|', '&', '<<', '>>', '+', '+'])
        x = self.combine(op, ref, base_e, bscope, 1, self.lim)
        if c['mode'] == 'wrap':
            w = c['w']
            val = ['wrap', x[0], w]
        else:
            val = ['clamp', x[0], lit(c['lo']), lit(c['hi'])]
        node = ['bind', n, val]
        if cond:
            return [self.cond_update(node, bscope)], c['inv']
        return [node], c['inv']

    def cond_update(self, node, bscope):
        r = self.rng
        if r.random() < 0.5:
            t = self.test(bscope, 1)
            return ['tab', ['table', t, [['row', 'yes', None, None, [node]],
                                         ['row', 'no', None, None, [['nothing']]]]]]
        t = self.test(bscope, 1)
        return ['tab', ['table', None, [['row', 'test', t, None, [node]],
                                        ['row', 'other', None, None, [['nothing']]]]]]

    def stmt(self, scope, can, depth, ctx):
        r = self.rng
        opts = [('bind', 5), ('bindt', 1.5), ('tab', 1.5), ('loop', 3)]
        if can:
            opts.append(('rebind', 1.5))
        t = r.choices([o[0] for o in opts], [o[1] for o in opts])[0]
        if depth <= 0 and t in ('bindt', 'tab', 'loop'):
            t = 'bind'
        if t == 'loop' and ctx['loops'] >= 2:
            t = 'bind'
        if t == 'bind':
            x = self.expr(scope, r.choice([2, 2, 3]), self.lim)
            n = self.fresh('x')
            scope[n] = x[1]
            can.add(n)
            return [['bind', n, x[0]]]
        if t == 'rebind':
            n = r.choice(sorted(can))
            x = self.expr(scope, 3, self.lim)
            scope[n] = x[1]
            return [['bind', n, x[0]]]
        if t == 'bindt':
            node, iv = self.table(scope, can, True, depth - 1, ctx)
            n = self.fresh('t')
            scope[n] = iv
            can.add(n)
            return [['bindt', n, node]]
        if t == 'tab':
            node, _ = self.table(scope, can, False, depth - 1, ctx)
            return [['tab', node]]
        return self.loop(scope, can, depth - 1, ctx)

    def tail(self, scope, can, depth):
        r = self.rng
        if r.random() < 0.25:
            node, iv = self.table(scope, can, True, depth - 1)
            return ['tab', node], iv
        x = self.expr(scope, r.choice([2, 2, 3]), self.lim)
        return ['expr', x[0]], x[1]

    # definitions

    def pick_range(self):
        r = self.rng
        t = r.random()
        if t < 0.2:
            lo, hi = 0, r.choice([1, 3, 7, 9, 10, 15, 31, 100, 255])
        elif t < 0.33:
            lo, hi = 0, r.choice([1000, 4095, 65535, 65536, 100000])
        elif t < 0.45:
            lo, hi = 0, r.choice([2 ** 32 - 1, 2 ** 31 - 1, 2 ** 40, 2 ** 48 - 1])
        elif t < 0.65:
            lo = -r.choice([1, 5, 100, 128, 1000, 2 ** 15, 2 ** 31])
            hi = r.choice([0, 5, 100, 127, 1000, 2 ** 15 - 1, 2 ** 31 - 1])
        elif t < 0.78:
            lo = r.randint(1, 50)
            hi = lo + r.randint(0, 30)
        elif t < 0.84:
            lo = hi = r.randint(-3, 9)
        elif t < 0.9:
            hi = r.choice([2 ** 20, 2 ** 40, 2 ** 61])
            lo = -hi
        else:
            lo = -(2 ** r.randint(20, 62))
            hi = 2 ** r.randint(20, 62) - 1
        if r.random() < 0.06:
            lo, hi = r.choice([(-MAXV, MAXV), (0, MAXV), (MAXV - 3, MAXV), (-MAXV, -MAXV + 3),
                               (-2 ** 62, 2 ** 62 - 1), (-2 ** 62, 2 ** 62), (0, 2 ** 62)])
        lim = self.lim
        lo = max(lo, -lim)
        hi = min(hi, lim)
        if hi < lo:
            hi = lo
        return lo, hi

    def wheres(self, p, lo, hi):
        r = self.rng
        P = ['name', p]
        ge = ['cmp', '>=', P, lit(lo)]
        le = ['cmp', '<=', P, lit(hi)]
        t = r.random()
        if lo == hi and t < 0.4:
            return [['cmp', '=', P, lit(lo)]]
        if t < 0.4:
            return [['and', ge, le]]
        if t < 0.6:
            return [ge, le]
        if t < 0.7:
            return [le, ge]
        if t < 0.85:
            return [['and', ['cmp', '<=', lit(lo), P], le]]
        return [['and', ['cmp', '>', P, lit(lo - 1)], ['cmp', '<', P, lit(hi + 1)]]]

    def gen_def(self, idx):
        r = self.rng
        name = '%s%d' % (r.choice(DEF_WORDS), idx)
        params = []
        ranges = []
        wheres = []
        scope = {}
        meta = {'kind': 'num'}
        names = r.sample(['a', 'b', 'c', 'n', 'm', 'k', 'x', 'y', 'w', 'q'], 3)
        self.bits = None
        if r.random() < 0.3:
            width = r.choice([1, 2, 4, 8, 8, 8, 16, 16, 16, 32, 32])
            if r.random() < 0.03:
                width = r.choice([3, 12, 24])
            order = None
            if width > 8:
                order = r.choice(['big', 'little']) if width % 8 == 0 else 'big'
            elif r.random() < 0.15:
                order = 'big'
            unit = width // gcd(width, 8)
            maxb = unit * r.choice([1, 2, 3, 4, 8, 16]) if unit > 1 else r.choice(
                [1, 2, 4, 8, 16, 64, 100, 1500])
            dname = r.choice(['data', 'd', 'bytes_in'])
            self.bits = {'name': dname, 'width': width, 'order': order, 'maxbytes': maxb,
                         'unit': unit}
            meta = {'kind': 'bits', 'bits': self.bits}
            params.append(dname)
            ranges.append(None)
            len_e = ['len', dname]
            w1 = ['cmp', '<=', len_e, ['bytes', lit(maxb)]]
            if width > 8 or 8 % width or r.random() < 0.3:
                w2 = ['cmp', '=', ['bin', 'mod', len_e, lit(width)], lit(0)]
                if r.random() < 0.5:
                    wheres.append(['and', w1, w2])
                else:
                    wheres += [w1, w2]
            else:
                wheres.append(w1)
            nparams = r.choice([0, 0, 1, 2])
        else:
            nparams = r.choice([1, 2, 2, 3])
        for p in names[:nparams]:
            lo, hi = self.pick_range()
            params.append(p)
            ranges.append((lo, hi))
            scope[p] = (lo, hi)
            wheres += self.wheres(p, lo, hi)
        self.rets = []
        can = set()
        for p in params:
            if scope.get(p) and not self.avoid and r.random() < 0.08:
                can.add(p)
        body = []
        ctx = {'loops': 0, 'mult': 1}
        self.bool_names = []
        for _ in range(r.choice([1, 2, 2, 3, 3, 4, 5, 6])):
            if r.random() < 0.12:
                n = self.fresh('f')
                body.append(['bind', n, self.test(scope, 2)])
                self.bool_names.append(n)
                continue
            body += self.stmt(scope, can, 3, ctx)
        if self.bits and not any(s[0] == 'bits' for s in body) and r.random() < 0.7:
            body += self.loop_forced_bits(scope, can, ctx)
        last, iv = self.tail(scope, can, 2)
        body.append(last)
        for x in self.rets:
            iv = union(iv, x)
        d = {'name': name, 'params': params, 'ranges': ranges, 'ret': iv, 'kind': meta['kind']}
        node = ['def', name, params, wheres, body, meta]
        self.bits = None
        return node, d

    def loop_forced_bits(self, scope, can, ctx):
        if ctx['mult'] * self.bits['maxbytes'] * 8 // self.bits['width'] > 3000:
            return []
        return self.loop(scope, can, 2, ctx, 'bits')

    # program

    def build(self):
        r = self.rng
        defs = []
        ndefs = r.choice([1, 1, 2, 2, 3])
        for i in range(ndefs):
            node, d = self.gen_def(i + 1)
            defs.append(node)
            if d['kind'] == 'num':
                self.defs.append(d)
            d['node'] = node
            self.all_defs = getattr(self, 'all_defs', []) + [d]
        top = []
        return ['prog', defs, top, {}]


def gcd(a, b):
    while b:
        a, b = b, a % b
    return a


# emitter

def level(e):
    k = e[0]
    if k == 'bin':
        return 4 if e[1] in ('+', '-', '|', '^') else 5
    if k in ('wrap', 'clamp'):
        return 3
    if k == 'cmp':
        return 2
    if k == 'not':
        return 1
    if k == 'and':
        return 0
    if k == 'or':
        return -1
    return 6


def lit_text(v, fmt):
    if fmt == 'x':
        return '0x%x' % v
    if fmt == 'b':
        return '0b%s' % bin(v)[2:]
    if fmt == 'xu':
        s = '%x' % v
        if len(s) > 4:
            parts = []
            while s:
                parts.append(s[-4:])
                s = s[:-4]
            s = '_'.join(reversed(parts))
        return '0x' + s
    return str(v)


def emit(e, need, rng):
    s = emit_raw(e, rng)
    lv = level(e)
    if lv < need or (lv < 6 and rng is not None and rng.random() < 0.1):
        return '(' + s + ')'
    return s


def emit_raw(e, rng):
    k = e[0]
    if k == 'num':
        return lit_text(e[1], e[2])
    if k == 'name':
        return e[1]
    if k == 'len':
        return 'len(%s)' % e[1]
    if k == 'bytes':
        return emit(e[1], 6, rng) + ' bytes'
    if k == 'truth':
        return 'yes' if e[1] else 'no'
    if k == 'hex':
        return 'hex "%s"' % e[1]
    if k == 'text':
        return '"%s"' % e[1]
    if k == 'bin':
        lv = level(e)
        return '%s %s %s' % (emit(e[2], lv, rng), e[1], emit(e[3], lv + 1, rng))
    if k == 'neg':
        s = emit(e[1], 6, rng)
        if s.startswith('-'):
            s = ' ' + s
        return '-' + s
    if k == 'inv':
        return '~' + emit(e[1], 6, rng)
    if k == 'wrap':
        return '%s wrap %d' % (emit(e[1], 3, rng), e[2])
    if k == 'clamp':
        return '%s clamp %s..%s' % (emit(e[1], 3, rng), emit(e[2], 4, rng), emit(e[3], 4, rng))
    if k == 'call':
        return '%s(%s)' % (e[1], ', '.join(emit(a, -1, rng) for a in e[2]))
    if k == 'cmp':
        return '%s %s %s' % (emit(e[2], 3, rng), e[1], emit(e[3], 3, rng))
    if k == 'not':
        return 'not ' + emit(e[1], 1, rng)
    if k == 'and':
        return '%s and %s' % (emit(e[1], 0, rng), emit(e[2], 1, rng))
    if k == 'or':
        return '%s or %s' % (emit(e[1], -1, rng), emit(e[2], 0, rng))
    raise ValueError(k)


def inline_ok(body):
    if len(body) != 1:
        return False
    return body[0][0] in ('expr', 'ret', 'nothing', 'bind')


def emit_table(t, ind, out, rng, head):
    pad = '    ' * ind
    subj = ''
    if t[1] is not None:
        subj = ' ' + emit(t[1], -1, rng)
    out.append(pad + head + 'table' + subj)
    for row in t[2]:
        kind = row[1]
        if kind == 'val':
            left = emit(row[2], -1, rng)
        elif kind == 'range':
            left = '%s..%s' % (emit(row[2], 3, rng), emit(row[3], 3, rng))
        elif kind == 'test':
            left = emit(row[2], -1, rng)
        elif kind == 'yes':
            left = 'yes'
        elif kind == 'no':
            left = 'no'
        else:
            left = 'otherwise'
        body = row[4]
        if inline_ok(body):
            tmp = []
            emit_stmts(body, 0, tmp, rng)
            out.append('%s    %s -> %s' % (pad, left, tmp[0]))
        else:
            out.append('%s    %s ->' % (pad, left))
            emit_stmts(body, ind + 2, out, rng)


def emit_stmts(stmts, ind, out, rng):
    pad = '    ' * ind
    for s in stmts:
        k = s[0]
        if k == 'bind':
            out.append('%s%s = %s' % (pad, s[1], emit(s[2], -1, rng)))
        elif k == 'bindt':
            emit_table(s[2], ind, out, rng, s[1] + ' = ')
        elif k == 'tab':
            emit_table(s[1], ind, out, rng, '')
        elif k == 'for':
            out.append('%sfor %s in %s..%s' % (pad, s[1], emit(s[2], 3, rng), emit(s[3], 3, rng)))
            emit_stmts(s[4], ind + 1, out, rng)
        elif k == 'rep':
            out.append('%srepeat %s' % (pad, emit(s[1], 3, rng)))
            emit_stmts(s[2], ind + 1, out, rng)
        elif k == 'bits':
            order = (' ' + s[4]) if s[4] else ''
            out.append('%sfor %s in %s by %d%s' % (pad, s[1], s[2], s[3], order))
            emit_stmts(s[5], ind + 1, out, rng)
        elif k == 'ret':
            out.append('%sreturn %s' % (pad, emit(s[1], -1, rng)))
        elif k == 'nothing':
            out.append(pad + 'nothing')
        elif k == 'expr':
            out.append(pad + emit(s[1], -1, rng))
        elif k == 'print':
            out.append('%sprint %s' % (pad, ', '.join(emit(a, -1, rng) for a in s[1])))
        elif k == 'check':
            out.append('%scheck %s' % (pad, emit(s[1], -1, rng)))
        else:
            raise ValueError(k)


def emit_program(prog, seed=None):
    rng = random.Random(seed) if seed is not None else None
    out = []
    for d in prog[1]:
        out.append('%s(%s) =' % (d[1], ', '.join(d[2])))
        for w in d[3]:
            out.append('    where ' + emit(w, -1, rng))
        emit_stmts(d[4], 1, out, rng)
        out.append('')
    emit_stmts(prog[2], 0, out, rng)
    return '\n'.join(out) + '\n'


# evaluator

class Ev:
    def __init__(self, prog):
        self.defs = {d[1]: d for d in prog[1]}
        self.steps = 0

    def tick(self):
        self.steps += 1
        if self.steps > STEP_LIMIT:
            raise Dom('steps')

    def chk(self, v):
        if v < -2 ** 63 or v > 2 ** 63 - 1:
            raise Dom('overflow')
        return v

    def ev(self, e, env):
        self.tick()
        k = e[0]
        if k == 'num':
            return e[1]
        if k == 'name':
            return env[e[1]]
        if k == 'len':
            return 8 * len(env[e[1]])
        if k == 'bytes':
            return self.chk(self.ev(e[1], env) * 8)
        if k == 'truth':
            return e[1]
        if k == 'hex':
            return bytes.fromhex(e[1].replace(' ', ''))
        if k == 'text':
            return e[1].encode()
        if k == 'neg':
            return self.chk(-self.ev(e[1], env))
        if k == 'inv':
            return ~self.ev(e[1], env)
        if k == 'wrap':
            if not 1 <= e[2] <= 62:
                raise Dom('wrap width')
            return self.ev(e[1], env) % (1 << e[2])
        if k == 'clamp':
            x = self.ev(e[1], env)
            lo = self.ev(e[2], env)
            hi = self.ev(e[3], env)
            if lo > hi:
                raise Dom('clamp ends')
            return min(max(x, lo), hi)
        if k == 'bin':
            return self.binop(e[1], self.ev(e[2], env), self.ev(e[3], env))
        if k == 'cmp':
            a = self.ev(e[2], env)
            b = self.ev(e[3], env)
            op = e[1]
            if op == '=':
                return a == b
            if op == '/=':
                return a != b
            if op == '<':
                return a < b
            if op == '<=':
                return a <= b
            if op == '>':
                return a > b
            return a >= b
        if k == 'and':
            a = self.ev(e[1], env)
            b = self.ev(e[2], env)
            return a and b
        if k == 'or':
            a = self.ev(e[1], env)
            b = self.ev(e[2], env)
            return a or b
        if k == 'not':
            return not self.ev(e[1], env)
        if k == 'call':
            args = [self.ev(a, env) for a in e[2]]
            return self.call(e[1], args)
        raise ValueError(k)

    def binop(self, op, a, b):
        if op == '+':
            return self.chk(a + b)
        if op == '-':
            return self.chk(a - b)
        if op == '*':
            return self.chk(a * b)
        if op in ('/', 'mod'):
            if a < 0 or b < 1:
                raise Dom('division')
            return a // b if op == '/' else a % b
        if op in ('<<', '>>'):
            if not 0 <= b <= 62:
                raise Dom('shift')
            return self.chk(a << b) if op == '<<' else a >> b
        if op == '&':
            return a & b
        if op == '|':
            return a | b
        return a ^ b

    def call(self, name, args):
        d = self.defs[name]
        env = dict(zip(d[2], args))
        for w in d[3]:
            if not self.ev(w, env):
                raise Dom('where')
        try:
            return self.block(d[4], env)
        except Ret as r:
            return r.value

    def block(self, stmts, env):
        val = None
        for s in stmts:
            val = self.stmt(s, env)
        return val

    def stmt(self, s, env):
        self.tick()
        k = s[0]
        if k == 'bind':
            env[s[1]] = self.ev(s[2], env)
            return None
        if k == 'bindt':
            env[s[1]] = self.table(s[2], env)
            return None
        if k == 'tab':
            return self.table(s[1], env)
        if k == 'for':
            lo = self.ev(s[2], env)
            hi = self.ev(s[3], env)
            for v in range(lo, hi + 1):
                env[s[1]] = v
                self.block(s[4], env)
            return None
        if k == 'rep':
            n = self.ev(s[1], env)
            for _ in range(n):
                self.block(s[2], env)
            return None
        if k == 'bits':
            for v in pieces(env[s[2]], s[3], s[4]):
                env[s[1]] = v
                self.block(s[5], env)
            return None
        if k == 'ret':
            raise Ret(self.ev(s[1], env))
        if k == 'nothing':
            return None
        if k == 'expr':
            return self.ev(s[1], env)
        raise ValueError(k)

    def table(self, t, env):
        subj = None
        if t[1] is not None:
            subj = self.ev(t[1], env)
        for row in t[2]:
            kind = row[1]
            if kind == 'other':
                hit = True
            elif kind == 'val':
                hit = subj == self.ev(row[2], env)
            elif kind == 'range':
                hit = self.ev(row[2], env) <= subj <= self.ev(row[3], env)
            elif kind == 'test':
                hit = self.ev(row[2], env)
            elif kind == 'yes':
                hit = subj is True
            else:
                hit = subj is False
            if hit:
                return self.block(row[4], env)
        raise Dom('no row')


def pieces(data, width, order):
    bits = ''.join('{:08b}'.format(b) for b in data)
    if len(bits) % width:
        raise Dom('pieces')
    out = []
    for i in range(0, len(bits), width):
        chunk = bits[i:i + width]
        if order == 'little' and width % 8 == 0:
            raw = int(chunk, 2).to_bytes(width // 8, 'big')
            out.append(int.from_bytes(raw, 'little'))
        else:
            out.append(int(chunk, 2))
    return out


def show(v):
    if v is True:
        return 'yes'
    if v is False:
        return 'no'
    return str(v)


def expected_lines(prog):
    ev = Ev(prog)
    env = {}
    lines = []
    for s in prog[2]:
        ev.steps = 0
        if s[0] == 'bind':
            env[s[1]] = ev.ev(s[2], env)
        elif s[0] == 'check':
            try:
                ok = ev.ev(s[1], env)
            except Dom as x:
                lines.append(('check', 'dom:' + str(x)))
                continue
            if not ok:
                lines.append(('check', 'false'))
        elif s[0] == 'print':
            try:
                vals = [show(ev.ev(a, env)) for a in s[1]]
                lines.append(('print', ' '.join(vals)))
            except Dom as x:
                lines.append(('print', None, str(x)))
        else:
            raise ValueError(s[0])
    return lines


# top level lines

def hex_for(rng, nbytes):
    b = bytes(rng.choice([0, 1, 0x7f, 0x80, 0xff, rng.randrange(256)]) for _ in range(nbytes))
    parts = ['%02x' % x for x in b]
    sep = rng.choice([' ', '', ' '])
    s = sep.join(parts)
    if rng.random() < 0.3:
        s = s.upper()
    return s


def bits_arg(rng, bits):
    maxb = bits['maxbytes']
    unit = bits['unit']
    choices = [0, unit, maxb, unit * rng.randint(0, max(0, maxb // unit))]
    n = rng.choice(choices)
    n = min(n, maxb) // unit * unit
    if unit == 1 and 0 < n and rng.random() < 0.3:
        text = ''.join(rng.choice('abcxyz 0189_-+.,;:!?') for _ in range(n))
        return ['text', text]
    return ['hex', hex_for(rng, n)]


def arg_sets(rng, d):
    ranges = [r for r in d['ranges'] if r is not None]
    sets = []
    corners = [[lo, hi] if lo != hi else [lo] for lo, hi in ranges]
    combos = [[]]
    for c in corners:
        combos = [x + [v] for x in combos for v in c]
    rng.shuffle(combos)
    sets += combos[:6]
    for _ in range(rng.randint(1, 3)):
        sets.append([rng.randint(lo, hi) for lo, hi in ranges])
    mid = [(lo + hi) // 2 for lo, hi in ranges]
    sets.append(mid)
    for _ in range(2):
        pick = []
        for lo, hi in ranges:
            v = rng.choice([0, 1, -1, lo + 1, hi - 1])
            pick.append(min(max(v, lo), hi))
        sets.append(pick)
    return sets


def build_top(prog, gen, rng):
    top = []
    calls = []
    bits_bind = {}
    for d in gen.all_defs:
        for nums in arg_sets(rng, d):
            args = []
            it = iter(nums)
            for rg in d['ranges']:
                if rg is None:
                    node = bits_arg(rng, d['node'][5]['bits'])
                    if rng.random() < 0.2:
                        nm = 'blob%d' % (len(bits_bind) + 1)
                        bits_bind[nm] = node
                        top.append(['bind', nm, node])
                        node = ['name', nm]
                    args.append(node)
                else:
                    args.append(lit(next(it)))
            calls.append(['call', d['name'], args])
    rng.shuffle(calls)
    lines = []
    i = 0
    while i < len(calls):
        n = rng.choice([1, 2, 3])
        lines.append(['print', calls[i:i + n]])
        i += n
    g2 = Gen(rng)
    g2.lim = rng.choice([2 ** 12, 2 ** 40, MAXV])
    for _ in range(rng.choice([0, 1, 2, 3])):
        es = []
        for _ in range(rng.randint(1, 3)):
            if rng.random() < 0.25:
                es.append(g2.test({}, 2))
            else:
                es.append(g2.expr({}, 3, g2.lim)[0])
        lines.append(['print', es])
    ev = Ev(prog)
    checks = []
    for c in rng.sample(calls, min(len(calls), rng.choice([0, 1, 2]))):
        env = {}
        ev.steps = 0
        try:
            for s in top:
                if s[0] == 'bind':
                    env[s[1]] = ev.ev(s[2], env)
            v = ev.ev(c, env)
        except Dom:
            continue
        checks.append(['check', ['cmp', '=', c, lit(v)]])
    rng.shuffle(lines)
    prog[2] = top + checks + lines
    return prog


def edge_pair(rng):
    v = rng.choice([MAXV, MAXV - 1, MAXV - 2, 2 ** 62, 2 ** 62 - 1, 2 ** 62 + 1, 2 ** 31,
                    2 ** 32])
    big = lit(v) if rng.random() < 0.5 else lit(-v)
    small = lit(rng.choice([0, 1, 1, 2, 3, 7]))
    if rng.random() < 0.4:
        w = rng.choice([MAXV, MAXV - 1, 2 ** 62, 2 ** 62 - 1, 2 ** 32 - 1, 2 ** 31, 3, 5])
        other = lit(w) if rng.random() < 0.5 else lit(-w)
        mix = ['bin', rng.choice(['&', '|', '^', '&', '|']), big, other]
        return ['bin', rng.choice(['+', '-']), small, mix]
    op = rng.choice(['+', '-', '*', '+', '-', '<<', '>>', '&', '|', '^'])
    if rng.random() < 0.5:
        e = ['bin', op, big, small]
    else:
        e = ['bin', op, small, big]
    t = rng.random()
    if t < 0.15:
        e = ['neg', e]
    elif t < 0.3:
        e = ['inv', e]
    elif t < 0.4:
        e = ['bin', rng.choice(['+', '-']), e, lit(rng.choice([1, 2]))]
    return e


def edge_expr(rng, depth):
    if depth >= 2 and rng.random() < 0.5:
        return edge_pair(rng)
    pool = [MAXV, MAXV - 1, 2 ** 62, 2 ** 62 - 1, 2 ** 62 + 1, 2 ** 31, 2 ** 32 - 1, 1, 0, 2, 3,
            63, 62]
    if depth <= 0 or rng.random() < 0.3:
        v = rng.choice(pool)
        if rng.random() < 0.4:
            return ['neg', ['num', v, 'd']] if v else ['num', 0, 'd']
        return ['num', v, rng.choice(['d', 'x'])]
    t = rng.random()
    if t < 0.1:
        return ['neg', edge_expr(rng, depth - 1)]
    if t < 0.2:
        return ['inv', edge_expr(rng, depth - 1)]
    if t < 0.3:
        return ['wrap', edge_expr(rng, depth - 1), rng.choice([1, 31, 32, 61, 62])]
    if t < 0.4:
        lo = rng.choice([0, 1, -5])
        hi = rng.choice([1, 255, 2 ** 62, MAXV])
        return ['clamp', edge_expr(rng, depth - 1), lit(lo), lit(hi)]
    op = rng.choice(['+', '-', '*', '<<', '>>', '&', '|', '^', '/', 'mod', '+', '-'])
    return ['bin', op, edge_expr(rng, depth - 1), edge_expr(rng, depth - 1)]


def make_edge_program(seed, i):
    rng = random.Random('edge-%s-%d' % (seed, i))
    es = [edge_expr(rng, 2) for _ in range(rng.randint(1, 2))]
    return ['prog', [], [['print', es]], {}]


def make_program(seed, i):
    rng = random.Random('%s-%d' % (seed, i))
    gen = Gen(rng)
    prog = gen.build()
    build_top(prog, gen, rng)
    return prog, gen


# running

def run(cmd, timeout=TIMEOUT):
    try:
        p = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=timeout)
        return p.returncode, p.stdout
    except subprocess.TimeoutExpired as x:
        return 'timeout', (x.stdout or b'')


def count_nodes(prog, kinds):
    n = 0
    stack = [prog]
    while stack:
        x = stack.pop()
        if isinstance(x, list):
            if x and isinstance(x[0], str) and x[0] in kinds:
                n += 1
            stack.extend(y for y in x if isinstance(y, list))
    return n


ERR_LINE = re.compile(rb'^[^\n:]*:\d+:\d+: error: (.*)$', re.M)


def normalize_msg(m):
    m = m.decode('utf-8', 'replace')
    m = re.sub(r'^this can pass 63 bits:.*', 'this can pass 63 bits', m)
    m = re.sub(r"'[^']*'", "'X'", m)
    m = re.sub(r'\d+', 'N', m)
    return m


def first_error(out):
    m = ERR_LINE.search(out)
    if m:
        return normalize_msg(m.group(1))
    return None


def text_of(out):
    return out.decode('utf-8', 'replace')


def classify_bad(phase, rc, out):
    if rc == 'timeout':
        return phase + ':timeout', 'timeout'
    if isinstance(rc, int) and rc < 0:
        return phase + ':crash', 'signal %d' % -rc
    if b'assay is wrong here' in out:
        m = re.search(rb'assay is wrong here[^\n]*', out)
        return phase + ':wrong-here', normalize_msg(m.group(0))
    if isinstance(rc, int) and rc > 1:
        return phase + ':exit', 'status %d' % rc
    return None


def analyze(prog, path, tag, phases=('check', 'run', 'build', 'walk', 'steps'), expect=True):
    text = emit_program(prog, tag)
    with open(path, 'w') as f:
        f.write(text)
    res = {'text': text, 'refused': None, 'accepted': False, 'findings': [], 'log': []}
    outbase = path[:-3] + '_bin'

    def add(kind, detail, cmd, rc, out):
        res['findings'].append((kind, detail))

    def step(name, cmd):
        rc, out = run(cmd)
        res['log'].append((name, rc, out))
        bad = classify_bad(name, rc, out)
        if bad:
            add(bad[0], bad[1], name, rc, out)
        return rc, out, bad

    rc, out, bad = step('check', [BIN, 'check', path])
    if bad:
        return res
    if rc == 1:
        msg = first_error(out)
        if msg is None:
            add('check:noerror', 'exit 1 without an error line', 'check', rc, out)
            return res
        res['refused'] = msg
        return res
    res['accepted'] = True
    rrc = None
    rout = b''
    run_ok = False
    if 'run' in phases:
        rrc, rout, bad = step('run', [BIN, path])
        run_ok = not bad
        if run_ok and rrc != 0:
            run_ok = False
            detail = normalize_msg(rout[:200]) if rout else 'no output'
            add('run:fail', detail, 'run', rrc, rout)
        if run_ok and expect:
            compare_eval(prog, rout, add, rrc)
    if 'walk' in phases:
        wrc, wout, bad = step('walk', [BIN, 'walk', path])
        if not bad and wrc != 0:
            add('walk:fail', 'status %s' % wrc, 'walk', wrc, wout)
    if 'steps' in phases:
        step('steps', [BIN, 'steps', path])
    if 'build' in phases:
        brc, bout, bad = step('build', [BIN, 'build', path, '-o', outbase])
        if not bad and brc != 0:
            m = re.search(rb'error\[\w+\]: [^\n]*', bout)
            detail = normalize_msg(m.group(0)) if m else normalize_msg(bout[:200])
            add('build:fail', detail, 'build', brc, bout)
        elif not bad:
            xrc, xout, bad = step('built', [outbase])
            if not bad and run_ok and (xrc != rrc or xout != rout):
                add('diff:interp-built', 'status %s vs %s' % (rrc, xrc), 'built', xrc, xout)
    return res


def compare_eval(prog, rout, add, rrc):
    try:
        exp = expected_lines(prog)
    except Exception:
        return
    got = text_of(rout).split('\n')
    if got and got[-1] == '':
        got.pop()
    prints = [e for e in exp if e[0] == 'print']
    checks = [e for e in exp if e[0] == 'check']
    if checks:
        kind = 'eval:unsound' if checks[0][1].startswith('dom') else 'eval:check'
        add(kind, checks[0][1], 'run', rrc, rout)
        return
    if len(got) != len(prints):
        add('eval:count', 'lines %d vs %d' % (len(got), len(prints)), 'run', rrc, rout)
        return
    for g, e in zip(got, prints):
        if e[1] is None and e[2] == 'steps':
            return
        if e[1] is None:
            add('eval:unsound', 'evaluator domain error %s but the run printed' % e[2], 'run',
                rrc, rout)
            return
        if g != e[1]:
            add('eval:mismatch', 'printed %r expected %r' % (g, e[1]), 'run', rrc, rout)
            return


# shrinking

def positions(prog):
    out = []

    def walk(x, path):
        if isinstance(x, list):
            if x and isinstance(x[0], str):
                out.append((tuple(path), x))
            for i, y in enumerate(x):
                if isinstance(y, list):
                    walk(y, path + [i])

    walk(prog, [])
    return out


def get_at(prog, path):
    x = prog
    for i in path:
        x = x[i]
    return x


def expr_children(e):
    k = e[0]
    kids = []
    if k == 'bin':
        kids = [e[2], e[3]]
    elif k in ('neg', 'inv', 'not', 'bytes'):
        kids = [e[1]]
    elif k == 'wrap':
        kids = [e[1]]
    elif k == 'clamp':
        kids = [e[1], e[2], e[3]]
    elif k == 'call':
        kids = list(e[2])
    elif k == 'cmp':
        kids = [e[2], e[3]]
    elif k in ('and', 'or'):
        kids = [e[1], e[2]]
    return kids


def is_stmt_list(x):
    return isinstance(x, list) and all(isinstance(s, list) and s and isinstance(s[0], str)
                                       for s in x) and len(x) > 0


def candidates(prog):
    defs = prog[1]
    top = prog[2]
    for i in range(len(top) - 1, -1, -1):
        if top[i][0] == 'print' and len(top[i][1]) > 1:
            for j in range(len(top[i][1])):
                c = copy.deepcopy(prog)
                del c[2][i][1][j]
                yield c
        c = copy.deepcopy(prog)
        del c[2][i]
        yield c
    for i in range(len(defs) - 1, -1, -1):
        c = copy.deepcopy(prog)
        del c[1][i]
        yield c
    pos = positions(prog)
    stmt_kinds = {'bind', 'bindt', 'tab', 'for', 'rep', 'bits', 'ret', 'nothing', 'expr'}
    for path, node in pos:
        if node[0] == 'def':
            for j in range(len(node[3])):
                c = copy.deepcopy(prog)
                del get_at(c, path)[3][j]
                yield c
    for path, node in reversed(pos):
        k = node[0]
        if k in stmt_kinds and len(path) >= 1:
            parent = get_at(prog, path[:-1])
            if isinstance(parent, list) and len(parent) > 1 and not isinstance(parent[0], str):
                c = copy.deepcopy(prog)
                del get_at(c, path[:-1])[path[-1]]
                yield c
            body = None
            if k == 'for':
                body = node[4]
            elif k == 'rep':
                body = node[2]
            elif k == 'bits':
                body = node[5]
            if body is not None and isinstance(parent, list) and not isinstance(parent[0], str):
                c = copy.deepcopy(prog)
                pl = get_at(c, path[:-1])
                pl[path[-1]:path[-1] + 1] = copy.deepcopy(body)
                yield c
        if k == 'table':
            for j in range(len(node[2])):
                if len(node[2]) > 1:
                    c = copy.deepcopy(prog)
                    del get_at(c, path)[2][j]
                    yield c
        if k == 'row':
            if node[1] == 'range':
                c = copy.deepcopy(prog)
                r = get_at(c, path)
                r[1] = 'val'
                r[3] = None
                yield c
    for path, node in pos:
        k = node[0]
        if k not in EXPR_KINDS or k in BITS_KINDS:
            continue
        if k == 'num':
            for v in (0, 1, node[1] // 2):
                if v != node[1] and v >= 0:
                    c = copy.deepcopy(prog)
                    get_at(c, path)[1] = v
                    yield c
            continue
        kids = [x for x in expr_children(node) if (x[0] in NUM_KINDS) == (k in NUM_KINDS)]
        for kid in kids:
            c = copy.deepcopy(prog)
            parent = get_at(c, path[:-1])
            parent[path[-1]] = copy.deepcopy(kid)
            yield c
        if k in NUM_KINDS:
            for v in (0, 1):
                c = copy.deepcopy(prog)
                parent = get_at(c, path[:-1])
                parent[path[-1]] = ['num', v, 'd']
                yield c
        else:
            in_where = len(path) >= 3 and path[0] == 1 and path[2] == 3
            for v in ((True,) if in_where else (True, False)):
                c = copy.deepcopy(prog)
                parent = get_at(c, path[:-1])
                parent[path[-1]] = ['truth', v]
                yield c


def phases_for(kind):
    base = kind.split(':')[0]
    if base == 'check':
        return ('check',)
    if base == 'run' or base == 'eval':
        return ('check', 'run')
    if base == 'build':
        return ('check', 'build')
    if base == 'built':
        return ('check', 'build')
    if base == 'diff':
        return ('check', 'run', 'build')
    if base == 'walk':
        return ('check', 'walk')
    return ('check', 'steps')


def has(res, kind, key):
    for f in res['findings']:
        if f[0] == kind and (key is None or f[1] == key):
            return True
    return False


def shrink(prog, kind, detail, path, deadline, tag):
    phases = phases_for(kind)
    key = None if kind.startswith('eval') else detail
    if not has(analyze(prog, path, None, phases), kind, key):
        mode = tag
    else:
        mode = None
    width = 6

    def attempt(cand, k):
        part = path[:-3] + '_%d.as' % k
        try:
            return has(analyze(cand, part, mode, phases), kind, key)
        except Exception:
            return False

    cur = prog
    progress = True
    with ThreadPoolExecutor(max_workers=width) as ex:
        while progress and time.time() < deadline:
            progress = False
            gen = candidates(cur)
            while time.time() < deadline and not progress:
                batch = list(itertools.islice(gen, width))
                if not batch:
                    break
                futs = [ex.submit(attempt, c, k) for k, c in enumerate(batch)]
                results = [f.result() for f in futs]
                for k, ok in enumerate(results):
                    if ok:
                        cur = batch[k]
                        progress = True
                        break
    return cur, mode


# driver

class Stats:
    def __init__(self):
        self.lock = threading.Lock()
        self.generated = 0
        self.accepted = 0
        self.refused = collections.Counter()
        self.findings = collections.Counter()
        self.sigs = collections.Counter()
        self.counts = collections.Counter()
        self.built = 0
        self.finding_no = 0
        for name in os.listdir(OUT):
            m = re.match(r'finding_(\d+)\.as$', name)
            if m:
                self.finding_no = max(self.finding_no, int(m.group(1)))
        self.saved = []


def signature(finding):
    kind, detail = finding
    if kind.endswith('wrong-here') or kind.endswith('crash'):
        return (kind, detail)
    if kind.startswith('eval') or kind.startswith('diff'):
        return (kind, '')
    return (kind, detail[:60])


def log_text(res):
    parts = []
    for cmd, rc, out in res['log']:
        parts.append('$ %s\nstatus: %s\n%s' % (cmd, rc, text_of(out)))
    return '\n'.join(parts)


def tally(stats, prog, res, do_build):
    stats.generated += 1
    if res['refused']:
        stats.refused[res['refused']] += 1
    if not res['accepted']:
        return
    stats.accepted += 1
    loops = count_nodes(prog, {'for', 'rep', 'bits'})
    tables = count_nodes(prog, {'table'})
    calls = count_nodes(prog[1], {'call'})
    stats.counts['loops'] += loops
    stats.counts['programs with loops'] += 1 if loops else 0
    stats.counts['tables'] += tables
    stats.counts['programs with tables'] += 1 if tables else 0
    stats.counts['calls'] += calls
    stats.counts['programs with calls'] += 1 if calls else 0
    stats.counts['bits defs'] += sum(1 for d in prog[1] if d[5]['kind'] == 'bits')
    stats.counts['print lines'] += sum(1 for s in prog[2] if s[0] == 'print')
    if do_build:
        stats.built += 1


def handle(i, seed, stats):
    edge = i % 4 == 3 or os.environ.get('FUZZ_EDGE') == 'all'
    if edge:
        prog = make_edge_program(seed, i)
    else:
        prog, gen = make_program(seed, i)
    tag = '%s-%d' % (seed, i)
    os.makedirs(WORK, exist_ok=True)
    path = os.path.join(WORK, 'p%s_%d.as' % (seed, i))
    with stats.lock:
        accepted_so_far = stats.accepted
    do_build = accepted_so_far < 300 or i % 3 == 0
    phases = ('check', 'run', 'build', 'walk', 'steps') if do_build else ('check', 'run', 'walk')
    res = analyze(prog, path, tag, phases)
    todo = []
    with stats.lock:
        tally(stats, prog, res, do_build)
        for finding in res['findings']:
            stats.findings[finding[0]] += 1
            sig = signature(finding)
            stats.sigs[sig] += 1
            if stats.sigs[sig] <= 3:
                stats.finding_no += 1
                todo.append((stats.finding_no, finding, stats.sigs[sig] <= 2))
    for no, finding, small_too in todo:
        base = os.path.join(OUT, 'finding_%d' % no)
        with open(base + '.as', 'w') as f:
            f.write(res['text'])
        with open(base + '.txt', 'w') as f:
            f.write('kind: %s\ndetail: %s\nseed: %s\n\n%s' % (finding[0], finding[1], tag,
                                                              log_text(res)))
        with stats.lock:
            stats.saved.append((no, finding[0], finding[1], base))
        if small_too and SHRINK_SECONDS > 0:
            shrink_path = os.path.join(WORK, 'shrink_%s_%d.as' % (seed, no))
            small, mtag = shrink(prog, finding[0], finding[1], shrink_path,
                                 time.time() + SHRINK_SECONDS, tag)
            r2 = analyze(small, shrink_path, mtag, phases_for(finding[0]))
            with open(base + '.min.as', 'w') as f:
                f.write(emit_program(small, mtag))
            with open(base + '.min.txt', 'w') as f:
                f.write('kind: %s\ndetail: %s\n\n%s' % (finding[0], finding[1], log_text(r2)))
            for name in os.listdir(WORK):
                if name.startswith('shrink_%s_%d' % (seed, no)):
                    os.remove(os.path.join(WORK, name))
    for name in os.listdir(WORK):
        if name.startswith('p%s_%d.' % (seed, i)) or name.startswith('p%s_%d_' % (seed, i)):
            os.remove(os.path.join(WORK, name))


def snapshot():
    for _ in range(60):
        try:
            with open(SOURCE, 'rb') as f:
                data = f.read()
            if data[:4] != b'\x7fELF':
                raise OSError('not an executable')
            with open(BIN, 'wb') as f:
                f.write(data)
            os.chmod(BIN, 0o755)
            r = subprocess.run([BIN, 'check', os.devnull], capture_output=True, timeout=20)
            return
        except (OSError, subprocess.SubprocessError):
            time.sleep(1)
    raise SystemExit('cannot copy the assay binary')


def main():
    count = int(sys.argv[1])
    seed = sys.argv[2]
    os.makedirs(OUT, exist_ok=True)
    snapshot()
    stats = Stats()
    start = time.time()
    with ThreadPoolExecutor(max_workers=4) as pool:
        futures = [pool.submit(handle, i, seed, stats) for i in range(count)]
        for f in futures:
            f.result()
    built_at = time.strftime('%H:%M:%S', time.localtime(os.path.getmtime(SOURCE)))
    print('seed %s: %d programs in %.0f s, binary built %s' % (seed, stats.generated,
                                                              time.time() - start, built_at))
    print('accepted %d (%.1f%%), built %d' % (stats.accepted,
                                              100.0 * stats.accepted / max(1, stats.generated),
                                              stats.built))
    print('in accepted programs:', dict(stats.counts))
    print('refused by message:')
    for m, n in stats.refused.most_common(10):
        print('  %5d  %s' % (n, m))
    print('findings by kind:', dict(stats.findings))
    for no, kind, detail, base in stats.saved:
        print('  finding_%d %s: %s' % (no, kind, detail[:100]))
    os.remove(BIN)


if __name__ == '__main__':
    main()
