`runs each file in tests/native as machine code and interpreted, and expects the same result`

def fs = import "fs", os = import "os";

def assay = os.args()[0];
var ran = 0;
for (name in fs.list("tests/native")) {
    def file = "tests/native/" + name;
    def fast = os.run([assay, "-u", file]);
    def slow = os.run([assay, "-u", "--no-native", file]);
    cond { str(fast) != str(slow): { error("\(file) differs:\n\(fast)\n\(slow)"); } }
    ran += 1;
}
printf("? files ran the same both ways\n", ran);
