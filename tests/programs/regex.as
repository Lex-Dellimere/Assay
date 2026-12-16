# the regex module: finding, replacing, splitting and bad patterns
use regex
use time

fn show(m: map?) -> str where m == nil or m.has("groups") {
    when { m == nil -> { return "none" } }
    var out = "{m["start"]} {m["end"]}"
    for g in m["groups"] { out += when { g == nil -> " -", else -> " <" + g + ">" } }
    return out
}

# find must give the start, the end and each group as written in the third argument
fn expect(pattern: str, subject: str, wanted: str) -> nil
    where show(regex.find(pattern, subject)) == wanted {
        let got = show(regex.find(pattern, subject))
        assert(got == wanted, "Expected {pattern} on {subject} to give {wanted}, not {got}")
    }

# literal bytes, the dot and escapes
expect("abc", "abc", "0 3")
expect("abc", "xabcy", "1 4")
expect("abc", "ababc", "2 5")
expect("abc", "ab", "none")
expect("", "abc", "0 0")
expect("", "", "0 0")
expect("a.c", "abc", "0 3")
expect("a.c", "a\nc", "none")
expect("a.c", "ac", "none")
expect(".", "\n", "none")
expect("..", "a\nbc", "2 4")
expect("\\.", "a.b", "1 2")
expect("a\\.b", "axb", "none")
expect("a\\+", "a+", "0 2")
expect("\\(\\)", "()", "0 2")
expect("\\[x\\]", "[x]", "0 3")
expect("\\\{2\\}", "\{2}", "0 3")
expect("\\\\", "a\\b", "1 2")
expect("\\^\\$", "^$", "0 2")
expect("\\|", "a|b", "1 2")
expect("\\*", "*", "0 1")
expect("\\?", "a?", "1 2")
expect("\\/", "/", "0 1")
expect("\\-", "-", "0 1")
expect("\\n", "a\nb", "1 2")
expect("\\t", "a\tb", "1 2")
expect("\\r", "\r\n", "0 1")
expect("\\x41", "xAy", "1 2")
expect("\\x7f", "\x7F", "0 1")
expect("(?-u)\\xE9", "caf\xE9", "3 4")
expect("\\x00", "a\x00b", "1 2")

# classes
expect("[abc]", "xbz", "1 2")
expect("[abc]", "xyz", "none")
expect("[a-c]+", "zabcabd", "1 6")
expect("[^abc]+", "abxyzc", "2 5")
expect("[^a]", "a", "none")
expect("[a-cx-z]+", "abwxyzc", "0 2")
expect("[a\\-c]+", "a-cb", "0 3")
expect("[-a]+", "b-a-", "1 4")
expect("[a-]+", "b-a-", "1 4")
expect("[]a]+", "x]a]", "1 4")
expect("[^]a]+", "]axy]", "2 4")
expect("[\\]]", "a]", "1 2")
expect("[\\\\]+", "a\\\\b", "1 3")
expect("[\\^a]+", "b^a", "1 3")
expect("[a^]+", "b^a", "1 3")
expect("[\\d]+", "ab123c", "2 5")
expect("[\\D]+", "12ab3", "2 4")
expect("[\\w.]+", "--a.b_c--", "2 7")
expect("[\\s,]+", "a, \tb", "1 4")
expect("[^\\s]+", "  ab c", "2 4")
expect("[^\\d\\s]+", "1 ab 2", "2 4")
expect("[\\x41-\\x43]+", "xABCD", "1 4")
expect("[\\n]", "a\nb", "1 2")
expect("[\\t-\\r]+", "a\t\n\rb", "1 4")
expect("[.]", "a.b", "1 2")
expect("[*+?]+", "a+*?b", "1 4")
expect("[(|)]+", "a(|)b", "1 4")
expect("[$^]+", "a^$b", "1 3")
expect("(?-u)[\\xE0-\\xFF]+", "caf\xE9\xE8x", "3 5")
expect("[a-a]", "a", "0 1")

