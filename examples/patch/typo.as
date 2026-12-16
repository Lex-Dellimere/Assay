fn price(o: Order*) -> int64 {
  return o.items * o.cent;
}
