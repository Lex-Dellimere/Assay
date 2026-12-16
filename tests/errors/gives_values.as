# a gives that fails shows the value of each part of its test

fn pad(text: any, width: any) -> any
    gives r: len(r) == width and r[0] == text[0]
{
    text
}

print(pad("ab", 4))
