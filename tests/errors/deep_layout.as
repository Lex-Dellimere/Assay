# a layout nested past the limit is an error that names the type

type r0 = { a: u8 } big
type r1 = { b: r0 } big
type r2 = { b: r1 } big
type r3 = { b: r2 } big
type r4 = { b: r3 } big
type r5 = { b: r4 } big
type r6 = { b: r5 } big
type r7 = { b: r6 } big
type r8 = { b: r7 } big
type r9 = { b: r8 } big
