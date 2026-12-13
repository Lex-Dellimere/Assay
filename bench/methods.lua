local Zoo = {}
Zoo.__index = Zoo
function Zoo:get_a() return self.a end
function Zoo:get_b() return self.b end
function Zoo:get_c() return self.c end
local function run()
  local zoo = setmetatable({a = 1, b = 2, c = 3}, Zoo)
  local sum = 0
  for i = 1, 2000000 do sum = sum + zoo:get_a() + zoo:get_b() + zoo:get_c() end
  return sum
end
print(run())
