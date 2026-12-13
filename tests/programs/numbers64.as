`numbers are float64: whole numbers stay exact, division keeps fractions, literals take exponents`

var n = 16777216;
n += 1;
assert(n == 16777217, "Expected a whole number to stay exact past 16777216");
assert(1700000000 + 1 == 1700000001, "Expected seconds since 1970 to add exactly");
assert(3000000000 + 1 == 3000000001, "Expected a literal past int32 to stay positive");
assert(7 / 2 == 3.5, "Expected division to keep the fraction");
assert(1 / -1 == -1, "Expected a negative quotient");
assert(1e3 == 1000, "Expected an exponent literal");
assert(25e-1 == 2.5, "Expected a negative exponent");
assert(2E+2 == 200, "Expected a signed exponent");
assert(0.1 + 0.2 != 0.3, "Expected float64 rounding");
assert(0.5 + 0.25 == 0.75, "Expected exact binary fractions");

def inf = 1 / 0;
assert(inf > 1e308, "Expected division by zero to give infinity");
assert(-inf < -1e308, "Expected a negative infinity");
def nan = 0 / 0;
assert(nan != nan, "Expected nan to differ from itself");

assert(-7 % 3 == -1, "Expected the remainder to take the sign of the left side");
assert(7.5 % 2 == 1.5, "Expected a fractional remainder");
assert(5 & 3 == 1, "Expected a bit and");
assert(1 << 31 == -2147483648, "Expected bit operators to work on 32 bit integers");
assert(~0 == -1, "Expected a bit not");
assert(0xFF == 255, "Expected a hex literal");
printf("? ? ?\n", n, 7 / 2, 0.1 + 0.2);
