package Zoo;
sub new { return bless { a => 1, b => 2, c => 3 }, shift; }
sub get_a { $_[0]{a} } sub get_b { $_[0]{b} } sub get_c { $_[0]{c} }
package main;
sub run {
  my $zoo = Zoo->new; my $sum = 0;
  for (my $i = 0; $i < 2000000; $i++) { $sum += $zoo->get_a + $zoo->get_b + $zoo->get_c; }
  return $sum;
}
print run(), "\n";
