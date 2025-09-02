`include "axi/assign.svh"

module Top (
    input logic clk,
    input logic rst
);
    localparam axi_pkg::xbar_cfg_t xbar_cfg = '{
        NoSlvPorts: 32'd1,
        NoMstPorts: 32'd2,
        MaxMstTrans: 32'd10,
        MaxSlvTrans: 32'd6,
        FallThrough: 1'b0,
        LatencyMode: axi_pkg::CUT_ALL_AX,
        AxiAddrWidth: 32'd32,
        AxiDataWidth: 32'd32,
        NoAddrRules: 32'd2,
        default: '0
    };
    localparam axi_pkg::xbar_rule_32_t [xbar_cfg.NoAddrRules-1:0] AddrMap = '{
        '{idx: 32'd1, start_addr: 32'hffff_fff8, end_addr: 32'hffff_fffc},
        '{idx: 32'd0, start_addr: 32'hffff_fffc, end_addr: 32'hffff_ffff}
    };

    AXI_LITE #(
        .AXI_ADDR_WIDTH(32),
        .AXI_DATA_WIDTH(32)
    ) masters[1] ();
    AXI_LITE #(
        .AXI_ADDR_WIDTH(32),
        .AXI_DATA_WIDTH(32)
    ) slaves[2] ();
    FakeCore fake_core (
        .clk(clk),
        .rst(rst),
        .master_port(masters[0])
    );
    TextBuffer text_buffer (
        .clk(clk),
        .rst(rst),
        .slave_port(slaves[0])
    );
    Halt halt (
        .clk(clk),
        .rst(rst),
        .slave_port(slaves[1])
    );

    axi_lite_xbar_intf #(
        .Cfg   (xbar_cfg),
        .rule_t(axi_pkg::xbar_rule_32_t)
    ) i_xbar_dut (
        .clk_i                (clk),
        .rst_ni               (rst),
        .test_i               (1'b0),
        .slv_ports            (masters),
        .mst_ports            (slaves),
        .addr_map_i           (AddrMap),
        .en_default_mst_port_i('0),
        .default_mst_port_i   ('0)
    );
endmodule

module Testbench ();
    logic   clk;
    logic   rst;
    integer cnt;

    Top top (
        .clk(clk),
        .rst(rst)
    );

    initial begin
        cnt = 0;
        clk = 0;
        rst = 1;
        #5 rst = 0;
        #5 rst = 1;
    end

    initial begin
        wait (cnt == 1000);
        $display("Timeout!");
        $finish(1);
    end

    always #5 clk = ~clk;
    always #10 cnt = cnt + 1;
endmodule
