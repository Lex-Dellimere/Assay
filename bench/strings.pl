sub run {
  my @parts;
  for (my $i = 0; $i < 300000; $i++) { push @parts, "item " . $i; }
  my @back = split(/,/, join(",", @parts));
  my $total = 0;
  $total += length(uc($_)) for @back;
  return $total;
}
print run(), "\n";
