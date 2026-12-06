module sram_controller(
    input clk, rst_n, cs, we, oe, //oe is a READ request, when oe = 1, SRAM wants to read data
    input [7:0] addr,          // 8-bit address
    inout [7:0] data,          // 8-bit bidirectional data bus, same bus is used for both read and write ops
    output reg ready
);

localparam idle  = 2'b00,
           read  = 2'b01,
           write = 2'b10,
           done  = 2'b11;

reg [1:0] state, next_state;
reg [7:0] mem [0:255];       // 256 locations, 8 bits each
reg [7:0] data_out;
reg output_en;               // Enables SRAM data output, controls whether SRAM drives data onto data bus

assign data = output_en ? data_out : 8'hzz; //when output_en = 0, high impedance as SRAM disconnects itself from data bus


//State register (Sequential logic)
always @(posedge clk or negedge rst_n)
begin
    if (!rst_n)
        state <= idle;
    else
        state <= next_state;
end


//Next state logic (Combinational logic)
always @(*)
begin
    next_state = idle;

    case (state)

        idle: begin
            if (cs && we)
                next_state = write;
            else if (cs && !we && oe)
                next_state = read;
        end

        read:  next_state = done;
        write: next_state = done;
        done:  next_state = idle;

        default: next_state = idle;

    endcase
end


//Output logic (Sequential logic)
always @(posedge clk or negedge rst_n)
begin
    if (!rst_n) begin
        data_out  <= 0;
        output_en <= 0;
        ready     <= 0;
    end

    else begin
        case (state)

            idle: begin
                output_en <= 0;
                ready <= 0;
            end

            write: begin
                mem[addr] <= data;
                output_en <= 0;
                ready <= 0;
            end

            read: begin
                data_out <= mem[addr];
                output_en <= 1'b1;
                ready <= 0;
            end

            done: begin
                ready <= 1'b1;
            end

            default: begin
                output_en <= 0;
                ready <= 0;
            end

        endcase
    end
end

endmodule
