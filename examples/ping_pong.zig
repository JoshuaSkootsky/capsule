const std = @import("std");
const capsule = @import("capsule");

const Ping = struct { count: i32, other_id: capsule.ActorId };
const Pong = struct { count: i32, other_id: capsule.ActorId };

fn bounceHandler(
    comptime Self: type,
    comptime Peer: type,
    next: *capsule.Actor,
) fn (*capsule.Actor, capsule.Message) bool {
    return struct {
        fn handle(actor: *capsule.Actor, msg: capsule.Message) bool {
            // in C Self *self = (Self *)actor->userState;
            const self = @as(*Self, @ptrCast(@alignCast(capsule.getUserState(actor).?)));

            if (msg.data) |data| {
                const peer = @as(*Peer, @ptrCast(@alignCast(data)));
                std.debug.print("{s} received {s}, count {d}\n", .{
                    @typeName(Self), @typeName(Peer), peer.count,
                });

                self.count = peer.count - 1;
                if (self.count <= 0) {
                    std.debug.print("{s} done!\n", .{@typeName(Self)});
                    return false;
                }

                // send reply back
                const alloc = capsule.allocator();
                const reply = alloc.create(Self) catch unreachable;
                reply.* = .{ .count = self.count };
                capsule.send(next, capsule.Message{ .data = reply });
            }

            return true;
        }
    }.handle;
}

pub fn main() void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var sys = capsule.systemInit(allocator);
    defer capsule.systemShutdown(&sys);

    var ping_state = Ping{ .count = 3, .other_id = 0 };
    var pong_state = Pong{ .count = 3, .other_id = 0 };

    const ping_id = capsule.spawn(&sys, pingHandler, &ping_state);
    const pong_id = capsule.spawn(&sys, pongHandler, &pong_state);

    ping_state.other_id = pong_id;
    pong_state.other_id = ping_id;

    capsule.send(&sys, pong_id, ping_state);

    var i: i32 = 0;
    while (i < 20) : (i += 1) {
        var iter = sys.actors.valueIterator();
        while (iter.next()) |actor_opaque| {
            if (capsule.tryReceive(actor_opaque.*)) |msg| {
                const alive = capsule.executeActorTask(actor_opaque.*, msg);
                if (!alive) {
                    _ = capsule.kill(&sys, capsule.getId(actor_opaque.*));
                }
            }
        }

        if (sys.actors.count() == 0) break;
    }

    std.debug.print("Ping Pong demo complete!\n", .{});
}
