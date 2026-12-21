namespace json_mask_core;

import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}

inline fn _k_at(b: const u8[:], i: i64) -> u8 {
    return if i >= 0 && i < b.len { b[i] } else { 0 };
}
inline fn is_sensitive_key(k: const u8[:]) -> bool {
    return k == "password" || k == "token" || k == "secret" || k == "api_key";
}

inline fn skip_ws(s: const u8[:], p: i64&) {
    while p < s.len && (_k_at(s[..], p) == 32 || _k_at(s[..], p) == 9 || _k_at(s[..], p) == 10 || _k_at(s[..], p) == 13) {
        p += 1;
    }
}

inline fn read_str(s: const u8[:], p: i64&) -> i64, i64, bool {
    if p >= s.len || _k_at(s[..], p) != 34 {
        return 0, 0, false;
    }
    p += 1;
    let st = p;
    while p < s.len && _k_at(s[..], p) != 34 {
        if _k_at(s[..], p) == 92 && p + 1 < s.len {
            p += 2;
        } else {
            p += 1;
        }
    }
    if p >= s.len {
        return 0, 0, false;
    }
    let en = p;
    p += 1;
    return st, en, true;
}

inline fn read_val_span(s: const u8[:], p: i64&) -> i64, i64, bool {
    skip_ws(s, p);
    if p >= s.len {
        return 0, 0, false;
    }
    if _k_at(s[..], p) == 34 {
        let st, en, ok = read_str(s, p);
        return st - 1, en + 1, ok;
    }
    let st = p;
    while p < s.len && _k_at(s[..], p) != 44 && _k_at(s[..], p) != 125 && _k_at(s[..], p) != 32 && _k_at(s[..], p) != 10 {
        p += 1;
    }
    return st, p, p > st;
}
