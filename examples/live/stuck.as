// waits for the room to warm up inside the call, which never happens
fn control(r: Room*) {
  while (r.temp < r.target) {
    r.heater = true;
  }
}
