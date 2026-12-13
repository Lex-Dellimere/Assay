class Point {
  constructor(x, y) { this.x = x; this.y = y; }
  len2() { return this.x * this.x + this.y * this.y; }
}
function run() {
  let total = 0;
  for (let i = 0; i < 1500000; i++) { total += new Point(i % 10, 2).len2(); }
  return total;
}
console.log(run());
