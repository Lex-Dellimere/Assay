sub run {
  my $line = "the quick brown fox jumps over the lazy dog and the cat sat on the mat in rain";
  my %counts;
  for (my $i = 0; $i < 40000; $i++) { $counts{$_}++ for split(/ /, $line); }
  return $counts{the};
}
print run(), "\n";
