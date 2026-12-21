import std;
import json_mask from "..";

fn main() {
    var res = json_mask::MaskOutput { .. };
    let rc = json_mask::obscure_fields("{\"user\":\"alice\",\"password\":\"hunter2\",\"token\":\"tok123\"}", res);
    assert(rc == 0 && res.masked_count == 2 && res.total_fields == 3);
    assert(res.json[..] == "{\"user\":\"alice\",\"password\":\"***\",\"token\":\"***\"}");

    let rc_bad = json_mask::obscure_fields("{\"password\":", res);
    assert(rc_bad == 1 && json_mask::mask_diagnostic(rc_bad) == "invalid_json");
    assert(res.masked_count == 2);

    // Empty object, non-string scalars, escapes, syntax errors, oversized output & diagnostics
    var r2 = json_mask::MaskOutput { .. };
    assert(json_mask::obscure_fields(" { } ", r2) == 0 && r2.json[..] == "{}");
    assert(json_mask::obscure_fields("{\"a\\\"b\":123}", r2) == 0 && r2.total_fields == 1);
    assert(json_mask::obscure_fields("bad", r2) == 1);
    assert(json_mask::obscure_fields("{}x", r2) == 1);
    assert(json_mask::obscure_fields("{1:2}", r2) == 1);
    assert(json_mask::obscure_fields("{\"unterm", r2) == 1);
    assert(json_mask::obscure_fields("{\"a\" 1}", r2) == 1);
    assert(json_mask::obscure_fields("{\"a\":1 x}", r2) == 1);
    assert(json_mask::obscure_fields("{\"a\":1}x", r2) == 1);
    assert(json_mask::obscure_fields("{\"k\":\"0123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345\"}", r2) == 2);
    assert(json_mask::mask_diagnostic(0) == "ok");
    assert(json_mask::mask_diagnostic(2) == "output_too_large");
    assert(json_mask::is_sensitive_key("password") && json_mask::is_sensitive_key("api_key") && !json_mask::is_sensitive_key("user"));
    assert(json_mask::has_masked(res) && !json_mask::has_masked(r2));
    var r3 = json_mask::MaskOutput { .. };
    let custom = ["email", "ssn"];
    assert(json_mask::obscure_fields_with("{\"user\":\"a\",\"email\":\"a@b\",\"ssn\":\"123\"}", custom[..], "REDACTED", r3) == 0);
    assert(r3.masked_count == 2 && r3.json[..] == "{\"user\":\"a\",\"email\":\"REDACTED\",\"ssn\":\"REDACTED\"}");
    print("E2E OK");
}
