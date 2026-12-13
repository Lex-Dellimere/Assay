sub run { my $sum = 0; for (my $i = 0; $i < 10000000; $i++) { $sum += $i % 7; } return $sum; }
print run(), "\n";
