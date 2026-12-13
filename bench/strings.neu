`strings: build 300000 strings, join them, split the result and change case`

def run = fun () -> {
    def parts = [];
    for (i in 0..300000) { parts.push("item " + str(i)); }
    def back = parts.join(",").split(",");
    var total = 0;
    for (s in back) { total += #s.upper(); }
    ret total;
};

printf("?\n", run());
