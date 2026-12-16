# a spec default must be nil, a boolean, a number or a string
use cli

print(cli.parse([], ["list": [1]]))
