`import runs a module once and gives its value`

def shapes = import "../modules/shapes";
assert(shapes.area(3, 4) == 12, "Expected a function of the module");
assert(shapes.square(5) == 25, "Expected module functions to see the names of their module");

def again = import "../modules/shapes";
assert(again == shapes, "Expected the same value from a second import");
def user = import "../modules/uses_shapes";
assert(user.double_area(2, 3) == 12, "Expected a module to import a module beside it");
assert(shapes.loads() == 1, "Expected the module to run once");

assert((import "../modules/early") == "early", "Expected ret to give the module value");
assert((import "../modules/shapes.as") == shapes, "Expected the file name with its ending");

def in_fun = fun () -> (import "../modules/shapes").area(1, 1);
assert(in_fun() == 1, "Expected import inside a function");