# kinds of byte
expect("\\d+", "abc123def", "3 6")
expect("\\d", "abc", "none")
expect("\\D+", "123abc456", "3 6")
expect("\\w+", "  foo_bar9  ", "2 10")
expect("\\W+", "foo, bar", "3 5")
expect("\\s+", "foo \t\n bar", "3 7")
expect("\\S+", "  foo  ", "2 5")
expect("\\d\\d-\\d\\d", "on 12-34", "3 8")
expect("\\w\\s\\w", "a b", "0 3")

# word edges
expect("\\bfoo\\b", "a foo b", "2 5")
expect("\\bfoo\\b", "afoo b", "none")
expect("\\bfoo\\b", "foo", "0 3")
expect("\\bfoo", "foobar", "0 3")
expect("foo\\b", "foobar", "none")
expect("\\b", "", "none")
expect("\\b", "a", "0 0")
expect("\\b\\w", "ab cd", "0 1")
expect("\\w\\b", "ab cd", "1 2")
expect("\\Boo", "foo", "1 3")
expect("\\Bfoo", "foo", "none")
expect("\\B", "", "0 0")
expect("\\B", "ab", "1 1")
expect("a\\b", "a", "0 1")
expect("\\b-", "a-b", "1 2")

# the start and the end of the text
expect("^abc", "abcabc", "0 3")
expect("^abc", "xabc", "none")
expect("abc$", "abcabc", "3 6")
expect("abc$", "abcx", "none")
expect("^$", "", "0 0")
expect("^$", "a", "none")
expect("^", "abc", "0 0")
expect("$", "abc", "3 3")
expect("^a*$", "aaa", "0 3")
expect("^a*$", "aab", "none")
expect("a^b", "ab", "none")
expect("a$b", "ab", "none")
expect("(^a)", "ab", "0 1 <a>")
expect("(a$)", "ba", "1 2 <a>")
expect("^^a", "a", "0 1")
expect("a$$", "a", "0 1")
expect("x*$", "axx", "1 3")
expect("^\\n", "\na", "0 1")
expect("a\\n$", "a\n", "0 2")

# groups
expect("(a)", "xay", "1 2 <a>")
expect("(a)(b)(c)", "abc", "0 3 <a> <b> <c>")
expect("(a(b)c)", "abc", "0 3 <abc> <b>")
expect("((a)(b))", "ab", "0 2 <ab> <a> <b>")
expect("(a)", "b", "none")
expect("()", "a", "0 0 <>")
expect("(a*)", "aaa", "0 3 <aaa>")
expect("(a*)b", "aab", "0 3 <aa>")
expect("(a+)(b+)", "aabbb", "0 5 <aa> <bbb>")
expect("(?:a)(b)", "ab", "0 2 <b>")
expect("(?:a|b)+", "abbac", "0 4")
expect("(?:ab)+", "ababa", "0 4")
expect("(?:)", "a", "0 0")
expect("((?:a)b)", "ab", "0 2 <ab>")
expect("(a)?b", "b", "0 1 -")
expect("(a)?b", "ab", "0 2 <a>")
expect("(a)?(b)?(c)?", "ac", "0 2 <a> - <c>")
expect("(a|b)", "b", "0 1 <b>")
expect("(a)|(b)", "b", "0 1 - <b>")
expect("(a)|(b)", "a", "0 1 <a> -")
expect("((a)|(b))+", "ab", "0 2 <b> <a> <b>")
expect("(a|ab)(c|bcd)(d*)", "abcd", "0 4 <a> <bcd> <>")
expect("(a+|b+)*c", "aabbc", "0 5 <bb>")

