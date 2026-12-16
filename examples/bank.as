# the description file says what other files may use
use bank.account

let acct = account.open("ann")
account.deposit(acct, 2500)
print(acct.owner, account.balance(acct))

let outcome = try account.withdraw(acct, 9000) catch e { e.data }
print(outcome)
