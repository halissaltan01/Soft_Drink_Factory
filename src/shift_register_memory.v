module shift_register_memory (
    input clk,
    input rst,
    input diverter_arm,         
    
    // Production line sensor inputs
    input fill_s1, input fill_s2, input fill_s3,
    input cap_s1,  input cap_s2,  input cap_s3,
    input label_s1, input label_s2, input label_s3,
	 // Repair line motor outputs
    output rep_fill1, output rep_fill2, output rep_fill3,
    output rep_cap1,  output rep_cap2,  output rep_cap3,
    output rep_label1, output rep_label2, output rep_label3
);
parameter SR_DEPTH = 4; // Delay line depth
    
    reg [8:0] shift_reg [0:SR_DEPTH-1]; // 9-bit wide memory array
    integer i;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // Clear memory on reset
            for (i = 0; i < SR_DEPTH; i = i + 1) begin
                shift_reg[i] <= 9'b0;
            end
			end else begin
            // Shift data to the next stage
            for (i = 1; i < SR_DEPTH; i = i + 1) begin
                shift_reg[i] <= shift_reg[i-1];
            end

            // Load new inverted data if error occurs, else load zeros
				if (diverter_arm == 1'b1) begin
                shift_reg[0] <= {~fill_s3, ~fill_s2, ~fill_s1, 
                                 ~cap_s3, ~cap_s2, ~cap_s1, 
                                 ~label_s3, ~label_s2, ~label_s1};
            end else begin
                shift_reg[0] <= 9'b0;
            end
        end
    end
	 
	 // Output assignments from the last stage
    assign rep_fill3  = shift_reg[SR_DEPTH-1][8];
    assign rep_fill2  = shift_reg[SR_DEPTH-1][7];
    assign rep_fill1  = shift_reg[SR_DEPTH-1][6];
    
    assign rep_cap3   = shift_reg[SR_DEPTH-1][5];
    assign rep_cap2   = shift_reg[SR_DEPTH-1][4];
    assign rep_cap1   = shift_reg[SR_DEPTH-1][3];
    
    assign rep_label3 = shift_reg[SR_DEPTH-1][2];
    assign rep_label2 = shift_reg[SR_DEPTH-1][1];
    assign rep_label1 = shift_reg[SR_DEPTH-1][0];
	 
endmodule 