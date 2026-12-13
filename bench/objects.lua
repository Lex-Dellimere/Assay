local Point = {}
Point.__index = Point
function Point:len2() return self.x * self.x + self.y * self.y end
local function run()
  local total = 0
  for i = 0, 1499999 do
    local p = setmetatable({x = i % 10, y = 2}, Point)
    total = total + p:len2()
  end
  return total
end
print(run())
