function run() {
  const line = "the quick brown fox jumps over the lazy dog and the cat sat on the mat in rain";
  const counts = new Map();
  for (let i = 0; i < 40000; i++) {
    for (const word of line.split(" ")) { counts.set(word, (counts.get(word) || 0) + 1); }
  }
  return counts.get("the");
}
console.log(run());
