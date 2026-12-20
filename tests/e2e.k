import std;
import web_robots from "..";

fn main() {
    let txt = "User-agent: *\nDisallow: /admin\nAllow: /admin/public\nDisallow: /tie\nAllow: /tie\nUser-agent: KBot\nDisallow: /";
    // 01: longest match Allow beats shorter Disallow, tie goes to Allow, exact agent overrides *
    let r1 = web_robots::rules_for(txt, "OtherBot", "/admin/secret");
    assert(r1.ok && !r1.allowed && !r1.exact_agent_used);
    let r2 = web_robots::rules_for(txt, "OtherBot", "/admin/public/page");
    assert(r2.ok && r2.allowed);
    let r3 = web_robots::rules_for(txt, "OtherBot", "/tie/x");
    assert(r3.ok && r3.allowed);
    let r4 = web_robots::rules_for(txt, "KBot", "/admin/public/page");
    assert(r4.ok && !r4.allowed && r4.exact_agent_used);

    // 02: diagnostics for invalid path or empty agent
    let e1 = web_robots::rules_for(txt, "", "/");
    assert(!e1.ok && e1.rc == 1 && web_robots::robots_diagnostic(e1.rc) == "invalid_agent_or_path");
    let e2 = web_robots::rules_for(txt, "Bot", "no-slash");
    assert(!e2.ok && e2.rc == 1);

    // 03: isolated replay on empty robots.txt defaults allow
    let r5 = web_robots::rules_for("", "Bot", "/anything");
    assert(r5.ok && r5.allowed && r5.matched_len == 0);
    // diagnostic coverage
    assert(web_robots::robots_diagnostic(0) == "ok");
    assert(web_robots::robots_diagnostic(1) == "invalid_agent_or_path");
    assert(web_robots::robots_diagnostic(99) == "unknown_robots_error");
    assert(web_robots::robots_diagnostic(-1) == "unknown_robots_error");
    print("E2E OK");
}
