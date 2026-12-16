# a spec cannot name an option rest
use cli

print(cli.parse([], ["rest": 1]))
