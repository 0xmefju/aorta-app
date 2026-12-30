#include <stdint.h>
#include <wchar.h>

typedef uint16_t UChar;
typedef int8_t UBool;

void aorta_icu_get_version(void *f, uint8_t *version) {
    ((void (*)(uint8_t *))f)(version);
}

void *aorta_icu_open_time_zones(void *f, int32_t *status) {
    return ((void *(*)(int32_t *))f)(status);
}

void *aorta_icu_open_country_time_zones(void *f, const char *country, int32_t *status) {
    return ((void *(*)(const char *, int32_t *))f)(country, status);
}

void *aorta_icu_enum_next(void *f, void *en, int32_t *len, int32_t *status) {
    return ((void *(*)(void *, int32_t *, int32_t *))f)(en, len, status);
}

void aorta_icu_enum_close(void *f, void *en) {
    ((void (*)(void *))f)(en);
}

int32_t aorta_icu_get_canonical(void *f, const UChar *id, int32_t len, UChar *result, int32_t cap, UBool *is_system, int32_t *status) {
    return ((int32_t (*)(const UChar *, int32_t, UChar *, int32_t, UBool *, int32_t *))f)(id, len, result, cap, is_system, status);
}

int32_t aorta_icu_get_windows_id(void *f, const UChar *id, int32_t len, UChar *result, int32_t cap, int32_t *status) {
    return ((int32_t (*)(const UChar *, int32_t, UChar *, int32_t, int32_t *))f)(id, len, result, cap, status);
}

void *aorta_icu_open_cal(void *f, const UChar *zone, int32_t len, const char *locale, int32_t kind, int32_t *status) {
    return ((void *(*)(const UChar *, int32_t, const char *, int32_t, int32_t *))f)(zone, len, locale, kind, status);
}

int32_t aorta_icu_display_name(void *f, void *cal, int32_t kind, const char *locale, UChar *result, int32_t cap, int32_t *status) {
    return ((int32_t (*)(const void *, int32_t, const char *, UChar *, int32_t, int32_t *))f)(cal, kind, locale, result, cap, status);
}

void aorta_icu_close_cal(void *f, void *cal) {
    ((void (*)(void *))f)(cal);
}

void *aorta_icu_res_open(void *f, const char *package, const char *locale, int32_t *status) {
    return ((void *(*)(const char *, const char *, int32_t *))f)(package, locale, status);
}

void *aorta_icu_res_get_by_key(void *f, const void *res, const char *key, void *fill, int32_t *status) {
    return ((void *(*)(const void *, const char *, void *, int32_t *))f)(res, key, fill, status);
}

void *aorta_icu_res_get_string_by_key(void *f, const void *res, const char *key, int32_t *len, int32_t *status) {
    return ((void *(*)(const void *, const char *, int32_t *, int32_t *))f)(res, key, len, status);
}

void aorta_icu_res_close(void *f, void *res) {
    ((void (*)(void *))f)(res);
}

void *aorta_icu_curr_get_name(void *f, const UChar *cur, const char *locale, int32_t style, UBool *is_choice, int32_t *len, int32_t *status) {
    return ((void *(*)(const UChar *, const char *, int32_t, UBool *, int32_t *, int32_t *))f)(cur, locale, style, is_choice, len, status);
}

void *aorta_icu_curr_get_plural(void *f, const UChar *cur, const char *locale, UBool *is_choice, const char *plural, int32_t *len, int32_t *status) {
    return ((void *(*)(const UChar *, const char *, UBool *, const char *, int32_t *, int32_t *))f)(cur, locale, is_choice, plural, len, status);
}

void *aorta_icu_uloc_countries(void *f) {
    return ((void *(*)(void))f)();
}

int32_t aorta_icu_uloc_display_country(void *f, const char *locale, const char *display, UChar *out, int32_t cap, int32_t *status) {
    return ((int32_t (*)(const char *, const char *, UChar *, int32_t, int32_t *))f)(locale, display, out, cap, status);
}

void *aorta_icu_unumf_open(void *f, const UChar *skeleton, int32_t len, const char *locale, int32_t *status) {
    return ((void *(*)(const UChar *, int32_t, const char *, int32_t *))f)(skeleton, len, locale, status);
}

void *aorta_icu_unumf_open_result(void *f, int32_t *status) {
    return ((void *(*)(int32_t *))f)(status);
}

void aorta_icu_unumf_format_decimal(void *f, const void *fmt, const char *value, int32_t len, void *res, int32_t *status) {
    ((void (*)(const void *, const char *, int32_t, void *, int32_t *))f)(fmt, value, len, res, status);
}

int32_t aorta_icu_unumf_to_string(void *f, const void *res, UChar *buf, int32_t cap, int32_t *status) {
    return ((int32_t (*)(const void *, UChar *, int32_t, int32_t *))f)(res, buf, cap, status);
}

void aorta_icu_unumf_close(void *f, void *fmt) {
    ((void (*)(void *))f)(fmt);
}

void aorta_icu_unumf_close_result(void *f, void *res) {
    ((void (*)(void *))f)(res);
}

int32_t aorta_sh_indirect(void *f, const wchar_t *src, wchar_t *out, uint32_t cap, void *reserved) {
    return ((int32_t (*)(const wchar_t *, wchar_t *, uint32_t, void *))f)(src, out, cap, reserved);
}
