const std = @import("std");

const toydb = @import("toydb");

pub fn main(init: std.process.Init) !void {
    const db = try toydb.Database.open(init.gpa, init.io, "testdata/string");
    defer db.close();

    try std.testing.expectError(
        error.UnexpectedEndOfData,
        db.lookup(u64),
    );

    const got_str = try db.lookup([]const u8);
    const want_str = "test\n";
    try std.testing.expectEqualStrings(want_str, got_str);

    std.debug.print("lookup: {s}", .{got_str});
}
