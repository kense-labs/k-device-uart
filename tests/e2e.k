import std;
import device_uart from "..";

fn main() {
    var u = device_uart::UartPort { open: true, rx_avail: 5, .. };
    let f = device_uart::read_frame(u, 8);
    assert(f.ok && f.bytes == 5 && f.short_read && u.rx_avail == 0);

    u.rx_avail = 4;
    u.parity_err = true;
    let err = device_uart::read_frame(u, 4);
    assert(!err.ok && err.rc == 2);
    assert(device_uart::uart_diagnostic(err.rc) == "UART parity or framing error detected");
    assert(device_uart::uart_diagnostic(99) == "UART RX FIFO empty");
    let e1 = device_uart::read_frame(u, 0);
    assert(!e1.ok && e1.rc == 1);
    u.parity_err = false;
    u.rx_avail = 0;
    let e3 = device_uart::read_frame(u, 4);
    assert(!e3.ok && e3.rc == 3);
    print("E2E OK");
}
