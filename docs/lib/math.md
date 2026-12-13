# math

`def math = import "math";`

Every function takes numbers and raises a fault for any other value.

## Values

- `math.pi` is 3.141592653589793.
- `math.inf` is infinity, and `-math.inf` its negative.
- `math.nan` is the value that equals no number, itself included.

## Rounding

- `math.floor(x)` rounds down and `math.ceil(x)` rounds up.
- `math.round(x)` rounds to the nearest whole number, and a half away from zero.
- `math.trunc(x)` drops the fraction.
- `math.abs(x)` drops the sign.

## Powers

- `math.sqrt(x)` is the square root, and nan for a negative `x`.
- `math.pow(x, y)` is `x` to the power `y`.
- `math.exp(x)` is e to the power `x`, and `math.log(x)` the natural logarithm.

## Angles, in radians

- `math.sin(x)`, `math.cos(x)` and `math.tan(x)`.
- `math.asin(x)`, `math.acos(x)` and `math.atan(x)`.
- `math.atan2(y, x)` is the angle of the point `(x, y)`, from -pi to pi.

## The least and the greatest

- `math.min(a, b, ...)` and `math.max(a, b, ...)` take one number or more.
- `math.is_nan(x)` is `true` for nan and `false` for any other value.

## Random numbers

- `math.random()` returns a number from 0 up to 1, and never 1.
- `math.random(n)` returns a whole number from 0 up to `n`, and never `n`.
- `math.seed(n)` starts the sequence again from `n`. The same seed gives the same numbers.

A program that never calls `math.seed` gets a different sequence on each run.

## Example

```lepton
def math = import "math";

def distance = fun (x: num, y: num): num -> math.sqrt(x * x + y * y);

check distance(3, 4) == 5;
check fun (x: num, y: num) -> distance(x, y) >= math.max(math.abs(x), math.abs(y));

printf("?\n", distance(1, 1));
printf("?\n", math.round(math.atan2(1, 1) * 180 / math.pi));
math.seed(7);
printf("?\n", math.random(6) + 1 <= 6);
```
