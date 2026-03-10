const std = @import("std");
const capsule = @import("capsule");

const Counter = struct { value: i32 };

fn counterHandler(actor: *capsule.Actor, msg: capsule.Message) bool {
    if (msg.data) |data| {
        const count = @as(*i32, @ptrCast(@alignCast(data)));
        const state = @as(*Counter, @ptrCast(@alignCast(capsule.getUserState(actor).?)));
        state.value += count.*;
        std.debug.print("Counter: {d}\n", .{state.value});
    }
    return true;
}

pub fn main() void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var sys = capsule.systemInit(allocator);
    defer capsule.systemShutdown(&sys);

    var counter_state = Counter{ .value = 0 };

    const counter_id = capsule.spawn(&sys, counterHandler, &counter_state);

    var i: i32 = 1;
    while (i <= 5) : (i += 1) {
        capsule.send(&sys, counter_id, i);
        const actor_opaque = sys.actors.get(counter_id).?;
        if (capsule.tryReceive(actor_opaque)) |msg| {
            _ = capsule.executeActorTask(actor_opaque, msg);
        }
    }

    std.debug.print("Final count: {d}\n", .{counter_state.value});
    std.debug.print("Isolation test: actor state should persist between messages\n", .{});
}
