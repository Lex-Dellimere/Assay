// heats below the target
fn control(r: Room*) {
  r.heater = r.temp < r.target;
}
