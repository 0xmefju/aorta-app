// Background GDI text warm-up: the first DrawTextW of a font in a process loads and
// realizes the font tables (~20 ms), so draw representative strings with the launcher's
// fonts on a worker thread while startup does other work. Results of these draws are
// discarded; only the process-wide GDI font state is warmed.
#include <windows.h>

static HANDLE g_thread;
static HFONT g_fonts[24];
static int g_count;
static volatile LONG g_done; // 0 = not started, 1 = running, 2 = finished
static volatile LONG g_armed;

void aorta_text_warm_arm(void) {
    InterlockedExchange(&g_armed, 1);
}

void aorta_text_warm_disarm(void) {
    InterlockedExchange(&g_armed, 0);
}

static DWORD WINAPI warm_proc(LPVOID param) {
    (void)param;
    HDC screen = GetDC(NULL);
    HDC mem = CreateCompatibleDC(screen);
    HBITMAP bmp = CreateCompatibleBitmap(screen, 320, 48);
    if (mem != NULL && bmp != NULL) {
        HGDIOBJ old = SelectObject(mem, bmp);
        RECT r = {0, 0, 320, 48};
        static const wchar_t sample[] = L"Search apps and files AaĄĆŁŃÓŚŹŻ 0123456789…";
        SetBkMode(mem, TRANSPARENT);
        SetTextColor(mem, RGB(255, 255, 255));
        for (int i = 0; i < g_count; i++) {
            if (g_fonts[i] == NULL) continue;
            HGDIOBJ prev = SelectObject(mem, g_fonts[i]);
            DrawTextW(mem, sample, -1, &r, DT_LEFT | DT_SINGLELINE);
            if (prev != NULL) SelectObject(mem, prev);
        }
        if (old != NULL) SelectObject(mem, old);
    }
    if (bmp != NULL) DeleteObject(bmp);
    if (mem != NULL) DeleteDC(mem);
    if (screen != NULL) ReleaseDC(NULL, screen);
    InterlockedExchange(&g_done, 2);
    return 0;
}

int aorta_text_warm_start(const unsigned long long *fonts, int count) {
    if (g_armed == 0) return 0;
    if (InterlockedCompareExchange(&g_done, 1, 0) != 0) return 0;
    if (count < 0) count = 0;
    if (count > 24) count = 24;
    g_count = count;
    for (int i = 0; i < count; i++) g_fonts[i] = (HFONT)(ULONG_PTR)fonts[i];
    g_thread = CreateThread(NULL, 0, warm_proc, NULL, 0, NULL);
    if (g_thread == NULL) {
        InterlockedExchange(&g_done, 2);
        return 0;
    }
    return 1;
}

int aorta_text_warm_wait(void) {
    // Callers may delete the fonts after this returns, so join the worker unconditionally:
    // a timeout would let drop_look destroy HFONTs still in use and lose the handle.
    if (g_thread != NULL) {
        WaitForSingleObject(g_thread, INFINITE);
        CloseHandle(g_thread);
        g_thread = NULL;
    }
    return g_done == 2 ? 1 : 0;
}
