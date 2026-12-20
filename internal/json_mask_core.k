namespace json_mask_core;

import std;

fn is_sensitive_key(k: const u8[:]) -> bool {
    return k == "password" || k == "token" || k == "secret" || k == "api_key";
}

fn skip_ws(s: const u8[:], p: i64&) {
    while p < s.len && (s[p] == 32 || s[p] == 9 || s[p] == 10 || s[p] == 13) {
        p += 1;
    }
}

fn read_str(s: const u8[:], p: i64&) -> i64, i64, bool {
    if p >= s.len || s[p] != 34 {
        return 0, 0, false;
    }
    p += 1;
    let st = p;
    while p < s.len && s[p] != 34 {
        if s[p] == 92 && p + 1 < s.len {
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

fn read_val_span(s: const u8[:], p: i64&) -> i64, i64, bool {
    skip_ws(s, p);
    if p >= s.len {
        return 0, 0, false;
    }
    if s[p] == 34 {
        let st, en, ok = read_str(s, p);
        return st - 1, en + 1, ok;
    }
    let st = p;
    while p < s.len && s[p] != 44 && s[p] != 125 && s[p] != 32 && s[p] != 10 {
        p += 1;
    }
    return st, p, p > st;
}
