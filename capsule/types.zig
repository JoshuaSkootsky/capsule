const std = @import("std");

pub const ActorId = u64;

pub const Message = struct {
    data: ?*anyopaque,
};

pub const Actor = opaque {};

pub const ActorProc = *const fn (actor: *Actor, msg: Message) bool;

pub const System = struct {
    actors: std.AutoHashMap(ActorId, *Actor),
    next_id: ActorId,
    is_running: bool,
    allocator: std.mem.Allocator,

    pub fn init(allocator: std.mem.Allocator) System {
        return .{
            .actors = std.AutoHashMap(ActorId, *Actor).init(allocator),
            .next_id = 1,
            .is_running = true,
            .allocator = allocator,
        };
    }

    pub fn deinit(s: *System) void {
        s.is_running = false;
        var iter = s.actors.valueIterator();
        while (iter.next()) |actor_opaque| {
            const actor = @as(*ActorImpl, @ptrCast(@alignCast(actor_opaque.*)));
            actor.deinit();
            s.allocator.destroy(actor);
        }
        s.actors.deinit();
    }
};

pub const ActorImpl = struct {
    id: ActorId,
    mailbox: std.ArrayListUnmanaged(Message),
    user_state: ?*anyopaque,
    handler: ActorProc,
    allocator: std.mem.Allocator,
    arena: std.heap.ArenaAllocator,

    pub fn deinit(self: *ActorImpl) void {
        self.arena.deinit();
    }
};
