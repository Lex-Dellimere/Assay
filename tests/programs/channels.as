# a channel carries copies of values between tasks, and a send waits while it is full
use channel
use task

let pipe = channel(8)
assert(type(pipe) == "channel" and str(pipe) == "channel", "Expected a channel value")
assert(len(pipe) == 0, "Expected an empty channel")
pipe.send(1)
pipe.send("two")
pipe.send([3, ["k": nil]])
assert(len(pipe) == 3, "Expected three waiting values")
assert(pipe.receive() == 1 and pipe.receive() == "two", "Expected values in the order sent")
assert(pipe.receive()[1]["k"] == nil and len(pipe) == 0, "Expected deep data through a channel")

# what is sent is a copy
let box = [1, 2]
pipe.send(box)
box.push(3)
assert(len(pipe.receive()) == 2, "Expected the value as it was at the send")

# a producer and a consumer with capacity 8
fn produce(out: any, count: int) -> int where type(out) == "channel" {
    for i in 0..count { out.send(i) }
    out.close()
    return count
}
let feeder = spawn produce(pipe, 1000)
var total = 0
var seen = 0
for item in pipe {
    assert(item == seen, "Expected the items in order")
    total += item
    seen += 1
}
assert(total == 499500 and seen == 1000 and feeder.wait() == 1000, "Expected every item once")

# for with two names counts the values
let counted = channel(4)
let filler = spawn produce(counted, 4)
var places = 0
for at, item in counted { places += at * 10 + item }
assert(places == 66, "Expected the count beside each value")

# a closed channel gives what it still holds, then a failure
let last = channel(2)
last.send("kept")
last.close()
last.close()
assert(last.receive() == "kept", "Expected the value sent before the close")
let ended = try last.receive() catch e { e }
assert(ended.data == "closed", "Expected the data of the failure")
assert(ended.message == "channel.receive: the channel is closed", "Expected the message")
var after = 0
for item in last { after += 1 }
assert(after == 0, "Expected no pass over a closed and empty channel")

# with capacity 0 a send waits for a receive
let meet = channel()
let answers = channel(0)
fn double(inbox: any, outbox: any) -> nil
    where type(inbox) == "channel" and type(outbox) == "channel" {
        for v in inbox { outbox.send(v * 2) }
        outbox.close()
    }
let doubler = spawn double(meet, answers)
for i in 0..50 {
    meet.send(i)
    assert(answers.receive() == i * 2, "Expected the answer to each send")
}
meet.close()
assert(
    doubler.wait() == nil and try answers.receive() catch e { e.data } == "closed",
    "Expected the end"
)

# many producers and many consumers
let lines = channel(3)
let sums = channel(8)
fn emit(out: any, from: int, count: int) -> nil where type(out) == "channel" {
    for i in from..from + count { out.send(i) }
}
fn absorb(inbox: any, outbox: any) -> nil
    where type(inbox) == "channel" and type(outbox) == "channel" {
        var acc = 0
        for v in inbox { acc += v }
        outbox.send(acc)
    }
let emitters = []
let absorbers = []
for k in 0..6 { emitters.push(spawn emit(lines, k * 100, 100)) }
for k in 0..4 { absorbers.push(spawn absorb(lines, sums)) }
for t in emitters { t.wait() }
lines.close()
var grand = 0
for k in 0..4 { grand += sums.receive() }
for t in absorbers { t.wait() }
assert(grand == 179700, "Expected each value to reach one consumer")

# channels and task values cross to tasks and through channels
fn relay(inbox: any) -> nil where type(inbox) == "channel" {
    let reply = inbox.receive()
    let job = inbox.receive()
    reply.send(job.wait() + 1)
}
fn square(n: int) -> int { n * n }
let control = channel(2)
let back = channel(1)
let relayer = spawn relay(control)
control.send(back)
control.send(spawn square(6))
assert(
    back.receive() == 37 and relayer.wait() == nil,
    "Expected a channel and a task inside messages"
)
let same = channel(1)
same.send(back)
assert(same.receive() == back and back != same, "Expected one channel to equal itself")

# a task that ends closes nothing: the channel lives while a value holds it
fn leave(out: any) -> nil where type(out) == "channel" { out.send("left") }
let kept = channel(1)
spawn leave(kept).wait()
assert(kept.receive() == "left", "Expected the value after its sender ended")

# use gives the methods of channels and tasks
assert(channel.send == kept.send, "Expected the channel trait")
assert(task.wait == relayer.wait, "Expected the task trait")
