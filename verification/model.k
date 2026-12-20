import std;
import web_robots from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let txt = "User-agent: *\nDisallow: /priv\nAllow: /priv/ok\nDisallow: /same\nAllow: /same\nUser-agent: Spec\nDisallow: /";
    let agents = ["Gen", "Spec", ""];
    let paths = ["/open", "/priv/x", "/priv/ok/1", "/same/a", "bad"];
    for ai in 3 {
        for pi in 5 {
            let r = web_robots::rules_for(txt, agents[ai], paths[pi]);
            let exp = ai < 2 && pi < 4;
            let want_allow = if ai == 1 { false } else { pi != 1 };
            let post = if exp {
                r.rc == 0 && r.allowed == want_allow && r.exact_agent_used == (ai == 1)
            } else {
                r.rc == 1 && !r.allowed
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