# branches
expect("a|b", "a", "0 1")
expect("a|b", "b", "0 1")
expect("a|b", "c", "none")
expect("ab|cd", "xcd", "1 3")
expect("a|ab", "ab", "0 1")
expect("ab|a", "ab", "0 2")
expect("a||b", "b", "0 0")
expect("|a", "a", "0 0")
expect("a|", "b", "0 0")
expect("(|a)", "a", "0 0 <>")
expect("(a|)", "a", "0 1 <a>")
expect("(a|)b", "b", "0 1 <>")
expect("abc|abd", "abd", "0 3")
expect("a(b|c)d", "acd", "0 3 <c>")
expect("a(b|c|)d", "ad", "0 2 <>")
expect("(a|b)*c", "abac", "0 4 <a>")
expect("(a|ab)(bc|c)", "abc", "0 3 <a> <bc>")
expect("(ab|a)(bc|c)", "abc", "0 3 <ab> <c>")
expect("x(a|b|c|d|e)y", "xdy", "0 3 <d>")
expect("a|b|c|d|e", "e", "0 1")
expect("(?:a|b)|(c)", "c", "0 1 <c>")
expect("foo|foobar", "foobar", "0 3")
expect("foobar|foo", "foobar", "0 6")

# repeats, greedy and lazy
expect("a*", "aaa", "0 3")
expect("a*", "baa", "0 0")
expect("a*b", "aaab", "0 4")
expect("a*b", "b", "0 1")
expect("a+", "aaa", "0 3")
expect("a+", "b", "none")
expect("a+b", "aab", "0 3")
expect("a?", "a", "0 1")
expect("a?", "b", "0 0")
expect("a?b", "b", "0 1")
expect("a?b", "ab", "0 2")
expect("a??b", "ab", "0 2")
expect("a*?", "aaa", "0 0")
expect("a*?b", "aaab", "0 4")
expect("a+?", "aaa", "0 1")
expect("a+?b", "aab", "0 3")
expect("a??", "a", "0 0")
expect("(a*?)(a*)", "aaa", "0 3 <> <aaa>")
expect("(a*)(a*?)", "aaa", "0 3 <aaa> <>")
expect("(a+?)(a*)", "aaa", "0 3 <a> <aa>")
expect("(a??)(a?)", "a", "0 1 <> <a>")
expect("(.*)x", "axbx", "0 4 <axb>")
expect("(.*?)x", "axbx", "0 2 <a>")
expect("(.+)x", "axbx", "0 4 <axb>")
expect("(.+?)x", "axbx", "0 2 <a>")
expect("(.*)(.*)", "ab", "0 2 <ab> <>")
expect("(.*?)(.*?)$", "ab", "0 2 <> <ab>")
expect("<.*>", "<a><b>", "0 6")
expect("<.*?>", "<a><b>", "0 3")
expect("<[^>]*>", "<a><b>", "0 3")

# counts
expect("a\{2}", "aaa", "0 2")
expect("a\{2}", "a", "none")
expect("a\{2,}", "aaaa", "0 4")
expect("a\{2,}", "a", "none")
expect("a\{2,3}", "aaaa", "0 3")
expect("a\{2,3}", "aa", "0 2")
expect("a\{0}", "aa", "0 0")
expect("a\{0}b", "ab", "1 2")
expect("a\{0,}", "aa", "0 2")
expect("a\{0,1}", "aa", "0 1")
expect("a\{1}", "aa", "0 1")
expect("a\{1,}", "aa", "0 2")
expect("a\{3}", "aa", "none")
expect("(ab)\{2}", "ababab", "0 4 <ab>")
expect("(ab)\{2,}", "ababab", "0 6 <ab>")
expect("(ab)\{1,2}", "ababab", "0 4 <ab>")
expect("(a)\{3}", "aaa", "0 3 <a>")
expect("(a|b)\{3}", "abab", "0 3 <a>")
expect("[ab]\{2,3}", "ababa", "0 3")
expect("\\d\{3}-\\d\{4}", "call 555-1234 now", "5 13")
expect("a\{2}?", "aaa", "0 2")
expect("a\{2,}?", "aaaa", "0 2")
expect("a\{2,3}?", "aaaa", "0 2")
expect("a\{0,2}?b", "aab", "0 3")
expect("(a\{1,2})\{2}", "aaaa", "0 4 <aa>")
expect("(a\{1,2}?)\{2}", "aaaa", "0 2 <a>")
expect("}", "}", "0 1")
expect("a\\\{", "a\{", "0 2")
expect("a\\\{2\\}", "a\{2}", "0 4")
expect("x\{10}", "xxxxxxxxxxx", "0 10")
expect("x\{1,10}y", "xxxxxy", "0 6")

