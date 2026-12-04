#include <stdio.h>
#include <string.h>

#include <toydb.h>

int main(void) {
    const char* path = "testdata/string";
    toydb_t* db;
    toydb_status_t status;
    status = toydb_open(path, strlen(path), &db);
    if (status != TOYDB_OK) {
        return 1;
    }

    uint64_t n;
    status = toydb_lookup_u64(db, &n);
    if (status != TOYDB_ERR_INVALID_DB) {
        toydb_close(db);
        return 2;
    }

    const char* got_str;
    size_t got_str_len;
    status = toydb_lookup_string(db, &got_str, &got_str_len);
    if (status != TOYDB_OK) {
        toydb_close(db);
        return 3;
    }

    size_t want_len = 5;
    const char* want_str = "test\n";
    if (got_str_len != want_len || memcmp(got_str, want_str, got_str_len)) {
        toydb_close(db);
        return 4;
    }

    printf("lookup: %.*s", (int)got_str_len, got_str);

    toydb_close(db);

    return 0;
}
