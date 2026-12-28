#include "shim.h"
#include <archive.h>
#include <archive_entry.h>
#include <string.h>

uint64_t kn_archive_open(const uint8_t *data, size_t len) {
    struct archive *a = archive_read_new();
    if (!a) return 0;
    archive_read_support_filter_all(a);
    archive_read_support_format_rar(a);
    archive_read_support_format_rar5(a);
    archive_read_support_format_7zip(a);
    archive_read_support_format_zip(a);
    archive_read_support_format_tar(a);
    if (archive_read_open_memory(a, data, len) != ARCHIVE_OK) {
        archive_read_free(a);
        return 0;
    }
    return (uint64_t)(uintptr_t)a;
}

int32_t kn_archive_next(uint64_t h, uint8_t *name, size_t cap, uint64_t *name_len, int64_t *size) {
    struct archive *a = (struct archive *)(uintptr_t)h;
    struct archive_entry *e;
    for (;;) {
        int r = archive_read_next_header(a, &e);
        if (r == ARCHIVE_EOF) return KN_END;
        if (r != ARCHIVE_OK && r != ARCHIVE_WARN) return KN_ERROR;
        if (archive_entry_filetype(e) != AE_IFREG) continue;
        const char *p = archive_entry_pathname_utf8(e);
        if (!p) p = archive_entry_pathname(e);
        if (!p) p = "";
        size_t n = strlen(p);
        *name_len = n;
        memcpy(name, p, n < cap ? n : cap);
        *size = archive_entry_size_is_set(e) ? archive_entry_size(e) : -1;
        return KN_OK;
    }
}

int64_t kn_archive_read(uint64_t h, uint8_t *out, size_t cap) {
    la_ssize_t n = archive_read_data((struct archive *)(uintptr_t)h, out, cap);
    return n < 0 ? KN_ERROR : (int64_t)n;
}

void kn_archive_close(uint64_t h) {
    if (h) archive_read_free((struct archive *)(uintptr_t)h);
}
