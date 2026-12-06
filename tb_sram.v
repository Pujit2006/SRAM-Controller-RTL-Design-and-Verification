
`timescale 1ns/1ps
module sram_controller_tb;

reg clk, rst_n, cs, we, oe, drive_en;
reg [7:0] addr, data_in;
wire [7:0] data;
wire ready;

integer pass_count=0, fail_count=0;

assign data = drive_en ? data_in : 8'hzz;

sram_controller dut(.clk(clk), .rst_n(rst_n), .cs(cs), .we(we), .oe(oe), .addr(addr), .data(data), .ready(ready));

always #5 clk = ~clk;

// WRITE task
task write_mem;
input [7:0] a, d;
begin
    @(negedge clk);
    cs=1; we=1; oe=0; addr=a; data_in=d; drive_en=1;

    wait(ready==1);
    #1;

    if(dut.mem[a] === d) begin
        $display("WRITE PASS: Addr=%h Data=%h",a,d);
        pass_count=pass_count+1;
    end
    else begin
        $display("WRITE FAIL: Addr=%h Expected=%h Got=%h",a,d,dut.mem[a]);
        fail_count=fail_count+1;
    end

    @(negedge clk);
    cs=0; we=0; drive_en=0;
    @(posedge clk); #1;
end
endtask

// READ task
task read_mem;
input [7:0] a, expected;
begin
    @(negedge clk);
    cs=1; we=0; oe=1; addr=a; drive_en=0;

    wait(ready==1);
    #1;

    if(data === expected) begin
        $display("READ PASS: Addr=%h Data=%h",a,data);
        pass_count=pass_count+1;
    end
    else begin
        $display("READ FAIL: Addr=%h Expected=%h Got=%h",a,expected,data);
        fail_count=fail_count+1;
    end

    @(negedge clk);
    cs=0; oe=0;
    @(posedge clk); #1;
end
endtask

initial begin
    clk=0; rst_n=0; cs=0; we=0; oe=0;
    addr=0; data_in=0; drive_en=0;

    #10 rst_n=1;

    // TEST 1: Basic WRITE and READ
    write_mem(8'h0A,8'hA5);
    read_mem(8'h0A,8'hA5);

    // TEST 2: Different address and data
    write_mem(8'h14,8'h3C);
    read_mem(8'h14,8'h3C);

    // TEST 3: Boundary address - first location
    write_mem(8'h00,8'hFF);
    read_mem(8'h00,8'hFF);

    // TEST 4: Boundary address - last location
    write_mem(8'hFF,8'h96);
    read_mem(8'hFF,8'h96);

    // TEST 5: Overwrite existing location
    write_mem(8'h0A,8'h55);
    read_mem(8'h0A,8'h55);

    // TEST 6: Check previous locations retain data
    read_mem(8'h14,8'h3C);
    read_mem(8'h00,8'hFF);
    read_mem(8'hFF,8'h96);

    // TEST 7: Chip Select disabled
    @(negedge clk);
    cs=0; we=1; addr=8'h0A;
    data_in=8'hAA; drive_en=1;

    repeat(3) @(posedge clk);
    #1;

    if(dut.mem[8'h0A] === 8'h55 && ready==0) begin
        $display("CS DISABLED PASS");
        pass_count=pass_count+1;
    end
    else begin
        $display("CS DISABLED FAIL");
        fail_count=fail_count+1;
    end

    @(negedge clk);
    drive_en=0; we=0;

    // TEST 8: Output Enable disabled
    @(negedge clk);
    cs=1; we=0; oe=0; addr=8'h0A;

    repeat(3) @(posedge clk);
    #1;

    if(data === 8'hzz && ready==0) begin
        $display("OE DISABLED PASS");
        pass_count=pass_count+1;
    end
    else begin
        $display("OE DISABLED FAIL");
        fail_count=fail_count+1;
    end

    @(negedge clk);
    cs=0;

    // TEST 9: Reset verification
    rst_n=0;
    #1;

    if(ready==0 && dut.state==dut.idle) begin
        $display("RESET PASS");
        pass_count=pass_count+1;
    end
    else begin
        $display("RESET FAIL");
        fail_count=fail_count+1;
    end

    #10 rst_n=1;

    // Check memory retention after reset
    read_mem(8'h0A,8'h55);

    // FINAL RESULTS
    $display("--------------------------------");
    $display("TOTAL TESTS : %0d",pass_count+fail_count);
    $display("PASSED      : %0d",pass_count);
    $display("FAILED      : %0d",fail_count);
    $display("--------------------------------");

    if(fail_count==0)
        $display("ALL TESTS PASSED!");
    else
        $display("SOME TESTS FAILED!");

    #10 $finish;
end

// Simulation timeout
initial begin
    #2000;
    $display("ERROR: Simulation timeout!");
    $finish;
end

endmodule
