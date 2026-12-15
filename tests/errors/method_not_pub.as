# a method that is not pub stays in its file

use lib.secret

let c = secret.box { n: 2 }
print(c.outer(), c.peek())
