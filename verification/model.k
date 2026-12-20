import std;
import net_mdns from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let recs = [
        "p1|_http._tcp.local|a.local|80|200",
        "p2|_http._tcp.local|b.local|65535|200",
        "p3|_http._tcp.local|c.local|0|200",
        "p4|_http._tcp.local|c.com|80|200",
        "bad_record",
    ];
    let wants = ["_http._tcp.local", "_ssh._tcp.local", "_http._tcp.org"];
    let nows = [50, 200, 250];
    for ri in 5 {
        for wi in 3 {
            for ni in 3 {
                var out = str("x");
                let r = net_mdns::discover_service(recs[ri], wants[wi], nows[ni], out);
                let exp = ri < 2 && wi == 0 && ni == 0;
                let post = if exp {
                    r.rc == 0 && r.matched == 1 && r.port >= 1 && out[..] != "x"
                } else {
                    r.rc != 0 && out[..] == "x"
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
