# math

`use math`

Every function takes numbers. Any other value is a fault, and no `try` catches it.

## Functions

- `math.pi` is 3.141592653589793.
- `math.inf` is infinity, and `-math.inf` is its negative.
- `math.nan` is the value that equals no number, itself included.
- `math.floor(x)` rounds down and `math.ceil(x)` rounds up.
- `math.round(x)` rounds to the nearest whole number, and a half goes away from zero.
- `math.trunc(x)` drops the fraction.
- `math.abs(x)` drops the sign.
- `math.sqrt(x)` is the square root, and nan for a negative `x`.
- `math.pow(x, y)` is `x` to the power `y`.
- `math.exp(x)` is e to the power `x`, and `math.log(x)` is the natural logarithm.
- `math.sin(x)`, `math.cos(x)` and `math.tan(x)` take radians.
- `math.asin(x)`, `math.acos(x)` and `math.atan(x)` give radians.
- `math.atan2(y, x)` is the angle of the point `(x, y)`, from negative pi to pi.
- `math.min(a, b, ...)` and `math.max(a, b, ...)` take one number or more. A nan argument is
  skipped, and the result is nan only when every argument is nan.
- `math.is_nan(x)` is `true` when `x` is nan.
- `math.random()` returns a number from 0 up to 1, and never 1.
- `math.random(n)` returns a whole number from 0 up to `n`, and never `n`. It gives 0 when `n`
  is 0.
- `math.seed(n)` starts the sequence of this task again from `n`.

`math.random` and `math.seed` reach the world, so the check pass sets a function that calls
them aside.

## Mettle functions

Each function calls the Mettle function of the same name. Four differ: `math.abs` calls `fabs`,
`math.min` calls `fmin`, `math.max` calls `fmax`, and `math.is_nan` calls `is_nan` and turns its
0 or 1 into `false` or `true`. `math.random` calls `random_float64` with no argument and
`random_below` with one. The Mettle source holds the exact rules of each result.

`math.seed` has no Mettle function. A task that never calls it draws from the random bytes of
the operating system, so each run gives a new sequence and no task shares state with another.
A task that calls `math.seed` switches to its own generator, and the same seed gives the same
numbers in every run. Another task never sees that state.

- [std/math.mettle](https://github.com/The-Mettle-Project/Mettle/blob/main/stdlib/std/math.mettle)
  holds the arithmetic, the powers and the angles.
- [std/random.mettle](https://github.com/The-Mettle-Project/Mettle/blob/main/stdlib/std/random.mettle)
  holds the random numbers.

## Rounding

```assay
use math

print(math.floor(2.7), math.floor(-2.5))
print(math.ceil(2.1), math.ceil(-2.5))
print(math.round(2.5), math.round(-2.5))
print(math.trunc(2.9), math.trunc(-2.9))
print(math.abs(-3))
```

```output
2 -3
3 -2
3 -3
2 -2
3
```

- Line 1 prints the floor of 2.7 and of -2.5, which are `2` and `-3`.
- Line 2 prints the ceiling of 2.1 and of -2.5, which are `3` and `-2`.
- Line 3 prints the rounding of 2.5 and of -2.5. A half goes away from zero, so they are `3` and
  `-3`.
- Line 4 prints 2.9 and -2.9 with the fraction dropped, `2` and `-2`.
- Line 5 prints the absolute value of -3, which is `3`.

## Roots, powers and infinity

```assay
use math

print(math.sqrt(144))
print(math.is_nan(math.sqrt(-1)))
print(math.pow(2, 10))
print(math.pow(math.nan, 0))
print(math.is_nan(math.pow(1, math.nan)))
print(math.inf > 1e308, -math.inf < -1e308)
```

```output
12
true
1024
1
true
true true
```

- `math.sqrt(144)` makes line 1, `12`.
- The square root of -1 is nan, so line 2 is `true`.
- `math.pow(2, 10)` makes line 3, `1024`.
- Any base to the power 0 is 1, nan included, so line 4 is `1`.
- A nan exponent gives nan for every other base. Mettle makes `math.pow(1, math.nan)` nan, so
  line 5 is `true`.
- Line 6 prints two comparisons that hold: infinity is above the largest finite number, and its
  negative is below the smallest.

## Angles

```assay
use math

fn distance(x: num, y: num) -> num { math.sqrt(x * x + y * y) }

check distance(3, 4) == 5
check all x: num, y: num -> distance(x, y) >= math.max(math.abs(x), math.abs(y))

print(distance(1, 1))
print(math.round(math.atan2(1, 1) * 180 / math.pi))
print(math.round(math.sin(math.pi / 2)), math.round(math.cos(math.pi)))
```

```output
1.4142135623730951
45
1 -1
```

- The first `check` states that the distance of the point `(3, 4)` is 5. The second states that
  the distance is never shorter than the larger of the two absolute values.
- `distance(1, 1)` makes line 1, the square root of 2.
- `math.atan2(1, 1)` is a quarter of a half turn. Times 180 over pi it is 45 degrees, so line 2
  is `45`.
- Line 3 prints the sine of a quarter turn and the cosine of a half turn after rounding, `1` and
  `-1`.

## The least and the greatest

```assay
use math

print(math.min(3, 1, 2), math.max(3, 1, 2))
print(math.min(math.nan, 2), math.max(2, math.nan))
print(math.is_nan(math.max(math.nan)))
```

```output
1 3
2 2
true
```

- Line 1 prints the least and the greatest of 3, 1 and 2.
- A nan argument is skipped, so both results on line 2 are `2`.
- A single nan argument has nothing to skip, so the result is nan and line 3 is `true`.

## Random numbers

```assay
use math

math.seed(7)
let first = [math.random(), math.random(6)]
math.seed(7)
let again = [math.random(), math.random(6)]
print(first == again)
print(first[0] >= 0 and first[0] < 1)
print(math.random(0))
```

```output
true
true
0
```

- `math.seed(7)` starts the sequence, and `first` holds a number below 1 and a whole number
  below 6.
- The second `math.seed(7)` starts the same sequence again, so `again` holds the same two
  numbers and line 1 is `true`.
- The first number is from 0 up to 1, so line 2 is `true`.
- `math.random(0)` has no number below 0 to give and returns `0`, which is line 3.

## Errors

`math.random(n)` raises a failure when `n` is negative, has a fraction, is infinite, is nan or
is above 9007199254740992, which is 2^53. Its `data` is the text of the refusal, and its
message adds the function name in front.

```assay
use math

for limit in [-1, 1.5, math.inf, math.nan] {
    print(try math.random(limit) catch e { e.data })
}
print(try math.random(-1) catch e { e.message })
```

```output
the limit must be a whole number from 0 to 9007199254740992
the limit must be a whole number from 0 to 9007199254740992
the limit must be a whole number from 0 to 9007199254740992
the limit must be a whole number from 0 to 9007199254740992
math.random: the limit must be a whole number from 0 to 9007199254740992
```

- The loop tries the four limits -1, 1.5, infinity and nan. Each `try` catches the failure and
  gives its `data`, which makes lines 1 to 4.
- The last `try` catches the failure of `math.random(-1)` and gives its `message`, which is
  line 5.

A value that is no number, such as text where a number goes, is a fault, and no `try` catches
it. A program with `use math` on line 1 and `print(math.is_nan("x"))` on line 3 ends with:

```text
check.as:3:18: error: math.is_nan: argument 1 must be a number, not string
   │
 3 │ print(math.is_nan("x"))
   │                  ^
  in top level (check.as:3)
```
