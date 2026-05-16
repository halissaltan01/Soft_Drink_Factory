module maintenance_flip_flop (
    input clk,
    input rst,            // Reset signal (R) - Clears the maintenance mode
    input set_signal,     // Set signal (S) - Triggers the maintenance mode
    
    output reg q,         // Q output (Maintenance Light)
    output wire q_not     // Inverted Q output (Used to stop motors)
);

	 // Q_not is always the exact opposite of Q
    assign q_not = ~q;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // When Reset is active (1), clear Q to 0
            q <= 1'b0;
        end else if (set_signal) begin
				// When Set is active (1), set Q to 1
            q <= 1'b1;
        end
        // If neither is active, Q holds its current state automatically
    end

endmodule 