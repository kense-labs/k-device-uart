namespace device_uart;

import std;
import .internal.device_uart_core;

struct UartPort {
    open:        bool = true,
    parity_err:  bool = false,
    framing_err: bool = false,
    rx_avail:    i64  = 0,
}

struct UartFrame {
    ok:         bool = false,
    rc:         i64  = 0,
    bytes:      i64  = 0,
    short_read: bool = false,
}

inline fn uart_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "UART port closed or invalid request length"; }
    if rc == 2 { return "UART parity or framing error detected"; }
    return "UART RX FIFO empty";
}

inline fn read_frame(u: UartPort&, want: i64) -> UartFrame {
    if !u.open || want <= 0 {
        return UartFrame { ok: false, rc: 1, .. };
    }
    if u.parity_err || u.framing_err {
        return UartFrame { ok: false, rc: 2, .. };
    }
    if u.rx_avail <= 0 {
        return UartFrame { ok: false, rc: 3, .. };
    }
    let got = device_uart_core::min_i64(want, u.rx_avail);
    u.rx_avail -= got;
    return UartFrame { ok: true, rc: 0, bytes: got, short_read: got < want };
}
