# stock as a typed map, read from json and restocked by a function that keeps a promise

let json = import "json"

type count = int where it >= 0
type stock = [str: count]

fn restock(s: stock, item: str, amount: count) -> stock
    gives r: r[item] == (s[item] ?? 0) + amount
{
    let out = s.copy()
    out[item] = (s[item] ?? 0) + amount
    return out
}

let shelf = restock(json.parse("\{\"tea\": 4, \"rice\": 0}"), "rice", 12)
print(json.text(shelf))
print(try json.parse("\{\"tea\": ") catch e { e.data })
