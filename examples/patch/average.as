// prices each item at the order's average, and fails on an empty order
fn price(o: Order*) -> int64 {
  var total: int64 = o.subtotal();
  return total / o.items * o.items;
}
