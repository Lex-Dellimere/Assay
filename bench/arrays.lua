local function run()
  local items = {}
  for i = 0, 2999999 do items[#items + 1] = i end
  local total = 0
  for _, x in ipairs(items) do total = total + x end
  return total
end
print(run())
