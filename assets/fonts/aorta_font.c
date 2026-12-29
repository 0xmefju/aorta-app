#pragma clang diagnostic ignored "-Wc23-extensions"

// Bundled Cascadia Mono Regular (SIL OFL 1.1), kept in the executable's read-only data.
static const unsigned char aorta_font_bytes[] = {
#embed "CascadiaMono-Regular.ttf"
};

const void *aorta_font_data(void) { return aorta_font_bytes; }
unsigned int aorta_font_size(void) { return (unsigned int)sizeof(aorta_font_bytes); }

// Delay-loaded Windows DLLs must resolve from System32, never from the app or current folder.
__declspec(dllimport) int __stdcall SetDefaultDllDirectories(unsigned long dirs);
static void aorta_safe_dll_dirs(void) { SetDefaultDllDirectories(0x800u); }
__attribute__((used, section(".CRT$XCU"))) void (*aorta_safe_dll_dirs_init)(void) = aorta_safe_dll_dirs;
