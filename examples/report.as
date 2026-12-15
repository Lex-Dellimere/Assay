`reads sales as CSV text, keeps the rows whose code fits a pattern and prints a total a region`

def csv = import "csv", regex = import "regex";

def sales = "region,code,amount\nnorth,A-104,120.5\nsouth,B-220,80\nnorth,A-311,40\neast,X9,15\n";

def [header, ...rows] = csv.parse(sales);
def totals = [:];
for (row in rows) {
    def [region, code, amount] = row;
    def fits = regex.test("^[A-Z]-\\d{3}$", code);
    cond { fits: { totals[region] = (totals[region] ?? 0) + num(amount); } }
}

printf("? rows under ?\n", #rows, header.join(", "));
for (region, total in totals) {
    printf("\(region) sold \(total)\n");
}
