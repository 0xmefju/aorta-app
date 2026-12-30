#pragma clang diagnostic ignored "-Wc23-extensions"

// Bundled Cascadia Mono Regular (SIL OFL 1.1), kept in the executable's read-only data.
static const unsigned char aorta_font_bytes[] = {
#embed "CascadiaMono-Regular.ttf"
};

const void *aorta_font_data(void) { return aorta_font_bytes; }
unsigned int aorta_font_size(void) { return (unsigned int)sizeof(aorta_font_bytes); }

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
