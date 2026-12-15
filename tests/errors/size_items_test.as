# the items of an array cannot have a test of their own

type small = u8 where it < 4
type list = { count: u8, items: [small; count] }
