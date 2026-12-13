class Zoo
  def initialize; @a = 1; @b = 2; @c = 3; end
  def get_a; @a; end
  def get_b; @b; end
  def get_c; @c; end
end
def run
  zoo = Zoo.new
  sum = 0
  i = 0
  while i < 2000000
    sum += zoo.get_a + zoo.get_b + zoo.get_c
    i += 1
  end
  sum
end
puts run
