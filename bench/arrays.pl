sub run {
  my @items;
  for (my $i = 0; $i < 3000000; $i++) { push @items, $i; }
  my $total = 0;
  $total += $_ for @items;
  return $total;
}
print run(), "\n";
