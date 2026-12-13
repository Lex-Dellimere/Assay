# time

`def time = import "time";`

A time is a number of seconds since the start of 1970 in UTC, with a fraction.

- `time.now()` returns the time now.
- `time.clock()` returns seconds on a clock that only moves forward. The difference of two
  readings is the time that passed between them.
- `time.sleep(seconds)` waits.
- `time.date(t)` returns a map with the whole numbers `"year"`, `"month"` from 1, `"day"`
  from 1, `"hour"`, `"minute"`, `"second"` and `"weekday"`, where Sunday is 0. All are in UTC.
- `time.text(t)` returns the time as text such as `2026-12-13T08:13:38Z`.

`time.date` and `time.text` use the time now when `t` is left out.

## Example

```lepton
def time = import "time";

def started = time.clock();
time.sleep(0.01);
printf("waited at least 10 ms: ?\n", time.clock() - started >= 0.01);

def launch = 1700000000;
printf("?\n", time.text(launch));
printf("day ? of month ?\n", time.date(launch)["day"], time.date(launch)["month"]);
```
