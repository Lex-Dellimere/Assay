// ten or more items take 20 percent off, and members take 5 more
fn price(o: Order*) -> int64 {
  var total: int64 = o.subtotal();
  if (o.items >= 10) {
    total -= total / 5;
    log("bulk discount on order {o.id}");
  }
  if (o.member) {
    total -= total / 20;
  }
  return total;
}
