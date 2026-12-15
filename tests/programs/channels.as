`a channel carries copies of values between tasks, and a send waits while it is full`

def pipe = channel(8);
assert(type(pipe) == "channel" && fmt("?", pipe) == "channel", "Expected a channel value");
assert(#pipe == 0, "Expected an empty channel");
pipe.send(1);
pipe.send("two");
pipe.send([3, ["k": nil]]);
assert(#pipe == 3, "Expected three waiting values");
assert(pipe.receive() == 1 && pipe.receive() == "two", "Expected values in the order sent");
assert(?pipe.receive()[1]["k"] && #pipe == 0, "Expected deep data through a channel");

`what is sent is a copy`
def box = [1, 2];
pipe.send(box);
box.push(3);
assert(#pipe.receive() == 2, "Expected the value as it was at the send");

`a producer and a consumer with capacity 8`
def produce = fun (out, count: int) -> {
    for (i in 0..count) { out.send(i); }
    out.close();
    ret count;
};
def feeder = spawn produce(pipe, 1000);
var total = 0;
var seen = 0;
for (item in pipe) {
    assert(item == seen, "Expected the items in order");
    total += item;
    seen += 1;
}
assert(total == 499500 && seen == 1000 && feeder.wait() == 1000, "Expected every item once");

`for with two names counts the values`
def counted = channel(4);
def filler = spawn produce(counted, 4);
var places = 0;
for (at, item in counted) { places += at * 10 + item; }
assert(places == 66, "Expected the count beside each value");

`a closed channel gives what it still holds, then a failure`
def last = channel(2);
last.send("kept");
last.close();
last.close();
assert(last.receive() == "kept", "Expected the value sent before the close");
def ended = try last.receive() catch (e) e;
assert(ended.data == "closed", "Expected the data of the failure");
assert(ended.message == "channel.receive: the channel is closed", "Expected the message");
var after = 0;
for (item in last) { after += 1; }
assert(after == 0, "Expected no pass over a closed and empty channel");

`with capacity 0 a send waits for a receive`
def meet = channel();
def answers = channel(0);
def double = fun (inbox, outbox) -> {
    for (v in inbox) { outbox.send(v * 2); }
    outbox.close();
};
def doubler = spawn double(meet, answers);
for (i in 0..50) {
    meet.send(i);
    assert(answers.receive() == i * 2, "Expected the answer to each send");
}
meet.close();
assert(?doubler.wait() && (try answers.receive() catch (e) e.data) == "closed", "Expected the end");

`many producers and many consumers`
def lines = channel(3);
def sums = channel(8);
def emit = fun (out, from: int, count: int) -> {
    for (i in from..from + count) { out.send(i); }
};
def absorb = fun (inbox, outbox) -> {
    var acc = 0;
    for (v in inbox) { acc += v; }
    outbox.send(acc);
};
def emitters = [];
def absorbers = [];
for (k in 0..6) { emitters.push(spawn emit(lines, k * 100, 100)); }
for (k in 0..4) { absorbers.push(spawn absorb(lines, sums)); }
for (t in emitters) { t.wait(); }
lines.close();
var grand = 0;
for (k in 0..4) { grand += sums.receive(); }
for (t in absorbers) { t.wait(); }
assert(grand == 179700, "Expected each value to reach one consumer");

`channels and task values cross to tasks and through channels`
def relay = fun (inbox) -> {
    def reply = inbox.receive();
    def job = inbox.receive();
    reply.send(job.wait() + 1);
};
def square = fun (n: int): int -> n * n;
def control = channel(2);
def back = channel(1);
def relayer = spawn relay(control);
control.send(back);
control.send(spawn square(6));
assert(back.receive() == 37 && ?relayer.wait(), "Expected a channel and a task inside messages");
def same = channel(1);
same.send(back);
assert(same.receive() == back && back != same, "Expected one channel to equal itself");

`a task that ends closes nothing: the channel lives while a value holds it`
def leave = fun (out) -> out.send("left");
def kept = channel(1);
(spawn leave(kept)).wait();
assert(kept.receive() == "left", "Expected the value after its sender ended");

`import gives the traits`
assert((import "channel").send == kept.send, "Expected the channel trait");
assert((import "task").wait == relayer.wait, "Expected the task trait");
