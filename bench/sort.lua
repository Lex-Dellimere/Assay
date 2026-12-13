local function run()
  local items = {}
  local seed = 42
  for i = 1, 300000 do
    seed = (seed * 69069 + 12345) % 2147483648
    items[i] = seed
  end
  table.sort(items)
  return items[150001]
end
print(run())
