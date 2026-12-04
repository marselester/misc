const std = @import("std");

const toydb = @import("toydb.zig");

const allocator = std.heap.c_allocator;
var threaded: std.Io.Threaded = .init_single_threaded;

// Keep the values in sync with toydb_status_t.
const Status = enum(i32) {
    ok = 0,
    err_io = -1,
    err_invalid_db = -2,
    err_out_of_memory = -3,
    err_invalid_argument = -4,
};

const Error = toydb.Database.OpenError ||
    toydb.Database.LookupError;

fn errToStatus(err: Error) Status {
    return switch (err) {
        error.OutOfMemory => .err_out_of_memory,
        error.EmptyFile,
        error.StreamTooLong,
        error.UnexpectedEndOfData,
        => .err_invalid_db,
        error.BadPathName,
        error.NameTooLong,
        => .err_invalid_argument,
        else => .err_io,
    };
}

export fn toydb_open(
    path: [*c]const u8,
    path_len: usize,
    out_db: ?*?*toydb.Database,
) Status {
    const o = out_db orelse {
        return .err_invalid_argument;
    };
    o.* = null;

    if (path == null or path_len == 0) {
        return .err_invalid_argument;
    }

    const db = allocator.create(toydb.Database) catch {
        return .err_out_of_memory;
    };
    db.* = toydb.Database.open(allocator, threaded.io(), path[0..path_len]) catch |err| {
        allocator.destroy(db);
        return errToStatus(err);
    };

    o.* = db;

    return .ok;
}

export fn toydb_close(db: ?*toydb.Database) void {
    if (db) |d| {
        d.close();
        allocator.destroy(d);
    }
}

export fn toydb_lookup_string(
    db: ?*const toydb.Database,
    out: ?*[*]const u8,
    out_len: ?*usize,
) Status {
    const d = db orelse {
        return .err_invalid_argument;
    };
    const o = out orelse {
        return .err_invalid_argument;
    };
    const o_len = out_len orelse {
        return .err_invalid_argument;
    };

    const s = d.lookup([]const u8) catch |err| {
        return errToStatus(err);
    };

    o.* = s.ptr;
    o_len.* = s.len;

    return .ok;
}

export fn toydb_lookup_u8(db: ?*const toydb.Database, out: ?*u8) Status {
    return lookupInteger(u8, db, out);
}

export fn toydb_lookup_u16(db: ?*const toydb.Database, out: ?*u16) Status {
    return lookupInteger(u16, db, out);
}

export fn toydb_lookup_u32(db: ?*const toydb.Database, out: ?*u32) Status {
    return lookupInteger(u32, db, out);
}

export fn toydb_lookup_u64(db: ?*const toydb.Database, out: ?*u64) Status {
    return lookupInteger(u64, db, out);
}

export fn toydb_lookup_i8(db: ?*const toydb.Database, out: ?*i8) Status {
    return lookupInteger(i8, db, out);
}

export fn toydb_lookup_i16(db: ?*const toydb.Database, out: ?*i16) Status {
    return lookupInteger(i16, db, out);
}

export fn toydb_lookup_i32(db: ?*const toydb.Database, out: ?*i32) Status {
    return lookupInteger(i32, db, out);
}

export fn toydb_lookup_i64(db: ?*const toydb.Database, out: ?*i64) Status {
    return lookupInteger(i64, db, out);
}

fn lookupInteger(
    comptime T: type,
    db: ?*const toydb.Database,
    out: ?*T,
) Status {
    const d = db orelse {
        return .err_invalid_argument;
    };
    const o = out orelse {
        return .err_invalid_argument;
    };

    o.* = d.lookup(T) catch |err| {
        return errToStatus(err);
    };

    return .ok;
}
