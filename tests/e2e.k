import std;
import ipc_namedpipe from "..";
import os;
fn main() {
    var tmp = str(""); assert(temp_dir(tmp)); let base = str(tmp, "/kpipe-", clock_ns());
    let req = str(base, ".in"); let resp = str(base, ".out");
    let setup = proc_spawn_ex(str("mkfifo\0-m\0600\0", req, "\0", resp, "\0\0"), "", "", true, "", false, false);
    assert(setup > 0 && proc_wait(setup) == 0); proc_close(setup);
    defer delete_file(req); defer delete_file(resp);
    let peer = proc_spawn_ex(str("k\0run\0tests/peer.k\0--\0", base, "\0\0"), "", "", true, "", false, false);
    assert(peer > 0); defer proc_close(peer);
    var data = str("");
    for i in 3 {
        if i == 1 { data.append("ab\0cd"); }
        if i == 2 { for j in 32768 { data.append("Kabc"); } }
        assert(ipc_namedpipe::send_named(req, i + 255, data) == data.len);
        var r = str(""); assert(ipc_namedpipe::open_named(resp, i + 255, r) == data.len && r[..] == data[..]);
        assert(ipc_namedpipe::namedpipe_diagnostic(ipc_namedpipe::open_named(req, -1, r)) == "invalid endpoint" && r[..] == data[..]);
    }
    assert(ipc_namedpipe::send_named(req, 258, "") == 0);
    var keep = str("ok"); assert(ipc_namedpipe::open_named(resp, 258, keep) == -3 && keep[..] == "ok");
    assert(proc_wait(peer) == 0); print("E2E OK");
}
