# the rule table is made once at load and every rule is checked before the run

type action = allow | deny | log
type port = int where it >= 0 and it <= 65535
type rule = { from: port, to: port, action: action }

static rules = [
    rule { from: 22, to: 22, action: allow },
    rule { from: 80, to: 443, action: allow },
    rule { from: 6000, to: 6100, action: log },
    rule { from: 0, to: 1023, action: deny }
]

fn count_open() -> int {
    var total = 0
    for r in rules {
        when { r.action == allow -> { total += r.to - r.from + 1 } }
    }
    total
}

lazy open_ports = count_open()

fn decide(p: port) -> action {
    for r in rules {
        when { p >= r.from and p <= r.to -> { return r.action } }
    }
    deny
}

check decide(22) == allow
check decide(8080) == deny
check all p: port -> decide(p) != log or (p >= 6000 and p <= 6100)

for p in [22, 80, 443, 1000, 6050, 9000] {
    print("port {p} is {decide(p)}")
}
print("open ports {open_ports}")
