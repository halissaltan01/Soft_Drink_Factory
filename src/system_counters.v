module system_counters (
    input clk,
    input rst,
    input row_in_sensor,      // New row entering the factory
    input valid_pack_entry,   // Error-free or repaired row ready for packing

    output reg limit_reached, // 64 new rows entered, stop intake
    output reg pkg_trigger,   // 4 rows completed, trigger packaging
    output reg box_trigger    // 16 packages completed, trigger boxing
);
	 // Internal Counter Variables
    reg [5:0] entry_count; // 0-63 (Counts incoming rows)
    reg [1:0] row_count;   // 0-3 (Counts rows inside a package)
    reg [3:0] pack_count;  // 0-15 (Counts packages inside a box)
	 
	 always @(posedge clk or posedge rst) begin
        if (rst) begin
            // Clear all counters and triggers on reset
            entry_count <= 0;
            row_count <= 0;
            pack_count <= 0;
            limit_reached <= 0;
            pkg_trigger <= 0;
            box_trigger <= 0;
        end else begin
		  // Reset triggers by default, active only for one clock cycle
            pkg_trigger <= 0;
            box_trigger <= 0;

            // --- 1. ENTRY COUNTER (Draining Logic) ---
				if (row_in_sensor && !limit_reached) begin
                if (entry_count == 63) begin
                    limit_reached <= 1'b1; // Stop intake after 64th row
                    entry_count <= 0;
                end else begin
                    entry_count <= entry_count + 1;
                end
            end
				
				// --- 2. PACKAGING AND BOXING COUNTERS ---
            if (valid_pack_entry) begin
                if (row_count == 3) begin
                    row_count <= 0;
                    pkg_trigger <= 1'b1; // 4 rows completed -> Package Ready!

                    // Check box counter when a package is ready
						  if (pack_count == 15) begin
                        pack_count <= 0;
                        box_trigger <= 1'b1; // 16 packages completed -> Box Ready!
                    end else begin
                        pack_count <= pack_count + 1;
                    end
                end else begin
						  row_count <= row_count + 1;
                end
            end
        end
    end
endmodule 