#include <stdio.h>
#include <string.h>

#include <mylib.h>

int main(void) {
    const char *path = "testdata/string";
    database_t *db;
    db_status_t status;
    status = db_open(path, strlen(path), &db);
    if (status != DB_OK) {
        return 1;
    }

    uint64_t n;
    status = db_lookup_u64(db, &n);
    if (status != DB_ERR_INVALID_DB) {
        return 2;
    }

    const char *got_str;
    size_t got_str_len;
    status = db_lookup_string(db, &got_str, &got_str_len);
    if (status != DB_OK) {
        return 3;
    }

    size_t want_len = 5;
    const char* want_str = "test\n";
    if (got_str_len != want_len || memcmp(got_str, want_str, got_str_len)) {
        return 4;
    }

    printf("lookup: %s", got_str);

    db_close(db);

    return 0;
}
