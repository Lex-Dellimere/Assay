`many short lived strings are collected and the live ones keep their text`

def keep = "keeper" + "!";
var i = 0;
var total = 0;
loop (nil; i < 60000; i += 1) {
    def s = fmt("item ? of ?", i, "sixty thousand");
    total += #s;
}
assert(keep == "keeper!", "Expected a live string to survive collections");
assert(total > 600000, "Expected every string to have its length");

var long = "x";
i = 0;
loop (nil; i < 18; i += 1) { long = long + long; }
assert(#long == 262144, "Expected doubling to reach 2 to the power 18 bytes");
assert(long[262143] == 'x', "Expected the last byte to be there");
