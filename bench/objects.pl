package Point;
sub new { my ($c, $x, $y) = @_; return bless { x => $x, y => $y }, $c; }
sub len2 { my $s = shift; return $s->{x} * $s->{x} + $s->{y} * $s->{y}; }
package main;
sub run {
  my $total = 0;
  for (my $i = 0; $i < 1500000; $i++) { $total += Point->new($i % 10, 2)->len2; }
  return $total;
}
print run(), "\n";
