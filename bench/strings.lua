local function run()
  local parts = {}
  for i = 0, 299999 do parts[#parts + 1] = "item " .. i end
  local joined = table.concat(parts, ",")
  local total = 0
  for s in joined:gmatch("[^,]+") do total = total + #s:upper() end
  return total
end
print(run())
