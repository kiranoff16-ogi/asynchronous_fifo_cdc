
module async_fifo_tb;

parameter DATA_WIDTH = 8;
parameter ADDR_WIDTH = 3;
localparam DEPTH     = 1 << ADDR_WIDTH;

reg                   wclk, wrst_n, w_en;
reg  [DATA_WIDTH-1:0] data_in;
wire                  full;

reg                   rclk, rrst_n, r_en;
wire [DATA_WIDTH-1:0] data_out;
wire                  empty;

async_fifo #(
    .DATA_WIDTH(DATA_WIDTH),
    .ADDR_WIDTH(ADDR_WIDTH)
) dut (
    .wclk(wclk),
    .wrst_n(wrst_n),
    .w_en(w_en),
    .data_in(data_in),
    .full(full),
    .rclk(rclk),
    .rrst_n(rrst_n),
    .r_en(r_en),
    .data_out(data_out),
    .empty(empty)
);

// Asynchronous clocks: wclk = 10ns period, rclk = 14ns period
initial wclk = 0;
always #5 wclk = ~wclk;
initial begin
    if (ADDR_WIDTH < 2)
        $error("ADDR_WIDTH must be >= 2");
end
initial rclk = 0;
always #7 rclk = ~rclk;

integer i;

initial begin
    // 1. Reset both domains
    wrst_n  = 0;
    rrst_n  = 0;
    w_en    = 0;
    r_en    = 0;
    data_in = 0;
    #30;

    // Release reset cleanly
    wrst_n = 1;
    rrst_n = 1;
    #30;
    $display("After reset: empty=%b full=%b", empty, full);

    // 2. Write exact DEPTH (8) words to reach FULL
    w_en = 1;
    for (i = 1; i <= DEPTH; i = i + 1) begin
        data_in = i * 8'd10;
        #10;
    end
    w_en = 0;
    data_in = 0;

    // Wait for 2-FF Gray pointer sync into wclk domain
    #40;
    $display("After %0d writes: full=%b empty=%b", DEPTH, full, empty);

    // 3. Overflow attempt: try writing extra word when full is high
    w_en = 1;
    data_in = 8'hFF;
    #10;
    w_en = 0;
    data_in = 0;
    #20;

    // 4. Read exact DEPTH (8) words to reach EMPTY
    r_en = 1;
    for (i = 1; i <= DEPTH; i = i + 1) begin
        #1;
        $display("Read #%0d -> data_out=%0d (expected %0d)", i, data_out, i * 10);
    end
    r_en = 0;

    // Wait for 2-FF Gray pointer sync into rclk domain
    #50;
    $display("After %0d reads: empty=%b full=%b", DEPTH, empty, full);

    // 5. Underflow attempt: try reading extra word when empty is high
    r_en = 1;
    #28;
    r_en = 0;
    #20;

    // 6. Simultaneous write and read across different clock frequencies
    w_en = 1; r_en = 1;
    data_in = 8'd11; #10;
    data_in = 8'd22; #10;
    data_in = 8'd33; #10;
    data_in = 8'd44; #10;
    data_in = 8'd55; #10;
    data_in = 8'd66; #10;
    w_en = 0;
    data_in = 0;

    // Drain remaining words
    #90;
    r_en = 0;
    #50;

    $display("Simulation finished at t=%0t", $time);
    $stop;
end

endmodule