`a runtime error lists the calls that led to it`

def boom = fun (x) -> x.missing;
def outer = fun (x) -> boom(x) + 1;
def holder = new nil { run: fun (v) -> outer(v) };

printf("start\n");
holder.run(new nil { a: 1 });