# repeats of a group that can match nothing
expect("(a*)*", "b", "0 0 <>")
expect("(a*)+", "b", "0 0 <>")
expect("(a+)*", "aa", "0 2 <aa>")
expect("(a+)*", "b", "0 0 -")
expect("(a|b)*", "ab", "0 2 <b>")
expect("(a*)?", "a", "0 1 <a>")
expect("(a?)?", "a", "0 1 <a>")
expect("(a??)*", "a", "0 0 <>")
expect("(a*?)*", "a", "0 0 <>")
expect("(a*)*?", "a", "0 0 -")
expect("(?:a*)*b", "c", "none")
expect("(|a)+", "a", "0 0 <>")
expect("(|a)*", "a", "0 0 <>")
expect("()*", "a", "0 0 <>")
expect("()+", "a", "0 0 <>")

# patterns from daily use
expect("(a*)(b*)(c*)", "aabbcc", "0 6 <aa> <bb> <cc>")
expect("^(a+)(b+)?(c+)?$", "aacc", "0 4 <aa> - <cc>")
expect("^(\\w+)\\s(\\w+)$", "hello world", "0 11 <hello> <world>")
expect("(\\w+)@(\\w+)\\.com", "mail bob@example.com now", "5 20 <bob> <example>")
expect("^(\\d+)\\.(\\d+)\\.(\\d+)$", "1.22.333", "0 8 <1> <22> <333>")
expect("(\\d+)-(\\d+)", "10-20-30", "0 5 <10> <20>")
expect("^[\\w.+-]+@\\w+\\.\\w+$", "a.b+c@d.ef", "0 10")
expect("^(?:(\\d+)|(\\w+))$", "abc", "0 3 - <abc>")
expect("^(?:(\\d+)|(\\w+))$", "123", "0 3 <123> -")
expect("(a)(?:b|(c))", "ac", "0 2 <a> <c>")
expect("(a)(?:b|(c))", "ab", "0 2 <a> -")
expect("(?:(a)|b)*", "ab", "0 2 <a>")
expect("(?:(a)|(b))*", "ab", "0 2 <a> <b>")
expect("(?:(a)|(b))+", "ba", "0 2 <a> <b>")
expect("((a)|b)+", "ab", "0 2 <b> <a>")
expect("(a(b)?)+", "aba", "0 3 <a> <b>")
expect("(a(b)?)*", "abab", "0 4 <ab> <b>")
expect("(a|(b))*", "ba", "0 2 <a> <b>")
expect("([ab])([ab])", "ba", "0 2 <b> <a>")
expect("^(.)(.)(.)$", "abc", "0 3 <a> <b> <c>")
expect("(.)\\.(.)", "a.b", "0 3 <a> <b>")
expect("[a-z]+\\d*", "abc123 de", "0 6")
expect("(?:[a-z]+\\d*)+", "abc123de4 f", "0 9")
expect("\\w+\\s*=\\s*\\d+", "x  =  42;", "0 8")
expect("\"[^\"]*\"", "say \"hi\" and \"bye\"", "4 8")
expect("'(?:[^'\\\\]|\\\\.)*'", "x 'it\\'s' y", "2 9")
expect("#.*", "code # note\nmore", "5 11")
expect("^\\s*$", "   ", "0 3")
expect("^\\s*$", " a ", "none")
expect("\\s*", "a", "0 0")
expect("(\\s*)a(\\s*)", "  a ", "0 4 <  > < >")
expect("0x[0-9a-fA-F]+", "val 0xFf9g", "4 9")
expect("[+-]?\\d+(?:\\.\\d+)?", "x -12.50y", "2 8")
expect("[+-]?\\d+(\\.\\d+)?", "x 7 y", "2 3 -")
expect("(\\d+)(px|em|%)", "width: 100% ", "7 11 <100> <%>")
expect("https?://[^\\s/]+", "go to http://example.org/x", "6 24")
expect("(https?)://([^/:]+)(?::(\\d+))?", "https://host:8080/p", "0 17 <https> <host> <8080>")
expect("(https?)://([^/:]+)(?::(\\d+))?", "http://host/p", "0 11 <http> <host> -")

