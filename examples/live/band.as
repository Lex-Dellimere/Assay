// heats until two degrees past the target, then waits until two below it
fn control(r: Room*) {
  if (r.temp <= r.target - 2) {
    r.heater = true;
  } else if (r.temp >= r.target + 2) {
    r.heater = false;
  }
}
