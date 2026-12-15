`a var of a function that is never assigned again is a load error`

def tally = fun (items) -> {
    var count = #items;
    ret count;
};
