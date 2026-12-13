sub make { my $step = shift; my $n = 0; return sub { $n += $step; return $n; }; }
sub run {
  my $total = 0;
  for (my $i = 0; $i < 300000; $i++) {
    my $next = make($i % 3);
    $next->();
    $next->();
    $total += $next->();
  }
  return $total;
}
print run(), "\n";
