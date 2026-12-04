const std = @import("std");

const zon = @import("build.zig.zon");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const linkage = b.option(
        std.lang.LinkMode,
        "linkage",
        "Library linkage (static by default)",
    ) orelse .static;
    const version = std.SemanticVersion.parse(zon.version) catch unreachable;

    const mod = b.addModule("mylib", .{
        .root_source_file = b.path("src/mylib.zig"),
        .target = target,
        .optimize = optimize,
    });

    const c_abi = b.createModule(.{
        .root_source_file = b.path("src/c_abi.zig"),
        .target = target,
        .optimize = optimize,
        // libc is needed because c_abi.zig uses c_allocator.
        .link_libc = true,
        // Build PIC so a user can link the library into their own shared library.
        // Zig doesn't build PIC by default for musl.
        .pic = true,
    });

    const mylib = b.addLibrary(.{
        .name = "mylib",
        .root_module = c_abi,
        .linkage = linkage,
        .version = version,
    });
    mylib.installHeader(b.path("include/mylib.h"), "mylib.h");
    b.installArtifact(mylib);

    const mod_tests = b.addTest(.{
        .root_module = mod,
    });

    const run_mod_tests = b.addRunArtifact(mod_tests);

    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&run_mod_tests.step);

    const examples = [_]struct {
        file: []const u8,
        name: []const u8,
    }{
        .{ .file = "examples/lookup.c", .name = "example_lookup" },
    };

    {
        for (examples) |ex| {
            const exe = b.addExecutable(.{
                .name = ex.name,
                .root_module = b.createModule(.{
                    .target = target,
                    .optimize = optimize,
                    .link_libc = true,
                }),
            });
            exe.root_module.addCSourceFile(.{
                .file = b.path(ex.file),
                .flags = &.{ "-Wall", "-Wextra", "-Werror" },
            });
            exe.root_module.linkLibrary(mylib);
            b.installArtifact(exe);

            const run_cmd = b.addRunArtifact(exe);
            const run_step = b.step(ex.name, ex.file);
            run_step.dependOn(&run_cmd.step);
        }
    }
}
