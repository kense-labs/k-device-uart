import std;
import device_uart from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for op in 0..2 {
        for pe in 0..2 {
            for fe in 0..2 {
                for av in 0..4 {
                    var u = device_uart::UartPort { open: op == 1, parity_err: pe == 1, framing_err: fe == 1, rx_avail: av * 2 };
                    let exp = op == 1 && pe == 0 && fe == 0 && av > 0;
                    let got = if av * 2 < 4 { av * 2 } else { 4 };
                    let r = device_uart::read_frame(u, 4);
                    let post = if exp { r.rc == 0 && r.bytes == got && r.short_read == (got < 4) && u.rx_avail == av * 2 - got } else { r.rc > 0 && u.rx_avail == av * 2 };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