# bytes above 127 and lines
expect("(?-u)\\xE9+", "\xE9\xE9a", "0 2")
expect("[^\\x00-\\x7F]+", "ab\xC3\xA9cd", "2 4")
expect("(?-u).+", "\xFF\x00\xFE", "0 3")
expect("a.*b", "a\nb", "none")
expect("a[^x]*b", "a\nb", "0 3")
expect("a\\sb", "a\nb", "0 3")

# text is read as UTF-8 unless the pattern says (?-u)
expect("\\w+", "café x", "0 5")
expect("(?-u)\\w+", "caf\xC3\xA9 x", "0 3")
expect(".", "é", "0 2")
expect("(?-u).", "é", "0 1")
expect("(?i)É", "café", "3 5")
expect("\\p\{Greek}+", "ab αβγ cd", "3 9")
expect("(?i)abc", "xABC", "1 4")
expect("(?s)a.b", "a\nb", "0 3")
expect("(?m)^b$", "a\nb\nc", "2 3")
expect("(?P<year>\\d+)-(\\d+)", "on 2026-12", "3 10 <2026> <12>")
expect("a**", "aaa", "0 3")

# patterns that take a backtracking matcher exponential time
expect("(a|b|c|d)+e", "abcde", "0 5 <d>")
expect("(a+)+b", "aaab", "0 4 <aaa>")
expect("(a+)+b", "aaa", "none")
expect("(x+x+)+y", "xxxxxy", "0 6 <xxxxx>")
expect("(x+x+)+y", "xxxxx", "none")
expect("a.c.e", "abcde", "0 5")
expect("aa*a", "aaaa", "0 4")
expect("a*a*a*b", "aaab", "0 4")
expect("(aa|a)*b", "aaab", "0 4 <a>")
expect("(a|aa)*b", "aaab", "0 4 <a>")
expect("(a|aa)+", "aaa", "0 3 <a>")
expect("(aa|a)+", "aaa", "0 3 <a>")
expect("((a|aa)+)(a*)", "aaa", "0 3 <aaa> <a> <>")
expect("(a*)+b", "b", "0 1 <>")

# the empty text and bytes that need an escape
expect("x*", "", "0 0")
expect("x+", "", "none")
expect("(x)?", "", "0 0 -")
expect("(x)*", "", "0 0 -")
expect("^(x)*$", "", "0 0 -")
expect("the", "The the", "4 7")
expect("[Tt]he", "The the", "0 3")
expect("T", "t", "none")
expect("\\$\\d+", "cost $15", "5 8")
expect("\\^", "a^b", "1 2")
expect("a\\|b", "a|b", "0 3")
expect("[a\\]b]+", "a]b", "0 3")
expect("\\[(\\d+)\\]", "x[42]", "1 5 <42>")
expect("(\\()|(\\))", ")", "0 1 - <)>")
expect("\\\\(.)", "a\\nb", "1 3 <n>")

