namespace ipc_namedpipe;
import std;
import os;
fn namedpipe_diagnostic(rc: i64) -> const u8[:] {
    if rc == -1 { return "invalid endpoint"; }
    if rc == -2 { return "pipe unavailable"; }
    if rc == -3 { return "incomplete or oversized message"; }
    if rc == -4 { return "unexpected sequence"; }
    return "ok";
}
fn endpoint(path: const u8[:], seq: i64) -> bool {
    return path.len > 0 && !contains(path, 0) && seq >= 0 && seq <= 65535;
}
fn unpack(frame: const u8[:], seq: i64, out: u8[>..]&) -> i64 {
    if frame.len < 6 || frame.len > 1048582 { return -3; }
    if (frame[0] as i64) * 256 + frame[1] != seq { return -4; }
    var n: i64 = 0;
    for i in 4 { n = n * 256 + frame[2 + i]; }
    if n != frame.len - 6 { return -3; }
    out.append(frame[6..]); return n;
}
// Both paths must name precreated trusted FIFOs with one writer per direction.
fn send_named(path: const u8[:], seq: i64, data: const u8[:]) -> i64 {
    if !endpoint(path, seq) { return -1; }
    let n = data.len; if n > 1048576 { return -3; }
    var h: u8[6] = [(seq >> 8) as u8, (seq & 255) as u8, 0, (n >> 16) as u8, ((n >> 8) & 255) as u8, (n & 255) as u8];
    var wire = str(""); wire.append(h[..]); wire.append(data);
    if !append_file(path, wire) { return -2; } return n;
}
fn open_named(path: const u8[:], seq: i64, out: u8[>..]&) -> i64 {
    if !endpoint(path, seq) { return -1; }
    let id = os_reader::open(path); if id == 0 { return -2; }
    defer os_reader::close(id);
    var wire = str("");
    loop {
        let n = os_reader::read(id, wire, 1048583 - wire.len);
        if n < 0 { return -2; } if n == 0 { break; } if wire.len > 1048582 { return -3; }
    }
    return unpack(wire, seq, out);
}
