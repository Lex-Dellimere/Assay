# time

`use time`

A time is a whole number of seconds, milliseconds or microseconds since the start of 1970 in
UTC. An instant that carries a fraction of a second is whole seconds with the nanoseconds kept
apart, because an Assay number is a 64 bit float and holds whole numbers exactly only up to
2^53. A date is a map with the whole numbers `"year"`, `"month"`, `"day"`, `"hour"`,
`"minute"`, `"second"`, `"nanos"`, `"weekday"` (0 is Sunday), `"yearday"` and `"offset_min"`,
where a field the map leaves out counts as 0.

## Functions

- `time.unix()` returns the seconds since 1970 now.
- `time.unix_ms()` returns the milliseconds since 1970 now.
- `time.unix_us()` returns the microseconds since 1970 now.
- `time.mono_ns()` returns nanoseconds on a clock that only moves forward. It counts from boot,
  stays exact for 104 days of uptime and rounds to 2 ns after that.
- `time.mono_us()` returns the same clock in microseconds.
- `time.mono_ms()` returns the same clock in milliseconds.
- `time.since_ns(start)` returns the nanoseconds since the `time.mono_ns()` reading `start`.
- `time.sleep_ns(n)` waits `n` nanoseconds. It returns at once when `n` is 0 or less.
- `time.sleep_us(n)` waits `n` microseconds.
- `time.sleep_ms(n)` waits `n` milliseconds.
- `time.now_utc()` returns the date now, in UTC.
- `time.utc(seconds, nanos)` returns the date in UTC of the instant `seconds` since 1970 plus
  `nanos`, from 0 to 999999999, which is 0 when left out. `seconds` reaches any date within a
  billion years of 1970, so `time.utc(-62000000000)` is `0005-04-19T09:46:40Z` and
  `time.utc(10000000000)` is `2286-11-20T17:46:40Z`.
- `time.at_offset(seconds, minutes, nanos)` returns the date of the instant `seconds`, with the
  same `nanos`, in a zone `minutes` from UTC. `minutes` runs from -1440 to 1440 and is stored
  in `"offset_min"`. It reaches the same dates as `time.utc`.
- `time.to_unix(date)` returns the whole seconds since 1970 of a date. It applies `"offset_min"`
  and leaves out `"nanos"`, `"weekday"` and `"yearday"`. The rest of the second is
  `date["nanos"]`.
- `time.date(year, month, day, hour, minute, second)` returns the UTC date of the parts. `hour`,
  `minute` and `second` are 0 when left out. A part out of range rolls over, so month 13 is
  January of the next year.
- `time.is_leap_year(year)` is `true` when the year has a 29th of February.
- `time.days_in_month(year, month)` returns the days in a month, or 0 when `month` is outside
  1 to 12.
- `time.days_from_civil(year, month, day)` returns the days from 1970-01-01 to that day.
- `time.weekday_of_days(days)` returns the weekday, 0 for Sunday, of a count of days since
  1970-01-01.
- `time.format_date(date)` returns the date as `2023-11-14`.
- `time.format_clock(date)` returns the time of day as `22:13:20`.
- `time.format_iso8601(date, digits)` returns the date as `2023-11-14T22:13:20Z`, or with a zone
  such as `+01:00` when `"offset_min"` is not 0. `digits` from 0 to 9 adds that many digits of
  the fraction of the second, and is 0 when left out. A larger or smaller number counts as 9
  or 0. The year runs from 0 to 9999.
- `time.format_http(seconds)` returns the instant `seconds` since 1970 as an HTTP date in GMT,
  such as `Tue, 14 Nov 2023 22:13:20 GMT`. The date runs from 1678 to 2262.
- `time.format_duration(ns)` returns a length of time in its largest fitting unit, such as
  `250ns`, `1.5ms` or `1h2m3.5s`.
- `time.parse_iso8601(text)` returns the date in `text`, which is `2026-11-05`, with a time
  after a `T` or a space, a fraction of a second and a zone of `Z`, `+01:00`, `+0100` or `+01`.
  The fields are local to the parsed zone, and no zone means UTC.
- `time.parse_http(text)` returns the seconds since 1970 of an HTTP date such as
  `Thu, 05 Nov 2026 09:30:00 GMT`.

`time.unix` to `time.now_utc`, the first eleven, reach the world: they read a clock or wait.

## Mettle functions

Each function follows the Mettle function of the same name with the prefix `time_`. The
Mettle source holds the exact rules of the calendar, the formats and the parsers.

`time.utc`, `time.at_offset`, `time.format_http` and `time.parse_http` take or give seconds
where the Mettle functions of the same name take nanoseconds, because a count of nanoseconds
since 1970 is about 1.7e18 and an Assay number holds whole numbers exactly only up to 2^53,
which is 9007199254740992. `time.mono_ns`, `time.since_ns`, `time.sleep_ns` and
`time.format_duration` still count nanoseconds.

