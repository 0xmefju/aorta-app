#pragma clang diagnostic ignored "-Wc23-extensions"
#include <stdlib.h>

// Bundled Cascadia Mono Regular (SIL OFL 1.1), compressed with Windows XPRESS_HUFF.
// The 233,104-byte TTF is expanded at startup, passed to AddFontMemResourceEx (which copies
// it), and freed immediately; the decompression workspace is freed before returning.
static const unsigned char aorta_font_packed[] = {
#embed "CascadiaMono-Regular.ttf.xh"
};
#define AORTA_FONT_SIZE 233104u

__declspec(dllimport) void *__stdcall GetModuleHandleW(const wchar_t *name);
__declspec(dllimport) void *__stdcall GetProcAddress(void *module, const char *name);

typedef long AortaNtStatus;
typedef AortaNtStatus (__stdcall *AortaGetCompressionWorkSpaceSize)(unsigned short, unsigned long *, unsigned long *);
typedef AortaNtStatus (__stdcall *AortaDecompressBufferEx)(unsigned short, unsigned char *, unsigned long,
    const unsigned char *, unsigned long, unsigned long *, void *);

const void *aorta_font_data(void) {
    void *ntdll = GetModuleHandleW(L"ntdll.dll");
    if (!ntdll) { return 0; }
    AortaGetCompressionWorkSpaceSize get_workspace = (AortaGetCompressionWorkSpaceSize)(void *)GetProcAddress(ntdll, "RtlGetCompressionWorkSpaceSize");
    AortaDecompressBufferEx decompress = (AortaDecompressBufferEx)(void *)GetProcAddress(ntdll, "RtlDecompressBufferEx");
    if (!get_workspace || !decompress) { return 0; }
    unsigned long workspace_size = 0;
    unsigned long fragment_size = 0;
    if (get_workspace(4, &workspace_size, &fragment_size) != 0) { return 0; }
    unsigned char *out = (unsigned char *)malloc(AORTA_FONT_SIZE);
    if (!out) { return 0; }
    void *workspace = malloc(workspace_size);
    if (!workspace) { free(out); return 0; }
    unsigned long final_size = 0;
    long status = decompress(4, out, AORTA_FONT_SIZE, (unsigned char *)aorta_font_packed,
        (unsigned long)sizeof(aorta_font_packed), &final_size, workspace);
    free(workspace);
    if (status != 0 || final_size != AORTA_FONT_SIZE) { free(out); return 0; }
    return out;
}
void aorta_font_free(void *data) { free(data); }
unsigned int aorta_font_size(void) { return AORTA_FONT_SIZE; }

// The font licence, written beside the installed executable.
static const unsigned char aorta_ofl_bytes[] = {
#embed "OFL.txt"
};

const void *aorta_ofl_data(void) { return aorta_ofl_bytes; }
unsigned int aorta_ofl_size(void) { return (unsigned int)sizeof(aorta_ofl_bytes); }

// Delay-loaded Windows DLLs must resolve from System32, never from the app or current folder.
__declspec(dllimport) int __stdcall SetDefaultDllDirectories(unsigned long dirs);
static void aorta_safe_dll_dirs(void) { SetDefaultDllDirectories(0x800u); }
__attribute__((used, section(".CRT$XCU"))) void (*aorta_safe_dll_dirs_init)(void) = aorta_safe_dll_dirs;

