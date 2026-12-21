namespace web_robots;
import std;
import .internal.web_robots_core;

struct RobotsDecision {
    ok:               bool = false,
    rc:               i64  = 0,
    allowed:          bool = true,
    matched_len:      i64  = 0,
    exact_agent_used: bool = false,
}

fn robots_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_agent_or_path"; }
    return "unknown_robots_error";
}

fn eval_group(rules: const u8[:], want_agent: const u8[:], path: const u8[:], best_len: i64&, allowed: bool&) -> bool {
    var in_group = false;
    var found_group = false;
    best_len = -1;
    allowed = true;
    var start: i64 = 0;
    for i in 0..rules.len + 1 {
        if i == rules.len || rules[i] == 10 {
            let line = web_robots_core::trim(web_robots_core::_k_sub(rules[..], start, i));
            if line.len > 0 && line[0] != 35 {
                var col: i64 = -1;
                for j in line.len { if line[j] == 58 { col = j; break; } }
                if col > 0 {
                    let k = web_robots_core::trim(line[..col]);
                    let v = web_robots_core::trim(line[col + 1..]);
                    if web_robots_core::lower_eq(k, "user-agent") {
                        in_group = web_robots_core::lower_eq(v, want_agent);
                        if in_group { found_group = true; }
                    } else if in_group && v.len > 0 && web_robots_core::starts_with(path, v) {
                        let rule_len = v.len;
                        if web_robots_core::lower_eq(k, "allow") {
                            if rule_len >= best_len {
                                best_len = rule_len;
                                allowed = true;
                            }
                        } else if web_robots_core::lower_eq(k, "disallow") {
                            if rule_len > best_len {
                                best_len = rule_len;
                                allowed = false;
                            }
                        }
                    }
                }
            }
            start = i + 1;
        }
    }
    return found_group;
}

fn rules_for(robots_txt: const u8[:], agent: const u8[:], path: const u8[:]) -> RobotsDecision {
    if agent.len == 0 || path.len == 0 || path[0] != 47 {
        return RobotsDecision { ok: false, rc: 1, allowed: false, .. };
    }
    var bl: i64 = -1;
    var al = true;
    let exact = eval_group(robots_txt, agent, path, bl, al);
    if !exact {
        eval_group(robots_txt, "*", path, bl, al);
    }
    return RobotsDecision {
        ok:               true,
        rc:               0,
        allowed:          al,
        matched_len:      if bl < 0 { 0 } else { bl },
        exact_agent_used: exact,
    };
}