# find starts where it is told, and ^ and \b still look at the whole text
let hit = regex.find("(\\w+)@(\\w+)(\\.org)?", "to ann@home now")
assert(hit["start"] == 3 and hit["end"] == 11 and hit["text"] == "ann@home", "Expected the match")
assert(str(hit["groups"]) == "[\"ann\", \"home\", nil]", "Expected nil for a group left out")
assert("to ann@home now".slice(hit["start"], hit["end"]) == hit["text"], "Expected byte indexes")
assert(regex.find("a", "aXa", 1)["start"] == 2, "Expected find to start at its third argument")
assert(regex.find("^a", "aa", 1) == nil, "Expected ^ to hold only at byte 0")
assert(
    regex.find("\\bb", "ab", 1) == nil,
    "Expected a word edge to see the byte before the start"
)
assert(
    regex.find("", "ab", 2)["start"] == 2 and regex.find("", "ab", 3) == nil,
    "Expected the end"
)
assert(regex.find("a", "ab", -5)["start"] == 0, "Expected a negative start to mean 0")
assert(
    regex.find("a$", "a\n") == nil and regex.find(".", "\n") == nil,
    "Expected $ and . to be strict"
)

# is_match
assert(
    regex.is_match("b+", "abbc") and not regex.is_match("^b", "abbc"),
    "Expected test to give a boolean"
)
assert(regex.is_match("", "") and not regex.is_match("a", ""), "Expected test on the empty text")

# find_all
fn spans(pattern: str, subject: str) -> str {
    let places = []
    for m in regex.find_all(pattern, subject) { places.push("{m["start"]}-{m["end"]}") }
    return places.join(" ")
}
assert(spans("\\d+", "a1 b22 c333") == "1-2 4-6 8-11", "Expected every match in order")
assert(spans("aa", "aaaaa") == "0-2 2-4", "Expected matches not to overlap")
assert(spans("x", "abc") == "" and len(regex.find_all("x", "")) == 0, "Expected no match")
assert(spans("a*", "baac") == "0-0 1-3 4-4", "Expected no empty match right after a match")
assert(spans("", "ab") == "0-0 1-1 2-2", "Expected an empty match at each place")
assert(spans("a??", "aa") == "0-0 1-1 2-2", "Expected the empty match each time")
assert(
    spans("^a", "aaa") == "0-1" and spans("a$", "aaa") == "2-3",
    "Expected anchors to hold once"
)
assert(spans("\\b", "ab cd") == "0-0 2-2 3-3 5-5", "Expected each word edge")
assert(spans("", "éa") == "0-0 2-2 3-3", "Expected no empty match inside a character")
let pairs = regex.find_all("(\\w)=(\\d)?", "a=1 b=")
assert(len(pairs) == 2 and pairs[0]["text"] == "a=1", "Expected a map for each match")
assert(
    pairs[0]["groups"][1] == "1" and pairs[1]["groups"][1] == nil,
    "Expected the groups of each match"
)
assert(regex.count("a", "banana") == 3 and regex.count("x", "banana") == 0, "Expected a count")
assert(regex.count("", "ab") == 3, "Expected a match at each place")

# replace_all and replace
assert(regex.replace_all("\\d+", "a1 b22", "#") == "a# b#", "Expected every match to be replaced")
assert(regex.replace("\\d+", "a1 b22", "#") == "a# b22", "Expected the first match to be replaced")
assert(
    regex.replace_all("(\\w+)@(\\w+)", "ann@home bob@work", "$2:$1") == "home:ann work:bob",
    "Expected $1 and $2 to be the groups"
)
assert(
    regex.replace("(\\w+)@(\\w+)", "ann@home bob@work", "$2:$1") == "home:ann bob@work",
    "Expected only the first match to change"
)
assert(regex.replace_all("b", "abc", "[$0$0]") == "a[bb]c", "Expected $0 to be the match")
assert(regex.replace_all("b", "abc", "$$1") == "a$1c", "Expected $$ to be a dollar sign")
assert(
    regex.replace_all("(b)|(c)", "abc", "<$1|$2|$3>") == "a<b||><|c|>",
    "Expected nothing for a group that took no part or does not exist"
)
assert(regex.replace_all("b", "abc", "$") == "a$c", "Expected a dollar at the end to stay")
assert(regex.replace_all("b", "abc", "$x") == "ac", "Expected nothing for a name that is no group")
assert(
    regex.replace_all("(a)(b)(c)(d)(e)(f)(g)(h)(i)(j)", "abcdefghij", "$9$10") == "ij",
    "Expected $10 to be the tenth group"
)
assert(
    regex.replace_all("(?P<w>b)", "abc", "[$w][$\{w}x][$wx]") == "a[b][bx][]c",
    "Expected a name to take all the letters that follow"
)
assert(
    regex.replace_all("(a+)(b*)", "aab ab a", "${2}${1}") == "baa ba a",
    "Expected swapped groups"
)
assert(regex.replace_all("a*", "baac", "-") == "-b-c-", "Expected empty matches to be replaced")
assert(regex.replace_all("", "ab", "-") == "-a-b-", "Expected the empty pattern at each place")
assert(regex.replace_all("x", "abc", "y") == "abc", "Expected no change without a match")
assert(
    regex.replace_all("^", "ab", ">") + regex.replace_all("$", "ab", "<") == ">abab<",
    "Expected ends"
)
assert(regex.replace_all("\\s+", " a  b ", "") == "ab", "Expected an empty replacement")
assert(regex.replacen("a", "aaaa", 2, "b") == "bbaa", "Expected two matches to change")
assert(regex.replacen("a", "aaaa", 0, "b") == "bbbb", "Expected 0 to change every match")