// Statically imported DLLs must also resolve from System32. Blood's ld_flags do not allow
// /DEPENDENTLOADFLAG, so this strong _load_config_used replaces the CRT's weak one and sets
// DependentLoadFlags to 0x800 (LOAD_LIBRARY_SEARCH_SYSTEM32).
typedef struct {
    unsigned int Size;
    unsigned int TimeDateStamp;
    unsigned short MajorVersion;
    unsigned short MinorVersion;
    unsigned int GlobalFlagsClear;
    unsigned int GlobalFlagsSet;
    unsigned int CriticalSectionDefaultTimeout;
    unsigned long long DeCommitFreeBlockThreshold;
    unsigned long long DeCommitTotalFreeThreshold;
    unsigned long long LockPrefixTable;
    unsigned long long MaximumAllocationSize;
    unsigned long long VirtualMemoryThreshold;
    unsigned long long ProcessAffinityMask;
    unsigned int ProcessHeapFlags;
    unsigned short CSDVersion;
    unsigned short DependentLoadFlags;
    unsigned long long EditList;
    unsigned long long SecurityCookie;
    unsigned long long SEHandlerTable;
    unsigned long long SEHandlerCount;
    unsigned long long GuardCFCheckFunctionPointer;
    unsigned long long GuardCFDispatchFunctionPointer;
    unsigned long long GuardCFFunctionTable;
    unsigned long long GuardCFFunctionCount;
    unsigned int GuardFlags;
    unsigned int CodeIntegrity[3];
    unsigned long long GuardAddressTakenIatEntryTable;
    unsigned long long GuardAddressTakenIatEntryCount;
    unsigned long long GuardLongJumpTargetTable;
    unsigned long long GuardLongJumpTargetCount;
    unsigned long long DynamicValueRelocTable;
    unsigned long long CHPEMetadataPointer;
    unsigned long long GuardRFFailureRoutine;
    unsigned long long GuardRFFailureRoutineFunctionPointer;
    unsigned int DynamicValueRelocTableOffset;
    unsigned short DynamicValueRelocTableSection;
    unsigned short Reserved2;
    unsigned long long GuardRFVerifyStackPointerFunctionPointer;
    unsigned int HotPatchTableOffset;
    unsigned int Reserved3;
    unsigned long long EnclaveConfigurationPointer;
    unsigned long long VolatileMetadataPointer;
    unsigned long long GuardEHContinuationTable;
    unsigned long long GuardEHContinuationCount;
    unsigned long long GuardXFGCheckFunctionPointer;
    unsigned long long GuardXFGDispatchFunctionPointer;
    unsigned long long GuardXFGTableDispatchFunctionPointer;
    unsigned long long CastGuardOsDeterminedFailureMode;
    unsigned long long GuardMemcpyFunctionPointer;
} AortaLoadConfig;

extern unsigned long long __security_cookie;
extern void *__guard_check_icall_fptr;
extern void *__guard_dispatch_icall_fptr;
extern void *__guard_fids_table[];
extern unsigned long __guard_fids_count;
extern void *__guard_iat_table[];
extern unsigned long __guard_iat_count;
extern void *__guard_longjmp_table[];
extern unsigned long __guard_longjmp_count;
extern void *__guard_eh_cont_table[];
extern unsigned long __guard_eh_cont_count;
extern void *__guard_xfg_check_icall_fptr;
extern void *__guard_xfg_dispatch_icall_fptr;
extern void *__guard_xfg_table_dispatch_icall_fptr;
extern void *__castguard_check_failure_os_handled_fptr;
extern void *__guard_memcpy_fptr;

#pragma section(".rdata", read)
__declspec(allocate(".rdata")) const AortaLoadConfig _load_config_used = {
    .Size = sizeof(AortaLoadConfig),
    .DependentLoadFlags = 0x800,
    .SecurityCookie = (unsigned long long)&__security_cookie,
    .GuardCFCheckFunctionPointer = (unsigned long long)&__guard_check_icall_fptr,
    .GuardCFDispatchFunctionPointer = (unsigned long long)&__guard_dispatch_icall_fptr,
    .GuardCFFunctionTable = (unsigned long long)&__guard_fids_table,
    .GuardCFFunctionCount = (unsigned long long)&__guard_fids_count,
    .GuardFlags = 0x100,
    .GuardAddressTakenIatEntryTable = (unsigned long long)&__guard_iat_table,
    .GuardAddressTakenIatEntryCount = (unsigned long long)&__guard_iat_count,
    .GuardLongJumpTargetTable = (unsigned long long)&__guard_longjmp_table,
    .GuardLongJumpTargetCount = (unsigned long long)&__guard_longjmp_count,
    .GuardEHContinuationTable = (unsigned long long)&__guard_eh_cont_table,
    .GuardEHContinuationCount = (unsigned long long)&__guard_eh_cont_count,
    .GuardXFGCheckFunctionPointer = (unsigned long long)&__guard_xfg_check_icall_fptr,
    .GuardXFGDispatchFunctionPointer = (unsigned long long)&__guard_xfg_dispatch_icall_fptr,
    .GuardXFGTableDispatchFunctionPointer = (unsigned long long)&__guard_xfg_table_dispatch_icall_fptr,
    .CastGuardOsDeterminedFailureMode = (unsigned long long)&__castguard_check_failure_os_handled_fptr,
    .GuardMemcpyFunctionPointer = (unsigned long long)&__guard_memcpy_fptr,
};
