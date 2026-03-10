const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const capsule_pkg = b.createModule(.{
        .root_source_file = b.path("capsule/system.zig"),
        .target = target,
        .optimize = optimize,
    });

    const ping_pong_module = b.createModule(.{
        .root_source_file = b.path("examples/ping_pong.zig"),
        .target = target,
        .optimize = optimize,
    });
    ping_pong_module.addImport("capsule", capsule_pkg);

    const ping_pong_exe = b.addExecutable(.{
        .name = "ping_pong",
        .root_module = ping_pong_module,
    });
    b.installArtifact(ping_pong_exe);

    const isolation_test_module = b.createModule(.{
        .root_source_file = b.path("tests/isolation_test.zig"),
        .target = target,
        .optimize = optimize,
    });
    isolation_test_module.addImport("capsule", capsule_pkg);

    const isolation_test_exe = b.addExecutable(.{
        .name = "isolation_test",
        .root_module = isolation_test_module,
    });
    b.installArtifact(isolation_test_exe);
}
