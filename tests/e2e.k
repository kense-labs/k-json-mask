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
    print("E2E OK");
}
