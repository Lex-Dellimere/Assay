function run() {
  const parts = [];
  for (let i = 0; i < 300000; i++) { parts.push("item " + i); }
  const back = parts.join(",").split(",");
  let total = 0;
  for (const s of back) { total += s.toUpperCase().length; }
  return total;
}
console.log(run());
