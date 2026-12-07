module async_fifo #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 3   // Depth = 2^3 = 8
)(
    input  wire                  wclk,
    input  wire                  wrst_n,
    input  wire                  w_en,
    input  wire [DATA_WIDTH-1:0] data_in,
    output wire                  full,

    input  wire                  rclk,
    input  wire                  rrst_n,
    input  wire                  r_en,
    output reg  [DATA_WIDTH-1:0] data_out,
    output wire                  empty
);

localparam DEPTH = 1 << ADDR_WIDTH;

reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

reg [ADDR_WIDTH:0] b_wptr, g_wptr;
reg [ADDR_WIDTH:0] b_rptr, g_rptr;
reg [ADDR_WIDTH:0] g_rptr_s1, g_rptr_sync;
reg [ADDR_WIDTH:0] g_wptr_s1, g_wptr_sync;

wire [ADDR_WIDTH:0] b_wptr_next = b_wptr + (w_en && !full);
wire [ADDR_WIDTH:0] g_wptr_next = b_wptr_next ^ (b_wptr_next >> 1);

wire [ADDR_WIDTH:0] b_rptr_next = b_rptr + (r_en && !empty);
wire [ADDR_WIDTH:0] g_rptr_next = b_rptr_next ^ (b_rptr_next >> 1);

// Write clock domain
always @(posedge wclk or negedge wrst_n) begin
    if (!wrst_n) begin
        b_wptr <= 0;
        g_wptr <= 0;
    end else begin
        b_wptr <= b_wptr_next;
        g_wptr <= g_wptr_next;
        if (w_en && !full)
            mem[b_wptr[ADDR_WIDTH-1:0]] <= data_in;
    end
end

// 2-FF CDC synchronizer: read Gray pointer -> write clock domain
always @(posedge wclk or negedge wrst_n) begin
    if (!wrst_n) begin
        g_rptr_s1   <= 0;
        g_rptr_sync <= 0;
    end else begin
        g_rptr_s1   <= g_rptr;
        g_rptr_sync <= g_rptr_s1;
    end
end

assign full = (g_wptr == {~g_rptr_sync[ADDR_WIDTH:ADDR_WIDTH-1], g_rptr_sync[ADDR_WIDTH-2:0]});

// Read clock domain
always @(posedge rclk or negedge rrst_n) begin
    if (!rrst_n) begin
        b_rptr   <= 0;
        g_rptr   <= 0;
        data_out <= 0;
    end else begin
        b_rptr <= b_rptr_next;
        g_rptr <= g_rptr_next;
        if (r_en && !empty)
            data_out <= mem[b_rptr[ADDR_WIDTH-1:0]];
    end
end

// 2-FF CDC synchronizer: write Gray pointer -> read clock domain
always @(posedge rclk or negedge rrst_n) begin
    if (!rrst_n) begin
        g_wptr_s1   <= 0;
        g_wptr_sync <= 0;
    end else begin
        g_wptr_s1   <= g_wptr;
        g_wptr_sync <= g_wptr_s1;
    end
end

assign empty = (g_rptr == g_wptr_sync);

endmodule
