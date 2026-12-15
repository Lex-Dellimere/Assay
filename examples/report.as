# reads sales as csv text, keeps the rows whose code fits a pattern and prints a total a region

let csv = import "csv", regex = import "regex"

let sales = "region,code,amount\nnorth,A-104,120.5\nsouth,B-220,80\nnorth,A-311,40\neast,X9,15\n"

let [header, ...rows] = csv.parse(sales)
let totals = [:]
for row in rows {
    let [region, code, amount] = row
    let fits = regex.test("^[A-Z]-\\d\{3}$", code)
    when { fits -> { totals[region] = (totals[region] ?? 0) + num(amount) } }
}

print("{len(rows)} rows under {header.join(", ")}")
for region, total in totals {
    print("{region} sold {total}")
}
