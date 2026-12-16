# what bank.as may use
type account = { owner: str, cents: int }

fn open(owner: str) -> account
fn deposit(a: account, cents: int) -> int
fn withdraw(a: account, cents: int) -> int
fn balance(a: account) -> int