# split and splitn
assert(regex.split(",\\s*", "a, b,c").join("|") == "a|b|c", "Expected the pieces between matches")
assert(regex.split(",", "a,,b,").join("|") == "a||b|", "Expected empty pieces to be kept")
assert(regex.split(",", ",a").join("|") == "|a", "Expected an empty first piece")
assert(regex.split("\\s+", "  two  words ").join("|") == "|two|words|", "Expected both ends")
assert(regex.split("", "abc").join("|") == "|a|b|c|", "Expected a cut at each place")
assert(regex.split("", "éa").join("|") == "|é|a|", "Expected no cut inside a character")
assert(
    len(regex.split(",", "")) == 1 and regex.split(",", "")[0] == "",
    "Expected one empty piece"
)
assert(len(regex.split("x", "abc")) == 1, "Expected the whole text without a match")
assert(regex.split("(,)|(;)", "a,b;c").join("|") == "a|b|c", "Expected only the pieces")
assert(regex.splitn(",", "a,b,c,d", 2).join("|") == "a|b,c,d", "Expected at most two pieces")
assert(regex.splitn(",", "a,b,c,d", 0).join("|") == "a|b|c|d", "Expected 0 to cut every match")

# escape
assert(regex.escape("a.b*(c)") == "a\\.b\\*\\(c\\)", "Expected each meta byte to be escaped")
assert(regex.is_match(regex.escape("1+1=[2]?"), "so 1+1=[2]? yes"), "Expected a literal match")

