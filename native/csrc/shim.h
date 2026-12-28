/* A small, memory-safe surface over libarchive and PDFium. Every function takes
 * caller-owned buffers with explicit lengths, so no C pointer reaches Blood code. */
#ifndef KAVITA_NATIVE_SHIM_H
#define KAVITA_NATIVE_SHIM_H
#include <stddef.h>
#include <stdint.h>

#define KN_END 0
#define KN_OK 1
#define KN_ERROR (-1)
#define KN_PASSWORD (-2)

/* Archives. Handles are 0 on failure. The input bytes must outlive the handle. */
uint64_t kn_archive_open(const uint8_t *data, size_t len);
/* Moves to the next regular file. KN_OK, KN_END or KN_ERROR. name_len is the full
 * length even when the name did not fit; size is -1 when the format omits it. */
int32_t kn_archive_next(uint64_t h, uint8_t *name, size_t cap, uint64_t *name_len, int64_t *size);
/* Reads the current entry. Returns bytes read, 0 at its end, KN_ERROR if damaged. */
int64_t kn_archive_read(uint64_t h, uint8_t *out, size_t cap);
void kn_archive_close(uint64_t h);

/* PDF. PDFium is not thread-safe, so every call takes one process-wide lock. */
uint64_t kn_pdf_open(const uint8_t *data, size_t len, int32_t *status);
int32_t kn_pdf_page_count(uint64_t h);
int32_t kn_pdf_page_size(uint64_t h, int32_t page, double *width, double *height);
/* Renders onto white as tightly packed RGBA. out must be exactly width*height*4. */
int32_t kn_pdf_render(uint64_t h, int32_t page, int32_t width, int32_t height, uint8_t *out, size_t len);
void kn_pdf_close(uint64_t h);
#endif
