# a table is the one way to choose: rows are tried from the top, and the first that fits is taken

# rows that match a value, with every value covered, so no otherwise row is needed
parity(n) =
    table n & 1
        0 -> 0
        1 -> 1

# rows that match a range
class(port) =
    where port >= 0 and port <= 65535
    table port
        0..1023      -> 1
        1024..49151  -> 2
        otherwise    -> 3

# rows that are tests, with and
grade(score, late) =
    where score >= 0 and score <= 100
    where late >= 0 and late <= 30
    table
        score >= 90 and late = 0 -> 4
        score >= 90              -> 3
        score >= 50 and late < 7 -> 2
        score >= 50              -> 1
        otherwise                -> 0

# a table as the value of a name, and a table inside a row
shape(a, b) =
    where a >= 0 and a <= 3
    where b >= 0 and b <= 3
    kind = table a
        0 -> 10
        1 -> 20
        otherwise ->
            table b
                0 -> 30
                otherwise -> 40
    kind + a

print parity(6), parity(7)
print class(80), class(8080), class(60000)
print grade(95, 0), grade(95, 3), grade(60, 3), grade(60, 9), grade(10, 0)
print shape(0, 0), shape(1, 2), shape(2, 0), shape(3, 3)
