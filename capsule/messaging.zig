const std = @import("std");

pub const Message = struct {
    data: ?*anyopaque,
};

pub fn deepCopyIntoArena(data: ?*anyopaque, arena: std.mem.Allocator, size: usize) Message {
    if (data == null) {
        return Message{ .data = null };
    }

    const dest = arena.alloc(u8, size) catch unreachable;
    std.mem.copyForwards(u8, dest, @as([*]u8, @ptrCast(data))[0..size]);

    return Message{
        .data = dest.ptr,
    };
}
