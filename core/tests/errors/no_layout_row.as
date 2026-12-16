layout head big
    kind 8 = 1
peek(data) =
    where len(data) <= 4 bytes
    table data
        head(h) -> h.kind
print peek(hex "01")