- [std/time.mettle](https://github.com/The-Mettle-Project/Mettle/blob/main/stdlib/std/time.mettle)
  holds the clocks and the sleeps.
- [std/datetime.mettle][datetime]
  holds the dates, the formats and the parsers.

## Errors

A parse that Mettle refuses raises a failure. Its `data` is the error text of Mettle, and its
message adds the function name in front.

```assay
use time

let why = try time.parse_iso8601("5 November") catch e { e.data }
print(why)
let text = try time.parse_http("Thu, 05 Nov 2026 09:30:00 UTC") catch e { e.message }
print(text)
```

```output
expected YYYY-MM-DD
time.parse_http: expected GMT
```

The first `try` catches the failure of `time.parse_iso8601` and gives its `data`, which is
`expected YYYY-MM-DD`. The second catches the failure of `time.parse_http` and gives its
`message`, which is the function name and the error text.

These are faults, and no `try` catches them:

- an argument of the wrong type, such as text where a number goes, or a number with a fraction
  where a whole number goes
- a `time.since_ns` start below 0, and a sleep that is too long for 64 bits of nanoseconds
- a `time.at_offset` zone outside -1440 to 1440 minutes
- a `nanos` argument outside 0 to 999999999 in `time.utc` and `time.at_offset`
- a count of seconds more than a billion years from 1970 in `time.utc` and `time.at_offset`
- a year more than a billion from year 0 in `time.is_leap_year`, `time.days_in_month` and
  `time.days_from_civil`
- a count of seconds outside the years 1678 to 2262 in `time.format_http`
- a field of a date map that is no whole number of 32 bits
- a year outside 0 to 9999 in `time.format_date` and `time.format_iso8601`

A program that makes `late` with `time.date(10000, 1, 1)` on line 3 and calls
`time.format_date(late)` on line 4 ends with:

```text
late.as:4:23: error: time.format_date: the year must be from 0 to 9999
   │
 4 │ print(time.format_date(late))
   │                       ^
  in top level (late.as:4)
```

## Breaking an instant into a date

```assay
use time

let launch = 1700000000
let moment = time.utc(launch)
print(moment["year"], moment["month"], moment["day"])
print("weekday", moment["weekday"], "yearday", moment["yearday"])
print(time.format_iso8601(moment))
print(time.format_date(moment))
print(time.format_clock(moment))
print(time.format_http(launch))
let exact = time.utc(launch, 250000000)
print(time.format_iso8601(exact, 9))
print(exact["nanos"])
let far = time.utc(10000000000)
print(time.format_iso8601(far))
let old = time.utc(-62000000000)
print(time.format_iso8601(old))
```

```output
2023 11 14
weekday 2 yearday 318
2023-11-14T22:13:20Z
2023-11-14
22:13:20
Tue, 14 Nov 2023 22:13:20 GMT
2023-11-14T22:13:20.250000000Z
250000000
2286-11-20T17:46:40Z
0005-04-19T09:46:40Z
```

`launch` is 1700000000 seconds. `time.utc(launch)` gives a date map in `moment`.

- Output line 1 prints the year, month and day of the map: `2023 11 14`.
- Output line 2 prints the weekday, 2 for Tuesday, and the day of the year, 318.
- `time.format_iso8601(moment)` gives `2023-11-14T22:13:20Z`, the whole date and time with `Z`
  for UTC.
- `time.format_date(moment)` gives the day alone, and `time.format_clock(moment)` the time of
  day alone.
- `time.format_http(launch)` takes the instant in seconds and gives the HTTP date, which names
  the weekday and the month.
- `time.utc(launch, 250000000)` adds 250000000 nanoseconds, a quarter of a second. With 9 as
  `digits` the date prints as `2023-11-14T22:13:20.250000000Z`, and `exact["nanos"]` is
  250000000.
- `time.utc(10000000000)` is a date in 2286, past the 2262 that a count of nanoseconds in 64
  bits can reach. `time.utc(-62000000000)` is a date in the year 5, which prints as
  `0005-04-19T09:46:40Z`.

## Building a date

```assay
use time

let made = time.date(2026, 12, 25, 18, 30, 5)
print(time.format_iso8601(made))
print("weekday", made["weekday"], "yearday", made["yearday"])
print(time.to_unix(made))
let rolled = time.date(2026, 13, 1)
print(time.format_iso8601(rolled))
let midnight = time.date(2026, 12, 25)
print(time.to_unix(made) - time.to_unix(midnight))
let partial = ["year": 1970, "month": 1, "day": 2, "nanos": 500]
print(time.to_unix(partial), partial["nanos"])
print(time.days_in_month(2026, 2), time.is_leap_year(2028))
```

```output
2026-12-25T18:30:05Z
weekday 5 yearday 359
1798223405
2027-01-01T00:00:00Z
66605
86400 500
28 true
```

- `time.date(2026, 12, 25, 18, 30, 5)` makes the date map for 18:30:05 on 25 December 2026.
  `time.format_iso8601` prints it on output line 1.
- The weekday is 5, a Friday, and the day of the year is 359.
- `time.to_unix(made)` turns the map back into 1798223405 seconds.
- `time.date(2026, 13, 1)` has month 13, which rolls over to January 2027, so the output is
  `2027-01-01T00:00:00Z`.
- `midnight` leaves out the hour, minute and second, so they are 0. The difference of the two
  `time.to_unix` results is the 66605 seconds from midnight to 18:30:05.
- `partial` is a map with a year, a month, a day and 500 nanoseconds. The fields it leaves out
  count as 0, so `time.to_unix` gives the 86400 seconds of one day after 1970-01-01. The 500
  nanoseconds stay in `partial["nanos"]`, and the output line holds both.
- The last line prints the 28 days of February 2026 and `true`, because 2028 is a leap year.

## Offsets

```assay
use time

let seconds = 1700000000
let tokyo = time.at_offset(seconds, 540, 500000000)
print(tokyo["day"], tokyo["hour"], tokyo["offset_min"])
print(time.format_iso8601(tokyo))
print(time.format_iso8601(tokyo, 3))
let pacific = time.at_offset(seconds, -480, 500000000)
print(time.format_iso8601(pacific, 9))
print(time.to_unix(pacific) == time.to_unix(tokyo))
print(time.to_unix(pacific) == seconds)
print(pacific["nanos"])
```

```output
15 7 540
2023-11-15T07:13:20+09:00
2023-11-15T07:13:20.500+09:00
2023-11-14T14:13:20.500000000-08:00
true
true
500000000
```

- `time.at_offset(seconds, 540, 500000000)` gives the date in a zone 540 minutes, or 9 hours,
  ahead of UTC, with a half second. Output line 1 prints its day, 15, its hour, 7, and its
  `"offset_min"`, 540.
- `time.format_iso8601(tokyo)` prints `2023-11-15T07:13:20+09:00`. The zone shows because
  `"offset_min"` is not 0.
- With 3 as `digits` the output adds `.500`, the half second.
- `pacific` is the same instant 480 minutes behind UTC, and 9 digits print as
  `.500000000-08:00`.
- `time.to_unix` of both dates gives the same seconds, and `time.to_unix(pacific)` gives
  `seconds` back, so each of those two lines is `true`.
- The last line prints 500000000, the half second that `time.to_unix` leaves out and
  `pacific["nanos"]` holds.

## Parsing

```assay
use time

let parsed = time.parse_iso8601("2026-11-05T09:30:00.125+01:00")
print(parsed["hour"], parsed["nanos"], parsed["offset_min"])
print("weekday", parsed["weekday"], "yearday", parsed["yearday"])
print(time.format_iso8601(parsed, 3))
print(time.to_unix(parsed))
let day = time.parse_iso8601("2026-11-05")
print(time.format_iso8601(day))
let seconds = time.parse_http("Thu, 05 Nov 2026 09:30:00 GMT")
print(seconds)
print(time.format_http(seconds))
```

```output
9 125000000 60
weekday 4 yearday 309
2026-11-05T09:30:00.125+01:00
1793867400
2026-11-05T00:00:00Z
1793871000
Thu, 05 Nov 2026 09:30:00 GMT
```

- `time.parse_iso8601` reads the text with a fraction and a zone of `+01:00`. Output line 1
  prints the hour 9, the `"nanos"` 125000000 and the `"offset_min"` 60.
- Output line 2 prints the weekday 4, a Thursday, and the day of the year 309, which the
  parser fills in.
- `time.format_iso8601(parsed, 3)` writes the date back with the same zone.
- `time.to_unix(parsed)` gives 1793867400, one hour before 09:30:00 UTC because the date is an
  hour ahead of UTC.
- A text with only a day, `2026-11-05`, reads as midnight UTC.
- `time.parse_http` reads an HTTP date and returns seconds, 1793871000. `time.format_http`
  turns them back into the same text.

## Durations

```assay
use time

let before = time.mono_ns()
time.sleep_ms(20)
let spent = time.since_ns(before)
print("slept at least 20 ms:", spent >= 20 * 1000000)
print("took under a minute:", spent < 60 * 1000000000)
print(time.format_duration(250))
print(time.format_duration(250000))
print(time.format_duration(1500000))
print(time.format_duration(3723500000000))
print(time.format_duration(-90 * 1000000000))
```

```output
slept at least 20 ms: true
took under a minute: true
250ns
250us
1.5ms
1h2m3.5s
-1m30s
```

- `time.mono_ns()` reads the forward clock into `before`.
- `time.sleep_ms(20)` waits 20 milliseconds.
- `time.since_ns(before)` gives the nanoseconds that passed, which is `spent`.
- Output line 1 is `true` when `spent` is at least 20 milliseconds, written as
  20000000 nanoseconds. Output line 2 is `true` when it is under a minute.
- `time.format_duration` picks the largest unit that fits: `250ns`, `250us`, `1.5ms` and
  `1h2m3.5s`. A negative length gets a minus sign, so -90 seconds is `-1m30s`.

[datetime]: https://github.com/The-Mettle-Project/Mettle/blob/main/stdlib/std/datetime.mettle
