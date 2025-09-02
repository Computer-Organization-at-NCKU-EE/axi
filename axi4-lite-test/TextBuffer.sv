module TextBuffer (
    input logic clk,
    input logic rst,
    AXI_LITE.Slave slave_port
);
    typedef enum logic [1:0] {
        wait_write_addr,
        wait_write_data,
        send_write_resp
    } state_t;

    state_t state, n_state;
    logic char_valid;
    logic [7:0] char_buffer;

    // state transition logic
    always_ff @(posedge clk) begin
        if (!rst) begin
            state <= wait_write_addr;
            char_buffer <= 8'd0;
            char_valid <= 1'b0;
        end else begin
            state <= n_state;
        end
    end

    // next-state logic
    always_comb begin
        unique case (state)
            wait_write_addr: begin
                if (slave_port.aw_valid) begin
                    n_state = wait_write_data;
                end else begin
                    n_state = state;
                end
            end
            wait_write_data: begin
                if (slave_port.w_valid) begin
                    n_state = send_write_resp;
                end else begin
                    n_state = state;
                end
            end
            send_write_resp: begin
                n_state = wait_write_addr;
            end
            default: begin
                n_state = wait_write_addr;
            end
        endcase
    end

    // internal FFs transition logics
    always_ff @(posedge clk) begin
        if (state == wait_write_data && slave_port.w_valid) begin
            char_buffer <= slave_port.w_data[7:0];
            char_valid  <= 1'b1;
        end else begin
            if (char_valid) begin
                $write("%c", char_buffer);
                char_valid <= 1'b0;
            end else begin
                char_valid <= char_valid;
            end
        end
    end

    // output logic
    always_comb begin
        // default output values
        slave_port.aw_ready = '0;
        slave_port.w_ready  = '0;
        slave_port.b_resp   = '0;
        slave_port.b_valid  = '0;
        slave_port.ar_ready = '0;
        slave_port.r_data   = '0;
        slave_port.r_resp   = '0;
        slave_port.r_valid  = '0;

        if (state == wait_write_addr) begin
            slave_port.aw_ready = 1'b1;
        end else if (state == wait_write_data) begin
            slave_port.w_ready = 1'b1;
        end else begin
            slave_port.b_resp  = 1'b00;
            slave_port.b_valid = 1'b1;
        end
    end
endmodule : TextBuffer
