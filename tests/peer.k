import std;
import os;
import ipc_namedpipe from "..";
fn main() {
    let av = args(); let base = av[av.len - 1];
    for i in 3 {
        var msg = str(""); let n = ipc_namedpipe::open_named(str(base, ".in"), i + 255, msg);
        assert(n >= 0 && ipc_namedpipe::send_named(str(base, ".out"), i + 255, msg) == n);
    }
    var ack = str(""); assert(ipc_namedpipe::open_named(str(base, ".in"), 258, ack) == 0);
    assert(append_file(str(base, ".out"), "\x01\x02\0\0\0\x09x"));
}
