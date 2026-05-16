module main (
    input clk,
    input rst,
    
    // Main production line sensors
    input row_in_sensor,      
    input rep_return_sensor,  

    // Bottle inspection sensors
    input fill_s1, input fill_s2, input fill_s3,
    input cap_s1, input cap_s2, input cap_s3,
    input label_s1, input label_s2, input label_s3,
	 
	 // Motor and actuator outputs
    output intake_motor,
    output belt_motor,
    output main_motor,
    output diverter_arm_out,

    // Repair line machine outputs
    output rep_fill1, output rep_fill2, output rep_fill3,
    output rep_cap1, output rep_cap2, output rep_cap3,
    output rep_label1, output rep_label2, output rep_label3,
	 
	 // Packaging, boxing, and maintenance outputs
    output pkg_trigger_out,
    output boxing_machine_en,
    output maint_light
);

	 // ==============================================================================
    // 1. INTERNAL WIRES - Connecting schematic blocks
    // ==============================================================================
    wire row_ok;
    wire diverter_arm_wire;
    wire valid_pack_entry_wire;
    wire limit_reached_wire;
    wire box_trigger_wire;
    wire maint_q_not_wire;
	 
	 // ==============================================================================
    // 2. COMBINATIONAL LOGIC (LOGIC GATES)
    // ==============================================================================
    
    // AND gate for all sensors (Is the row completely error-free?)
    assign row_ok = (fill_s1 & fill_s2 & fill_s3) &
                    (cap_s1 & cap_s2 & cap_s3) &
                    (label_s1 & label_s2 & label_s3);
						  
	 // Trigger diverter arm if there is an error (NOT gate)
    assign diverter_arm_wire = ~row_ok;
    assign diverter_arm_out = diverter_arm_wire; // Output to physical arm

    // Valid product entering packaging (OR gate: either error-free OR repaired)
    assign valid_pack_entry_wire = row_ok | rep_return_sensor;
	 
	 // Motor control logic (NOT / AND gates)
    assign intake_motor = ~limit_reached_wire; // Stop intake when limit is reached
    assign belt_motor = maint_q_not_wire;      // Stop belt if maintenance light is on
    // Stop main machines when maintenance is on OR when a repaired product is passing
    assign main_motor = maint_q_not_wire & ~rep_return_sensor; 

    assign boxing_machine_en = box_trigger_wire; // Trigger signal for boxing machine
	 
	 // ==============================================================================
    // 3. SUB-MODULE INSTANTIATIONS - Placing schematic blocks
    // ==============================================================================

    // Module 1: Shift Register (Error Memory)
	 shift_register_memory U1_ShiftReg (
        .clk(clk), 
        .rst(rst), 
        .diverter_arm(diverter_arm_wire),
        .fill_s1(fill_s1), .fill_s2(fill_s2), .fill_s3(fill_s3),
        .cap_s1(cap_s1), .cap_s2(cap_s2), .cap_s3(cap_s3),
		  .label_s1(label_s1), .label_s2(label_s2), .label_s3(label_s3),
        .rep_fill1(rep_fill1), .rep_fill2(rep_fill2), .rep_fill3(rep_fill3),
        .rep_cap1(rep_cap1), .rep_cap2(rep_cap2), .rep_cap3(rep_cap3),
        .rep_label1(rep_label1), .rep_label2(rep_label2), .rep_label3(rep_label3)
    );
	 
	 // Module 2: System Counters (Entry, Row and Pack Counter)
    system_counters U2_Counters (
        .clk(clk), 
        .rst(rst),
        .row_in_sensor(row_in_sensor),
        .valid_pack_entry(valid_pack_entry_wire),
        .limit_reached(limit_reached_wire),
        .pkg_trigger(pkg_trigger_out),
        .box_trigger(box_trigger_wire)
    );
	 
	 // Module 3: Maintenance Mode Lock (SR Flip-Flop)
    maintenance_flip_flop U3_Maint_FF (
        .clk(clk), 
        .rst(rst),
        .set_signal(box_trigger_wire), // Triggered when 16 packages are done
        .q(maint_light),               // Turns on the maintenance light
        .q_not(maint_q_not_wire)       // Inverted signal used to stop motors
    );

endmodule
