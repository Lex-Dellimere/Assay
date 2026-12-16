fn configure(s: Settings*) {
  s.name = "lab";
  s.port = 70000;
  s.workers = cores() * 32;
}
