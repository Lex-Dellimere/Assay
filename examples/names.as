# a macro writes a choice and a function that names each alternative from one list of words

macro choice(name, words) {
    var alts = ""
    var arms = ""
    for word in words.split(" ") {
        alts = when { alts == "" -> word, else -> "{alts} | {word}" }
        arms = arms + "        {word} -> \"{word}\"\n"
    }
    let named = "fn {name}_name(s: {name}) -> str \{\n    when s \{\n{arms}    }\n}\n"
    return "type {name} = {alts}\n{named}"
}

choice(state, "idle running done")

fn next(s: state) -> state {
    when s {
        idle -> running
        running -> done
        done -> done
    }
}

var now = idle
print(state_name(now))
for now != done {
    now = next(now)
    print(state_name(now))
}
