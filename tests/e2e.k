import std;
import net_mdns from "..";

fn main() {
    // 01: discover live _http._tcp.local choosing freshest expiry
    let recs = "a|_http._tcp.local|box1.local|8080|120\nb|_http._tcp.local|box2.local|8081|300\nc|_ssh._tcp.local|box3.local|22|500";
    var host: u8[>..] = [];
    let r = net_mdns::discover_service(recs, "_http._tcp.local", 100, host);
    assert(r.ok && r.matched == 2 && r.port == 8081 && host[..] == "box2.local");

    // 02: diagnostics for non-local service, bad port, expired
    var keep = str("none");
    let e1 = net_mdns::discover_service(recs, "_http._tcp.com", 100, keep);
    assert(!e1.ok && e1.rc == 1 && net_mdns::mdns_diagnostic(e1.rc) == "invalid_service_name" && keep[..] == "none");
    let e2 = net_mdns::discover_service("a|_http._tcp.local|box1.local|0|300", "_http._tcp.local", 100, keep);
    assert(!e2.ok && e2.rc == 3 && net_mdns::mdns_diagnostic(e2.rc) == "invalid_port_or_host");
    let e3 = net_mdns::discover_service(recs, "_http._tcp.local", 400, keep);
    assert(!e3.ok && e3.rc == 4 && net_mdns::mdns_diagnostic(e3.rc) == "no_live_service_found");

    // 03: isolated replay
    var host2: u8[>..] = [];
    let r2 = net_mdns::discover_service(recs, "_ssh._tcp.local", 100, host2);
    assert(r2.ok && r2.port == 22 && host2[..] == "box3.local");
    // diagnostic coverage
    assert(net_mdns::mdns_diagnostic(0) == "ok");
    assert(net_mdns::mdns_diagnostic(1) == "invalid_service_name");
    assert(net_mdns::mdns_diagnostic(2) == "malformed_record");
    assert(net_mdns::mdns_diagnostic(3) == "invalid_port_or_host");
    assert(net_mdns::mdns_diagnostic(4) == "no_live_service_found");
    assert(net_mdns::mdns_diagnostic(99) == "unknown_mdns_error");
    assert(net_mdns::mdns_diagnostic(-1) == "unknown_mdns_error");
    // edge coverage
    let e4 = net_mdns::discover_service("broken_record", "_http._tcp.local", 100, keep);
    assert(!e4.ok && e4.rc == 2 && net_mdns::mdns_diagnostic(e4.rc) == "malformed_record");
    print("E2E OK");
}
