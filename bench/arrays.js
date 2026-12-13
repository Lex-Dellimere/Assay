function run() {
  const items = [];
  for (let i = 0; i < 3000000; i++) { items.push(i); }
  let total = 0;
  for (const x of items) { total += x; }
  return total;
}
console.log(run());
