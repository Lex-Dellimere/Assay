`three tasks pass numbers along two channels: one makes them, one squares them, one adds them`

def make = fun (out, count: int) -> {
    for (i in 1..count + 1) { out.send(i); }
    out.close();
};

def square = fun (inbox, out) -> {
    for (n in inbox) { out.send(n * n); }
    out.close();
};

def add = fun (inbox): num -> {
    var total = 0;
    for (n in inbox) { total += n; }
    ret total;
};

def numbers = channel(8), squares = channel(8);
def maker = spawn make(numbers, 100);
def squarer = spawn square(numbers, squares);
def adder = spawn add(squares);

printf("the squares of 1 to 100 add up to ?\n", adder.wait());
maker.wait();
squarer.wait();
