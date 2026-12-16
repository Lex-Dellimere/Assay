fn configure(s: Settings*) {
  s.name = "shop";
  s.port = 443;
  s.workers = cores() * 2;
  s.verbose = true;
}
