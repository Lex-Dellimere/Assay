local function make(step) local n = 0 return function() n = n + step return n end end
local function run()
  local total = 0
  for i = 0, 299999 do
    local nxt = make(i % 3)
    nxt() nxt()
    total = total + nxt()
  end
  return total
end
print(run())
