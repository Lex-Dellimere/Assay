class Zoo {
  constructor() { this.a = 1; this.b = 2; this.c = 3; }
  getA() { return this.a; } getB() { return this.b; } getC() { return this.c; }
}
function run() {
  const zoo = new Zoo(); let sum = 0;
  for (let i = 0; i < 2000000; i++) { sum += zoo.getA() + zoo.getB() + zoo.getC(); }
  return sum;
}
console.log(run());
