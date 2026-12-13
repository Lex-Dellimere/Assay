`the math, time and os modules`

def math = import "math", time = import "time", os = import "os";

def near = fun (a, b) -> math.abs(a - b) < 0.000000001;

assert(math.floor(2.7) == 2 && math.floor(-2.5) == -3, "Expected floor to round down");
assert(math.ceil(2.1) == 3 && math.ceil(-2.5) == -2, "Expected ceil to round up");
assert(math.round(2.5) == 3 && math.round(-2.5) == -3 && math.round(2.4) == 2, "Expected round");
assert(math.trunc(2.9) == 2 && math.trunc(-2.9) == -2, "Expected trunc to drop the fraction");
assert(math.abs(-3) == 3 && math.abs(3) == 3, "Expected abs");
assert(math.sqrt(144) == 12 && math.is_nan(math.sqrt(-1)), "Expected sqrt");
assert(
    near(math.exp(1), 2.718281828459045) && near(math.log(math.exp(3)), 3),
    "Expected exp and log"
);
assert(math.pow(2, 10) == 1024 && near(math.pow(2, 0.5), math.sqrt(2)), "Expected pow");
assert(
    math.min(3, 1, 2) == 1 && math.max(3, 1, 2) == 3 && math.min(5) == 5,
    "Expected min and max"
);
assert(near(math.sin(math.pi / 2), 1) && near(math.cos(math.pi), -1), "Expected sin and cos");
assert(near(math.tan(math.pi / 4), 1) && near(math.atan(1), math.pi / 4), "Expected tan and atan");
assert(near(math.asin(1), math.pi / 2) && near(math.acos(1), 0), "Expected asin and acos");
assert(near(math.atan2(1, -1), 3 * math.pi / 4), "Expected atan2 to use both signs");
assert(math.inf > 1e308 && -math.inf < -1e308, "Expected infinity");
assert(math.is_nan(math.nan) && !math.is_nan(1) && !math.is_nan("x"), "Expected is_nan");

math.seed(7);
def first = [math.random(), math.random(), math.random(10)];
math.seed(7);
def again = [math.random(), math.random(), math.random(10)];
assert(first.join(",") == again.join(","), "Expected the same numbers after the same seed");
var ok = true;
for (i in 0..1000) {
    def r = math.random(), die = math.random(6);
    cond { r < 0 || r >= 1 || die < 0 || die > 5 || die != math.floor(die): { ok = false; } }
}
assert(ok, "Expected random numbers inside their ranges");

assert(time.now() > 1700000000, "Expected seconds since 1970");
def start = time.clock();
time.sleep(0.01);
assert(time.clock() - start >= 0.009, "Expected sleep to wait");
assert(time.text(0) == "1970-01-01T00:00:00Z", "Expected the text of a time");
assert(time.text(1700000000) == "2023-11-14T22:13:20Z", "Expected the text of a later time");
def d = time.date(1700000000);
assert(d["year"] == 2023 && d["month"] == 11 && d["day"] == 14, "Expected the date");
assert(d["hour"] == 22 && d["minute"] == 13 && d["second"] == 20, "Expected the time of day");
assert(d["weekday"] == 2, "Expected Tuesday as day 2 of the week");
assert(#time.text() == 20 && time.date()["year"] >= 2024, "Expected the time now by default");

assert(type(os.args()) == "array", "Expected the arguments as an array");
assert(type(os.env("PATH")) == "string", "Expected a variable of the environment");
assert(?os.env("ASSAY_NO_SUCH_VARIABLE"), "Expected nil for a variable that is not set");
