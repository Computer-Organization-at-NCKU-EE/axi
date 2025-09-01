module FakeCore (
    input logic clk,
    input logic rst,
    AXI_LITE.Master master_port
);
    typedef enum logic [1:0] {
        idle,
        send_char,
        send_end
    } states;
    // typedef enum logic[1:0]
    logic char_to_send;
endmodule : FakeCore
