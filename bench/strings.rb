def run
  parts = []
  300000.times { |i| parts.push("item " + i.to_s) }
  back = parts.join(",").split(",")
  total = 0
  back.each { |s| total += s.upcase.length }
  total
end
puts run
