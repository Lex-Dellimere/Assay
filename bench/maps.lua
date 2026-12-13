local function run()
  local line = "the quick brown fox jumps over the lazy dog and the cat sat on the mat in rain"
  local counts = {}
  for i = 1, 40000 do
    for word in line:gmatch("%S+") do counts[word] = (counts[word] or 0) + 1 end
  end
  return counts["the"]
end
print(run())
