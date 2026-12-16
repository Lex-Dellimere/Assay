# a long alias chain and a deep nested layout both work

type t0 = int
type t1 = t0
type t2 = t1
type t3 = t2
type t4 = t3
type t5 = t4
type t6 = t5
type t7 = t6
type t8 = t7
type t9 = t8
type t10 = t9
type t11 = t10
type t12 = t11
type t13 = t12
type t14 = t13
type t15 = t14
type t16 = t15
type t17 = t16
type t18 = t17
type t19 = t18
type t20 = t19
type t21 = t20
type t22 = t21
type t23 = t22
type t24 = t23
type t25 = t24
type t26 = t25
type t27 = t26
type t28 = t27
type t29 = t28
type t30 = t29
type t31 = t30
type t32 = t31
type t33 = t32
type t34 = t33
type t35 = t34
type t36 = t35
type t37 = t36
type t38 = t37
type t39 = t38
type t40 = t39
type t41 = t40
type t42 = t41
type t43 = t42
type t44 = t43
type t45 = t44
type t46 = t45
type t47 = t46
type t48 = t47
type t49 = t48
type t50 = t49
type t51 = t50
type t52 = t51
type t53 = t52
type t54 = t53
type t55 = t54
type t56 = t55
type t57 = t56
type t58 = t57
type t59 = t58
type t60 = t59
type t61 = t60
type t62 = t61
type t63 = t62
type t64 = t63
type t65 = t64
type t66 = t65
type t67 = t66
type t68 = t67
type t69 = t68

fn f(x: t69) -> int { x }
assert(f(3) == 3, "expected a function over the last alias to run")

type r0 = { a: u8 } big
type r1 = { b: r0 } big
type r2 = { b: r1 } big
type r3 = { b: r2 } big
type r4 = { b: r3 } big
type r5 = { b: r4 } big
type r6 = { b: r5 } big
type r7 = { b: r6 } big
type r8 = { b: r7 } big

assert(r8.size == 1, "expected the size of a deep layout")
let v = r8 {
    b: r7 { b: r6 { b: r5 { b: r4 { b: r3 { b: r2 { b: r1 { b: r0 { a: 7 } } } } } } } }
}
assert(r8.decode(r8.encode(v)) == v, "expected a deep layout to round trip")
