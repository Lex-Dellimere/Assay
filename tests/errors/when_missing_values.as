# a when over one choice lists the values that no arm answers

type light = red | amber | green

fn go(l: light) -> bool {
    when l {
        green -> true
    }
}

print(go(green))
