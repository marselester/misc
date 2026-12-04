const std = @import("std");

const zon = @import("build.zig.zon");

const Example = struct {
    file: []const u8,
    name: []const u8,
};

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const linkage = b.option(
        std.lang.LinkMode,
        "linkage",
        "Library linkage (static by default)",
    ) orelse .static;
    const version = std.SemanticVersion.parse(zon.version) catch unreachable;

    const zig_mod = b.addModule("toydb", .{
        .root_source_file = b.path("src/toydb.zig"),
        .target = target,
        .optimize = optimize,
    });

    const c_abi_mod = b.createModule(.{
        .root_source_file = b.path("src/c_abi.zig"),
        .imports = &.{
            .{ .name = "toydb", .module = zig_mod },
        },
        .target = target,
        .optimize = optimize,
        // libc is needed because c_abi.zig uses c_allocator.
        .link_libc = true,
        // Build PIC so a user can link the library into their own shared library.
        // Zig doesn't build PIC by default for musl.
        .pic = true,
    });

    const c_abi_lib = b.addLibrary(.{
        .name = "toydb",
        .root_module = c_abi_mod,
        .linkage = linkage,
        .version = version,
    });
    c_abi_lib.installHeader(b.path("include/toydb.h"), "toydb.h");
    b.installArtifact(c_abi_lib);

    const zig_tests = b.addTest(.{
        .root_module = zig_mod,
    });

    const run_zig_tests = b.addRunArtifact(zig_tests);
    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&run_zig_tests.step);

    const c_examples = [_]Example{
        .{ .file = "examples/lookup.c", .name = "example_lookup_c" },
    };
    for (c_examples) |example| {
        const exe = b.addExecutable(.{
            .name = example.name,
            .root_module = b.createModule(.{
                .target = target,
                .optimize = optimize,
                .link_libc = true,
            }),
        });
        exe.root_module.addCSourceFile(.{
            .file = b.path(example.file),
            .flags = &.{ "-Wall", "-Wextra", "-Werror" },
        });
        exe.root_module.linkLibrary(c_abi_lib);

        const run_cmd = b.addRunArtifact(exe);
        const run_step = b.step(example.name, example.file);
        run_step.dependOn(&run_cmd.step);
    }

    const zig_examples = [_]Example{
        .{ .file = "examples/lookup.zig", .name = "example_lookup_zig" },
    };
    for (zig_examples) |example| {
        const exe = b.addExecutable(.{
            .name = example.name,
            .root_module = b.createModule(.{
                .root_source_file = b.path(example.file),
                .imports = &.{
                    .{ .name = "toydb", .module = zig_mod },
                },
                .target = target,
                .optimize = optimize,
            }),
        });

        const run_cmd = b.addRunArtifact(exe);
        const run_step = b.step(example.name, example.file);
        run_step.dependOn(&run_cmd.step);
    }
}