# bad patterns
fn reason(pattern: str) -> any { try regex.is_match(pattern, "") catch e { e.message } }
let problems = [
    ["a(b", "unclosed group at byte 1"],
    ["a)b", "unopened group at byte 1"],
    ["(?=a)", "look-around is not supported at byte 0"],
    ["(?<=a)", "look-around is not supported at byte 0"],
    ["(a)\\1", "backreferences are not supported at byte 3"],
    ["*a", "repetition operator without anything to repeat at byte 0"],
    ["a|+", "repetition operator without anything to repeat at byte 2"],
    ["(?)", "empty flag group at byte 0"],
    ["(?z)", "unrecognized flag at byte 2"],
    ["(*)", "repetition operator without anything to repeat at byte 1"],
    ["[a", "unclosed character class at byte 0"],
    ["[]", "unclosed character class at byte 0"],
    ["[z-a]", "range is out of order at byte 1"],
    ["[a-\\d]", "a class cannot end a range at byte 1"],
    ["\\q", "unrecognized escape at byte 0"],
    ["\\x4", "invalid hex escape at byte 0"],
    ["\\pX", "unknown Unicode property at byte 0"],
    ["[\\b]", "assertion not allowed in a class at byte 1"],
    ["a\\", "incomplete escape at end of pattern at byte 1"],
    ["a\{2,1}", "repetition range is out of order at byte 1"],
    ["a\{100001}", "repetition count is too big at byte 1"],
    ["a\{", "unclosed counted repetition at byte 1"],
    ["a\{x}", "invalid counted repetition at byte 1"],
    ["(a\{1000})\{1000}", "compiled pattern is too big at byte 0"],
    ["(".repeat(300) + ")".repeat(300), "groups nest too deeply at byte 250"]
]
for problem in problems {
    let said = reason(problem[0])
    assert(said == "regex.is_match: " + problem[1], "Expected {problem[1]}, not {said}")
}
assert(
    reason("a\{1000}") == false and reason("(a\{1000})\{9}") == false,
    "Expected patterns in range"
)
assert(try regex.find("(", "") catch e { e.data } == "syntax", "Expected the kind of the failure")
assert(try regex.find_all("(", "") catch e { e.data } == "syntax", "Expected find_all to fail")
assert(try regex.replace_all(")", "", "") catch e { e.data } == "syntax", "Expected a failure")
assert(try regex.replace("(?=a)", "", "") catch e { e.data } == "syntax", "Expected a failure")
assert(try regex.count("[", "") catch e { e.data } == "syntax", "Expected count to fail")
assert(try regex.splitn("[", "", 2) catch e { e.data } == "syntax", "Expected splitn to fail")
assert(try regex.split("[", "") catch e { e.data } == "syntax", "Expected split to fail")
assert(regex.is_match("^a\{1000}$", "a".repeat(1000)), "Expected the largest count to match")
assert(
    not regex.is_match("^a\{1000}$", "a".repeat(999)),
    "Expected the largest count to need them all"
)

# more patterns than the module keeps compiled
var kept = 0
for round in 0..3 {
    for i in 0..20 {
        when { regex.is_match("^n" + str(i) + "$", "n7") -> { kept += 1 } }
    }
}
assert(kept == 3, "Expected each pattern to mean the same on every pass")

# time grows with the text and never with the ways a pattern could match
let started = time.mono_ns()
let long = "a".repeat(30000)
assert(not regex.is_match("(a*)*b", long), "Expected no match without a b")
assert(not regex.is_match("(a+)+$", long + "b"), "Expected no match before the b")
assert(not regex.is_match("(x+x+)+y", "x".repeat(30000)), "Expected no match without a y")
assert(regex.find("(a|aa)+$", long)["end"] == 30000, "Expected the whole text")
assert(regex.find("^(a?)\{30}a\{30}$", "a".repeat(30))["end"] == 30, "Expected thirty bytes")
assert(len(regex.find_all("a?", long)) == 30000, "Expected a match for each byte")
assert(len(regex.replace_all("a*?", long, "-")) == 60001, "Expected a dash around each byte")
assert(len(regex.split("", long)) == 30002, "Expected a piece for each byte and the two ends")
assert(time.since_ns(started) < 500000000, "Expected linear time")

# twenty groups on 100 KB of text
let wide = "(a*)".repeat(20)
let big = "a".repeat(100000)
let wide_started = time.mono_ns()
let whole = regex.find("^" + wide + "$", big)
assert(whole["end"] == 100000 and len(whole["groups"]) == 20, "Expected twenty groups")
assert(whole["groups"][0] == big and whole["groups"][19] == "", "Expected group 1 to take all")
let ends = regex.find(wide + "b", big + "b")
assert(ends["end"] == 100001 and ends["groups"][0] == big, "Expected a match that ends at the b")
let twenty = "(a)(b)".repeat(10)
let rows = regex.find_all(twenty, "ab".repeat(50000))
assert(len(rows) == 5000 and rows[4999]["groups"][19] == "b", "Expected a match of twenty groups")
assert(
    len(regex.replace_all(twenty, "ab".repeat(50000), "$1")) == 5000,
    "Expected a replacement that reads groups"
)
assert(time.since_ns(wide_started) < 5000000000, "Expected linear time with many groups")
