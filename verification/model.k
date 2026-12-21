import std;
import json_mask from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for has_pwd in 2 {
        for has_tok in 2 {
            for has_usr in 2 {
                for valid in 2 {
                    var s = str("{");
                    var need_comma = false;
                    var exp_mask: i64 = 0;
                    if has_usr == 1 {
                        s.append("\"user\":\"u1\"");
                        need_comma = true;
                    }
                    if has_pwd == 1 {
                        if need_comma { s.append(","); }
                        s.append("\"password\":\"p1\"");
                        need_comma = true;
                        exp_mask += 1;
                    }
                    if has_tok == 1 {
                        if need_comma { s.append(","); }
                        s.append("\"token\":\"t1\"");
                        exp_mask += 1;
                    }
                    if valid == 1 { s.append("}"); }
                    let expected = valid == 1;
                    var out = json_mask::MaskOutput { .. };
                    let rc = json_mask::obscure_fields(s[..], out);
                    let actual = rc == 0;
                    let no_leak = find(out.json[..], "p1") < 0 && find(out.json[..], "t1") < 0;
                    let post = if expected {
                        out.masked_count == exp_mask && no_leak && json_mask::has_masked(out) == (exp_mask > 0)
                    } else {
                        rc != 0 && out.total_fields == 0
                    };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }
}
