# os

`def os = import "os";`

- `os.args()` returns the command line arguments after the program name, as an array of strings.
- `os.env(name)` returns the value of an environment variable, or `nil` when it is not set.
- `os.exit(code)` ends the program at once with an exit status. `code` is 0 when left out.
- `os.run(command, input)` runs a program and waits for it to end. `command` is an array of
  strings: the program, found on `PATH` when its name has no `/`, and its arguments. `input`
  is fed to its standard input and may be left out. The result is a map with `"status"`,
  the exit status, and `"out"` and `"err"`, what the program wrote to standard output and
  standard error. A program that a signal ends has the status 128 plus the signal number.

`os.run` raises a failure with the data `"not_found"` when the program does not exist. No shell
reads the command, so a space or a quote in an argument needs no care.

## Example

```lepton
def os = import "os";

def sorted = os.run(["sort"], "pear\napple\nfig\n");
printf("?\n", sorted["out"].split());
printf("status ?\n", os.run(["sh", "-c", "exit 3"])["status"]);
printf("?\n", try os.run(["no-such-program"]) catch (e) e.data);
printf("? arguments, home is set: ?\n", #os.args(), !?os.env("HOME"));
```
