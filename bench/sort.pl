sub run {
  my @items; my $seed = 42;
  for (my $i = 0; $i < 300000; $i++) {
    $seed = ($seed * 69069 + 12345) % 2147483648;
    push @items, $seed;
  }
  @items = sort { $a <=> $b } @items;
  return $items[150000];
}
print run(), "\n";
