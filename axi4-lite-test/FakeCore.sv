module FakeCore (
    input logic clk,
    input logic rst,
    AXI_LITE.Master master_port
);
    typedef enum logic [1:0] {
        idle,
        send_char,
        send_end
    } lv1_state_t;
    typedef enum logic [1:0] {
        wait_aw_ready,
        wait_w_ready,
        wait_b_valid
    } lv2_state_t;

    string s = "Hello, World!\n";
    logic [7:0] char_to_send;
    logic [15:0] cnt;
    lv1_state_t lv1_state, n_lv1_state;
    lv2_state_t lv2_state, n_lv2_state;

    // state transition and reset logic
    always_ff @(posedge clk) begin
        if (rst == 0) begin
            // reset
            lv1_state <= idle;
            lv2_state <= wait_aw_ready;
            cnt <= 8'd0;
        end else begin
            // next state
            lv1_state <= n_lv1_state;
            lv2_state <= n_lv2_state;
        end
    end

    // next-state logic
    always_comb begin
        // set default values
        n_lv1_state = lv1_state;
        n_lv2_state = lv2_state;
        // calculate next state
        unique case (lv1_state)
            idle: begin
                n_lv1_state = send_char;
            end
            send_char: begin
                unique case (lv2_state)
                    wait_aw_ready: begin
                        if (master_port.aw_ready) begin
                            // AW handshake successfully
                            n_lv2_state = wait_w_ready;
                        end
                    end
                    wait_w_ready: begin
                        if (master_port.w_ready) begin
                            // W handshake successfully
                            n_lv2_state = wait_b_valid;
                        end
                    end
                    wait_b_valid: begin
                        if (master_port.b_valid) begin
                            if (cnt == s.len()) begin
                                n_lv1_state = send_end;
                            end
                            n_lv2_state = wait_aw_ready;
                        end
                    end
                    default: begin
                    end
                endcase
            end
            send_end: begin
                unique case (lv2_state)
                    wait_aw_ready: begin
                        if (master_port.aw_ready) begin
                            n_lv2_state = wait_w_ready;
                        end
                    end
                    wait_w_ready: begin
                        if (master_port.w_ready) begin
                            n_lv2_state = wait_b_valid;
                        end
                    end
                    wait_b_valid: begin
                        if (master_port.b_valid) begin
                            n_lv1_state = idle;
                            n_lv2_state = wait_aw_ready;
                        end
                    end
                    default: begin
                    end
                endcase
            end
            default: begin
            end
        endcase
    end

    // internal state transition logic
    always_ff @(posedge clk) begin
        if (lv1_state == send_char && lv2_state == wait_b_valid && master_port.b_valid) begin
            cnt <= cnt + 1;
        end else begin
            cnt <= cnt;
        end
    end

    // output logic
    always_comb begin
        // set default values (11 signals in total)
        master_port.aw_addr  = 32'd0;
        master_port.aw_prot  = 3'd0;
        master_port.aw_valid = 1'b0;
        master_port.w_data   = 32'd0;
        master_port.w_valid  = 32'b0;
        master_port.w_strb   = 8'd0;
        master_port.b_ready  = 1'b0;
        master_port.ar_addr  = 32'd0;
        master_port.ar_valid = 1'b0;
        master_port.ar_prot  = 3'd0;
        master_port.r_ready  = 1'b0;

        // output signal logics
        unique case (lv1_state)
            send_char: begin
                unique case (lv2_state)
                    wait_aw_ready: begin
                        master_port.aw_valid = 1'b1;
                        master_port.aw_addr  = 32'hffff_fff8;
                    end
                    wait_w_ready: begin
                        master_port.w_valid = 1'b1;
                        char_to_send = s[cnt];
                        master_port.w_data = {24'd0, char_to_send};
                        master_port.w_strb = 8'd1;
                    end
                    wait_b_valid: begin
                        master_port.b_ready = 1'b1;
                    end
                    default: begin
                    end
                endcase
            end
            send_end: begin
                unique case (lv2_state)
                    wait_aw_ready: begin
                        master_port.aw_valid = 1'b1;
                        master_port.aw_addr  = 32'hffff_fffc;
                    end
                    wait_w_ready: begin
                        master_port.w_valid = 1'b1;
                        master_port.w_data  = {31'd0, 1'b1};
                        master_port.w_strb  = 8'd1;
                    end
                    wait_b_valid: begin
                        master_port.b_ready = 1'b1;
                    end
                    default: begin
                    end
                endcase
            end
            default: begin
            end
        endcase
    end
endmodule : FakeCore
