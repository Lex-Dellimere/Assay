`arrays hold items by index and share them through every alias`

def grid = [[1, 2], [3, 4]];
assert(grid[1][0] == 3, "Expected nested items");
def row = grid[0];
row[1] = 12;
assert(grid[0][1] == 12, "Expected the row to be shared");

def seq = [10, 20, 30];
var i = 0;
var sum = 0;
loop (nil; i < 3; i += 1) { sum += seq[i]; }
assert(sum == 60, "Expected 60");
assert(seq[2 / 2] == 20, "Expected a computed whole index");
seq[i - 1] = 5;
assert(seq[2] == 5, "Expected an indexed write");
seq[i - 3 + 1] = seq[0] + seq[1];
assert(seq[1] == 30, "Expected a computed key and value");
