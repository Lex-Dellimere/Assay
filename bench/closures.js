function make(step) { let n = 0; return () => { n += step; return n; }; }
function run() {
  let total = 0;
  for (let i = 0; i < 300000; i++) { const next = make(i % 3); next(); next(); total += next(); }
  return total;
}
console.log(run());
