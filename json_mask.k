namespace json_mask;

import std;
import .internal.json_mask_core;

struct MaskOutput {
    json:         u8[..255] = "",
    masked_count: i64       = 0,
    total_fields: i64       = 0,
}

inline fn mask_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 {
        return "ok";
    }
    if rc == 1 {
        return "invalid_json";
    }
    return "output_too_large";
}

inline fn is_sensitive_key(k: const u8[:]) -> bool {
    return json_mask_core::is_sensitive_key(k);
}

inline fn has_masked(out: MaskOutput) -> bool {
    return out.masked_count > 0;
}

inline fn buf_push(buf: u8[256]&, blen: i64&, b: u8) -> bool {
    if blen >= 255 {
        return false;
    }
    buf[blen] = b;
    blen += 1;
    return true;
}

inline fn buf_append(buf: u8[256]&, blen: i64&, s: const u8[:]) -> bool {
    let n = s.len;
    if blen + n > 255 {
        return false;
    }
    for i in n {
        buf[blen + i] = s[i];
    }
    blen += n;
    return true;
}

fn obscure_fields_with(src: const u8[:], custom_keys: const (const u8[:])[:], replacement: const u8[:], out: MaskOutput&) -> i64 {
    var buf: u8[256] = [0; 256];
    var blen: i64 = 1;
    buf[0] = 123;
    var masked: i64 = 0;
    var total:  i64 = 0;
    var p:      i64 = 0;
    let n = src.len;
    json_mask_core::skip_ws(src, p);
    if p >= n || src[p] != 123 {
        return 1;
    }
    p += 1;
    json_mask_core::skip_ws(src, p);
    if p < n && src[p] == 125 {
        p += 1;
        json_mask_core::skip_ws(src, p);
        if p != n {
            return 1;
        }
        out = MaskOutput { json: "{}", masked_count: 0, total_fields: 0 };
        return 0;
    }
    var closed = false;
    var overflow = false;
    while p < n {
        json_mask_core::skip_ws(src, p);
        let ks, ke, ok_k = json_mask_core::read_str(src, p);
        if !ok_k {
            return 1;
        }
        let key = src[ks..ke];
        json_mask_core::skip_ws(src, p);
        if p >= n || src[p] != 58 {
            return 1;
        }
        p += 1;
        let vs, ve, ok_v = json_mask_core::read_val_span(src, p);
        if !ok_v {
            return 1;
        }
        if total > 0 && !buf_push(buf, blen, 44) {
            overflow = true;
        }
        if !buf_push(buf, blen, 34) || !buf_append(buf, blen, key) || !buf_append(buf, blen, "\":") {
            overflow = true;
        }
        var sensitive = json_mask_core::is_sensitive_key(key);
        if !sensitive {
            for ck in custom_keys {
                if ck == key {
                    sensitive = true;
                    break;
                }
            }
        }
        if sensitive {
            if !buf_push(buf, blen, 34) || !buf_append(buf, blen, replacement) || !buf_push(buf, blen, 34) {
                overflow = true;
            }
            masked += 1;
        } else {
            if !buf_append(buf, blen, src[vs..ve]) {
                overflow = true;
            }
        }
        total += 1;
        json_mask_core::skip_ws(src, p);
        if p < n && src[p] == 44 {
            p += 1;
        } else if p < n && src[p] == 125 {
            p += 1;
            closed = true;
            break;
        } else {
            return 1;
        }
    }
    json_mask_core::skip_ws(src, p);
    if !closed || p != n {
        return 1;
    }
    if overflow || !buf_push(buf, blen, 125) {
        return 2;
    }
    out = MaskOutput { json: buf[0..blen], masked_count: masked, total_fields: total };
    return 0;
}

inline fn obscure_fields(src: const u8[:], out: MaskOutput&) -> i64 {
    let empty: (const u8[:])[0] = [];
    return obscure_fields_with(src, empty[..], "***", out);
}
