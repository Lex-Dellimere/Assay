# the math, time and os modules
use math
use time
use env

fn near(a: num, b: num) -> bool { math.abs(a - b) < 0.000000001 }

assert(math.floor(2.7) == 2 and math.floor(-2.5) == -3, "Expected floor to round down")
assert(math.ceil(2.1) == 3 and math.ceil(-2.5) == -2, "Expected ceil to round up")
assert(math.round(2.5) == 3 and math.round(-2.5) == -3 and math.round(2.4) == 2, "Expected round")
assert(math.trunc(2.9) == 2 and math.trunc(-2.9) == -2, "Expected trunc to drop the fraction")
assert(math.abs(-3) == 3 and math.abs(3) == 3, "Expected abs")
assert(math.sqrt(144) == 12 and math.is_nan(math.sqrt(-1)), "Expected sqrt")
assert(
    near(math.exp(1), 2.718281828459045) and near(math.log(math.exp(3)), 3),
    "Expected exp and log"
)
assert(math.pow(2, 10) == 1024 and near(math.pow(2, 0.5), math.sqrt(2)), "Expected pow")
assert(
    math.min(3, 1, 2) == 1 and math.max(3, 1, 2) == 3 and math.min(5) == 5,
    "Expected min and max"
)
assert(near(math.sin(math.pi / 2), 1) and near(math.cos(math.pi), -1), "Expected sin and cos")
assert(
    near(math.tan(math.pi / 4), 1) and near(math.atan(1), math.pi / 4),
    "Expected tan and atan"
)
assert(near(math.asin(1), math.pi / 2) and near(math.acos(1), 0), "Expected asin and acos")
assert(near(math.atan2(1, -1), 3 * math.pi / 4), "Expected atan2 to use both signs")
assert(math.inf > 1e308 and -math.inf < -1e308, "Expected infinity")
assert(math.is_nan(math.nan) and not math.is_nan(1), "Expected is_nan")
assert(math.pow(5, 0) == 1 and math.pow(math.nan, 0) == 1, "Expected a power of 0 to be 1")
assert(math.is_nan(math.pow(1, math.nan)), "Expected a nan power to be nan")
assert(
    math.min(math.nan, 2) == 2 and math.max(2, math.nan) == 2,
    "Expected min and max to skip nan"
)
assert(math.is_nan(math.min(math.nan)), "Expected min of nan alone to be nan")
for limit in [-1, math.inf, -math.inf, math.nan, 1.5, 9007199254740994] {
    let why = try math.random(limit) catch e { e.data }
    assert(why == "the limit must be a whole number from 0 to 9007199254740992", "Expected refusal")
}
assert(math.random(0) == 0, "Expected a limit of 0 to give 0")

math.seed(7)
let first = [math.random(), math.random(), math.random(10)]
math.seed(7)
let again = [math.random(), math.random(), math.random(10)]
assert(first.join(",") == again.join(","), "Expected the same numbers after the same seed")
var ok = true
for i in 0..1000 {
    let r = math.random(), die = math.random(6)
    when { r < 0 or r >= 1 or die < 0 or die > 5 or die != math.floor(die) -> { ok = false } }
}
assert(ok, "Expected random numbers inside their ranges")

assert(time.unix() > 1700000000, "Expected seconds since 1970")
let start = time.mono_ns()
time.sleep_ms(10)
assert(time.since_ns(start) >= 9000000, "Expected sleep to wait")
let epoch = time.utc(0)
assert(time.format_iso8601(epoch) == "1970-01-01T00:00:00Z", "Expected the text of a time")
let d = time.utc(1700000000)
assert(time.format_iso8601(d) == "2023-11-14T22:13:20Z", "Expected the text of a later time")
assert(d["year"] == 2023 and d["month"] == 11 and d["day"] == 14, "Expected the date")
assert(d["hour"] == 22 and d["minute"] == 13 and d["second"] == 20, "Expected the time of day")
assert(d["weekday"] == 2 and d["yearday"] == 318, "Expected Tuesday, day 318 of the year")
assert(time.to_unix(d) == 1700000000, "Expected the seconds back from the date")
assert(time.now_utc()["year"] >= 2026, "Expected the date now")
let shifted = time.format_iso8601(time.at_offset(0, 90), 3)
assert(shifted == "1970-01-01T01:30:00.000+01:30", "Expected an offset and three digits")
assert(time.format_duration(3723500000000) == "1h2m3.5s", "Expected a duration as text")
assert(time.format_http(0) == "Thu, 01 Jan 1970 00:00:00 GMT", "Expected an http date")
assert(time.parse_http("Thu, 01 Jan 1970 00:00:00 GMT") == 0, "Expected an http date read")
let read = time.parse_iso8601("2026-11-05T09:30:00+01:00")
assert(read["hour"] == 9 and read["offset_min"] == 60, "Expected the parts of a date read")
assert((try time.parse_iso8601("nope") catch e { e.data }) != nil, "Expected a failure")
assert(time.is_leap_year(2024) and not time.is_leap_year(1900), "Expected leap years")
assert(time.days_in_month(2023, 2) == 28 and time.days_in_month(2023, 14) == 0, "Expected days")

assert(type(env.args()) == "array", "Expected the arguments as an array")
assert(type(env.get("PATH")) == "string", "Expected a variable of the environment")
assert(env.get("ASSAY_NO_SUCH_VARIABLE") == nil, "Expected nil for a variable that is not set")
assert(env.get_or("ASSAY_NO_SUCH_VARIABLE", "x") == "x", "Expected the fallback")
assert(env.has("PATH") and env.list("PATH")["PATH"] == env.get("PATH"), "Expected the list")

let far = time.utc(10000000000)
assert(time.format_iso8601(far) == "2286-11-20T17:46:40Z", "Expected a date past 2262")
assert(time.to_unix(far) == 10000000000, "Expected the seconds of a far date back")
let early = time.utc(-62000000000)
assert(time.format_date(early) == "0005-04-19" and early["weekday"] == 2, "Expected year 5")
assert(time.to_unix(time.date(2286, 11, 20)) == 9999936000, "Expected a built date past 2262")
let exact = time.utc(1700000000, 250000000)
assert(time.format_iso8601(exact, 9) == "2023-11-14T22:13:20.250000000Z", "Expected exact nanos")
assert(time.parse_http(time.format_http(1700000000)) == 1700000000, "Expected http seconds back")
