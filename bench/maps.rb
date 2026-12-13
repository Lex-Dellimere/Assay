def run
  line = "the quick brown fox jumps over the lazy dog and the cat sat on the mat in rain"
  counts = Hash.new(0)
  40000.times { line.split(" ").each { |word| counts[word] += 1 } }
  counts["the"]
end
puts run
