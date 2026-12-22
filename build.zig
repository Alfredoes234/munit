const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    // Allow for following of the path in zig-pkg
    const upstream = b.dependency("munit", .{});

    // Create libraru
    const lib = b.addLibrary(.{
        .name = "munit",
        .linkage = .static,
        .root_module = b.createModule(.{
            .target = target,
            .optimize = optimize,
            .link_libc = true
        }),
    });

    // Add required source file
    lib.root_module.addCSourceFile(.{
        .file = upstream.path("munit.c"),
        .flags = &.{"-std=c11"},
    });

    // Include headers, not sure if munitxx is required or not
    lib.installHeadersDirectory(upstream.path(""), "", .{
        .include_extensions = &.{
            "munit.h",
            "munitxx.h", 
        }
    });

    // Install lib
    b.installArtifact(lib);

    // Runs the example code

    // Create executable for running example/test
    const munit_example_test = b.addExecutable(.{
        .name = "munit_example",
        .root_module = b.createModule(.{
            .target = target,
            .optimize = optimize,
            .link_libc = true
        }),
    });

    // Add necessary source files for building the example
    munit_example_test.root_module.addCSourceFiles(.{
        .root = upstream.path(""),
        .files = &.{
            "munit.c",
            "example.c"
        },
        .flags = &.{"-std=c11"},
    });

    // Install headers, again not sure if munitxx is required or not
    munit_example_test.installHeadersDirectory(upstream.path(""), "", .{
        .include_extensions = &.{
            "munit.h",
            "munitxx.h", 
        }
    });

    // Link the example to the library
    munit_example_test.root_module.linkLibrary(lib);

    // Run test step
    const run_example = b.addRunArtifact(munit_example_test);
    const test_step = b.step("test", "Run munit tests");
    test_step.dependOn(&run_example.step);

}