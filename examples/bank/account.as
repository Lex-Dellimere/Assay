# accounts kept in cents
type account = { owner: str, cents: int }

fn open(owner: str) -> account { account { owner: owner, cents: 0 } }

fn short(a: account, cents: int) -> bool { a.cents < cents }

fn deposit(a: account, cents: int) -> int {
    a.cents += cents
    return a.cents
}

fn withdraw(a: account, cents: int) -> int {
    when { short(a, cents) -> { error("not enough money for {a.owner}", "funds") } }
    a.cents -= cents
    return a.cents
}

fn balance(a: account) -> int { a.cents }
