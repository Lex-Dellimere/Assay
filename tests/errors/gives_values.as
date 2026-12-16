# a gives that fails shows the value of each part of its test

fn pad(text: str, width: int) -> str where len(text) > 1 and width == 2 * len(text)
    gives r: len(r) == width and r[0] == text[0]
{
    text
}

print(pad("ab", 4))
