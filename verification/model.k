import std;
import ipc_namedpipe from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for seq in 3 { for size in 10 { for len in 5 {
        var h: u8[9] = [1, 0, 0, 0, 0, len as u8, 97, 98, 99];
        var dst = str("!"); let rc = ipc_namedpipe::unpack(h[0..size], 255 + seq, dst);
        let want = seq == 1 && size == 6 + len;
        var ok = dst[..] == "!";
        if want { let expect = str("!", "abc"[0..len]); ok = dst[..] == expect[..] && rc == len; }
        law(k, want, rc >= 0, ok); k += 1;
    } } }
}
