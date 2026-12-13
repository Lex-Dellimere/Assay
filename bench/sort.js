function run() {
  const items = []; let seed = 42;
  for (let i = 0; i < 300000; i++) { seed = (seed * 69069 + 12345) % 2147483648; items.push(seed); }
  items.sort((a, b) => a - b);
  return items[150000];
}
console.log(run());
