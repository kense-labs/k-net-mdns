namespace net_mdns;
import std;
import .internal.net_mdns_core;

struct MdnsResult {
    ok:         bool = false,
    rc:         i64  = 0,
    matched:    i64  = 0,
    port:       i64  = 0,
    expires_at: i64  = 0,
}

fn mdns_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_service_name"; }
    if rc == 2 { return "malformed_record"; }
    if rc == 3 { return "invalid_port_or_host"; }
    if rc == 4 { return "no_live_service_found"; }
    return "unknown_mdns_error";
}

// Record line format: "instance|service|host.local|port|expires_at"
fn discover_service(
    records:      const u8[:],
    want_service: const u8[:],
    now_sec:      i64,
    host_out:     u8[>..]&,
) -> MdnsResult {
    if !net_mdns_core::valid_service_type(want_service) {
        return MdnsResult { ok: false, rc: 1, .. };
    }
    var matched:   i64 = 0;
    var best_port: i64 = 0;
    var best_exp:  i64 = 0;
    var best_hs:   i64 = 0;
    var best_he:   i64 = 0;

    var start: i64 = 0;
    for i in 0..records.len + 1 {
        if i == records.len || records[i] == 10 {
            if i > start {
                let line = net_mdns_core::_k_sub(records[..], start, i);
                let p1 = net_mdns_core::find_char(line, 124, 0);
                if p1 <= 0 { return MdnsResult { ok: false, rc: 2, .. }; }
                let p2 = net_mdns_core::find_char(line, 124, p1 + 1);
                if p2 <= p1 + 1 { return MdnsResult { ok: false, rc: 2, .. }; }
                let p3 = net_mdns_core::find_char(line, 124, p2 + 1);
                if p3 <= p2 + 1 { return MdnsResult { ok: false, rc: 2, .. }; }
                let p4 = net_mdns_core::find_char(line, 124, p3 + 1);
                if p4 <= p3 + 1 || p4 + 1 >= line.len { return MdnsResult { ok: false, rc: 2, .. }; }

                let svc = net_mdns_core::_k_sub(line, p1 + 1, p2);
                let host = net_mdns_core::_k_sub(line, p2 + 1, p3);
                let port = net_mdns_core::parse_i64(net_mdns_core::_k_sub(line, p3 + 1, p4));
                let exp_at = net_mdns_core::parse_i64(net_mdns_core::_k_sub(line, p4 + 1, line.len));
                if port < 1 || port > 65535 || !net_mdns_core::has_suffix(host, ".local") || exp_at < 0 {
                    return MdnsResult { ok: false, rc: 3, .. };
                }
                if svc == want_service && exp_at > now_sec {
                    if matched == 0 || exp_at > best_exp {
                        best_port = port;
                        best_exp = exp_at;
                        best_hs = start + p2 + 1;
                        best_he = start + p3;
                    }
                    matched += 1;
                }
            }
            start = i + 1;
        }
    }
    if matched == 0 {
        return MdnsResult { ok: false, rc: 4, .. };
    }
    host_out.clear();
    host_out.append(net_mdns_core::_k_sub(records[..], best_hs, best_he));
    return MdnsResult { ok: true, rc: 0, matched: matched, port: best_port, expires_at: best_exp };
}
