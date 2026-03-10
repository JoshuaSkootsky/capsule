const std = @import("std");
const types = @import("types.zig");

pub fn getUserState(actor: *types.Actor) ?*anyopaque {
    const impl = @as(*types.ActorImpl, @ptrCast(@alignCast(actor)));
    return impl.user_state;
}

pub fn getId(actor: *types.Actor) types.ActorId {
    const impl = @as(*types.ActorImpl, @ptrCast(@alignCast(actor)));
    return impl.id;
}

pub fn getMailbox(actor: *types.Actor) *std.ArrayListUnmanaged(types.Message) {
    const impl = @as(*types.ActorImpl, @ptrCast(@alignCast(actor)));
    return &impl.mailbox;
}

pub fn spawn(
    s: *types.System,
    comptime Handler: types.ActorProc,
    user_state: ?*anyopaque,
) types.ActorId {
    const actor = s.allocator.create(types.ActorImpl) catch unreachable;
    errdefer s.allocator.destroy(actor);

    const id = s.next_id;
    s.next_id += 1;

    actor.* = .{
        .id = id,
        .mailbox = .{},
        .user_state = user_state,
        .handler = Handler,
        .allocator = s.allocator,
        .arena = std.heap.ArenaAllocator.init(s.allocator),
    };

    s.actors.put(id, @as(*types.Actor, @ptrCast(actor))) catch unreachable;
    return id;
}

pub fn kill(s: *types.System, id: types.ActorId) bool {
    const actor_opaque = s.actors.fetchRemove(id) orelse return false;
    const actor = @as(*types.ActorImpl, @ptrCast(@alignCast(actor_opaque.value)));
    actor.deinit();
    s.allocator.destroy(actor);
    return true;
}

pub fn executeActorTask(actor_opaque: *types.Actor, msg: types.Message) bool {
    const actor = @as(*types.ActorImpl, @ptrCast(@alignCast(actor_opaque)));
    return actor.handler(actor_opaque, msg);
}

pub fn send(s: *types.System, target: types.ActorId, data: anytype) void {
    const T = @TypeOf(data);
    const size = @sizeOf(T);

    const actor_opaque = s.actors.get(target) orelse return;
    const actor = @as(*types.ActorImpl, @ptrCast(@alignCast(actor_opaque)));

    // Deep copy the data into the actor's arena
    const arena_alloc = actor.arena.allocator();
    const bytes = arena_alloc.alloc(u8, size) catch return;
    @memcpy(bytes, @as([*]const u8, @ptrCast(&data))[0..size]);

    const msg = types.Message{ .data = bytes.ptr };
    actor.mailbox.append(arena_alloc, msg) catch return;
}

pub fn tryReceive(actor_opaque: *types.Actor) ?types.Message {
    const actor = @as(*types.ActorImpl, @ptrCast(@alignCast(actor_opaque)));
    if (actor.mailbox.items.len == 0) return null;
    return actor.mailbox.pop();
}

pub fn restart(a: *types.Actor, init_state: ?*anyopaque) void {
    const impl = @as(*types.ActorImpl, @ptrCast(@alignCast(a)));
    impl.user_state = init_state;
}
