#ifndef TOYDB_H
#define TOYDB_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef int32_t toydb_status_t;
#define TOYDB_OK                    0
#define TOYDB_ERR_IO               -1
#define TOYDB_ERR_INVALID_DB       -2
#define TOYDB_ERR_OUT_OF_MEMORY    -3
#define TOYDB_ERR_INVALID_ARGUMENT -4

typedef struct toydb toydb_t;

toydb_status_t toydb_open(
    const char* path,
    size_t path_len,
    toydb_t** out_db
);

void toydb_close(toydb_t* db);

toydb_status_t toydb_lookup_string(
    const toydb_t* db,
    const char** out,
    size_t* out_len
);

toydb_status_t toydb_lookup_u8(const toydb_t* db, uint8_t* out);
toydb_status_t toydb_lookup_u16(const toydb_t* db, uint16_t* out);
toydb_status_t toydb_lookup_u32(const toydb_t* db, uint32_t* out);
toydb_status_t toydb_lookup_u64(const toydb_t* db, uint64_t* out);
toydb_status_t toydb_lookup_i8(const toydb_t* db, int8_t* out);
toydb_status_t toydb_lookup_i16(const toydb_t* db, int16_t* out);
toydb_status_t toydb_lookup_i32(const toydb_t* db, int32_t* out);
toydb_status_t toydb_lookup_i64(const toydb_t* db, int64_t* out);

#ifdef __cplusplus
}
#endif

#endif
