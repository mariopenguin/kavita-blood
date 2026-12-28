#include "shim.h"
#include <fpdfview.h>
#include <pthread.h>

static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
static int ready;

uint64_t kn_pdf_open(const uint8_t *data, size_t len, int32_t *status) {
    pthread_mutex_lock(&lock);
    if (!ready) {
        FPDF_InitLibrary();
        ready = 1;
    }
    FPDF_DOCUMENT d = FPDF_LoadMemDocument64(data, len, NULL);
    *status = d ? KN_OK : (FPDF_GetLastError() == FPDF_ERR_PASSWORD ? KN_PASSWORD : KN_ERROR);
    pthread_mutex_unlock(&lock);
    return (uint64_t)(uintptr_t)d;
}

int32_t kn_pdf_page_count(uint64_t h) {
    pthread_mutex_lock(&lock);
    int n = FPDF_GetPageCount((FPDF_DOCUMENT)(uintptr_t)h);
    pthread_mutex_unlock(&lock);
    return n;
}

int32_t kn_pdf_page_size(uint64_t h, int32_t page, double *width, double *height) {
    FS_SIZEF s;
    pthread_mutex_lock(&lock);
    int ok = FPDF_GetPageSizeByIndexF((FPDF_DOCUMENT)(uintptr_t)h, page, &s);
    pthread_mutex_unlock(&lock);
    if (!ok) return KN_ERROR;
    *width = s.width;
    *height = s.height;
    return KN_OK;
}

int32_t kn_pdf_render(uint64_t h, int32_t page, int32_t width, int32_t height, uint8_t *out, size_t len) {
    if (width <= 0 || height <= 0 || (uint64_t)width * (uint64_t)height * 4 != len) return KN_ERROR;
    int32_t result = KN_ERROR;
    pthread_mutex_lock(&lock);
    FPDF_PAGE p = FPDF_LoadPage((FPDF_DOCUMENT)(uintptr_t)h, page);
    if (p) {
        FPDF_BITMAP b = FPDFBitmap_CreateEx(width, height, FPDFBitmap_BGRA, out, width * 4);
        if (b) {
            FPDFBitmap_FillRect(b, 0, 0, width, height, 0xFFFFFFFF);
            FPDF_RenderPageBitmap(b, p, 0, 0, width, height, 0, FPDF_ANNOT | FPDF_REVERSE_BYTE_ORDER);
            FPDFBitmap_Destroy(b);
            result = KN_OK;
        }
        FPDF_ClosePage(p);
    }
    pthread_mutex_unlock(&lock);
    return result;
}

void kn_pdf_close(uint64_t h) {
    if (!h) return;
    pthread_mutex_lock(&lock);
    FPDF_CloseDocument((FPDF_DOCUMENT)(uintptr_t)h);
    pthread_mutex_unlock(&lock);
}
