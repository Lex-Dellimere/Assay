fn control(r: Room*) {
  r.heater = r.temp < r.goal;
}
