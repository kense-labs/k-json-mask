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

inline fn obscure_fields(src: const u8[:], out: MaskOutput&) -> i64 {
    var buf = str("{");
    var masked: i64 = 0;
    var total:  i64 = 0;
    var p:      i64 = 0;
    json_mask_core::skip_ws(src, p);
    if p >= src.len || json_mask_core::_k_at(src[..], p) != 123 {
        return 1;
    }
    p += 1;
    json_mask_core::skip_ws(src, p);
    if p < src.len && json_mask_core::_k_at(src[..], p) == 125 {
        p += 1;
        json_mask_core::skip_ws(src, p);
        if p != src.len {
            return 1;
        }
        out = MaskOutput { json: "{}", masked_count: 0, total_fields: 0 };
        return 0;
    }
    var closed = false;
    while p < src.len {
        json_mask_core::skip_ws(src, p);
        let ks, ke, ok_k = json_mask_core::read_str(src, p);
        if !ok_k {
            return 1;
        }
        let key = json_mask_core::_k_sub(src[..], ks, ke);
        json_mask_core::skip_ws(src, p);
        if p >= src.len || json_mask_core::_k_at(src[..], p) != 58 {
            return 1;
        }
        p += 1;
        let vs, ve, ok_v = json_mask_core::read_val_span(src, p);
        if !ok_v {
            return 1;
        }
        if total > 0 {
            buf.push(44);
        }
        buf.push(34);
        buf.append(key);
        buf.append("\":");
        let sensitive = json_mask_core::is_sensitive_key(key);
        if sensitive {
            buf.append("\"***\"");
            masked += 1;
        } else {
            buf.append(json_mask_core::_k_sub(src[..], vs, ve));
        }
        total += 1;
        json_mask_core::skip_ws(src, p);
        if p < src.len && json_mask_core::_k_at(src[..], p) == 44 {
            p += 1;
        } else if p < src.len && json_mask_core::_k_at(src[..], p) == 125 {
            p += 1;
            closed = true;
            break;
        } else {
            return 1;
        }
    }
    json_mask_core::skip_ws(src, p);
    if !closed || p != src.len {
        return 1;
    }
    buf.push(125);
    if buf.len > 255 {
        return 2;
    }
    out = MaskOutput { json: buf[..], masked_count: masked, total_fields: total };
    return 0;
}
