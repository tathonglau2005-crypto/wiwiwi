
`default_nettype none

module tt_um_vga_tathonglau2005-crypto_wiwiwi(
    input wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input wire ena,
    input wire clk,
    input wire rst_n
);

    wire hsync, vsync, video_active;
    wire [9:0] pix_x, pix_y;
    wire [1:0] R, G, B;

    assign uo_out = {
        hsync, B[0], G[0], R[0],
        vsync, B[1], G[1], R[1]
    };

    assign uio_out = 8'b0;
    assign uio_oe = 8'b0;

    wire _unused = &{ui_in, uio_in, ena};

    hvsync_generator hvsync_gen(
        .clk(clk),
        .reset(~rst_n),
        .hsync(hsync),
        .vsync(vsync),
        .display_on(video_active),
        .hpos(pix_x),
        .vpos(pix_y)
    );

    // ---------- Sprite positions ----------

    reg [9:0] x0, x1, x2, x3, x4;
    reg [9:0] y0, y1, y2, y3, y4;

    // 1 = right/down, 0 = left/up
    reg dx0, dx1, dx2, dx3, dx4;
    reg dy0, dy1, dy2, dy3, dy4;

    localparam SIZE = 64;
    localparam MAX_X = 640 - SIZE;
    localparam MAX_Y = 480 - SIZE;

    // ---------- Thresh sprite ----------

    function sprite_pixel;
        input [9:0] px, py;
        input [9:0] sx, sy;

        reg [9:0] rx, ry;
        reg [7:0] row_bits;

        begin
            rx = px - sx;
            ry = py - sy;

            case (ry[5:3])
                0: row_bits = 8'b00111100;
                1: row_bits = 8'b01111110;
                2: row_bits = 8'b11100111;
                3: row_bits = 8'b11011011;
                4: row_bits = 8'b11000011;
                5: row_bits = 8'b01111110;
                6: row_bits = 8'b00111100;
                7: row_bits = 8'b01100110;
                default: row_bits = 8'b00000000;
            endcase

            sprite_pixel =
                (rx < SIZE) &&
                (ry < SIZE) &&
                row_bits[7 - rx[5:3]];
        end
    endfunction

    wire p0 = sprite_pixel(pix_x, pix_y, x0, y0);
    wire p1 = sprite_pixel(pix_x, pix_y, x1, y1);
    wire p2 = sprite_pixel(pix_x, pix_y, x2, y2);
    wire p3 = sprite_pixel(pix_x, pix_y, x3, y3);
    wire p4 = sprite_pixel(pix_x, pix_y, x4, y4);

    wire pixel_on = p0 | p1 | p2 | p3 | p4;

    // Green spectral colour
    assign R = 2'b00;
    assign G = video_active && pixel_on ? 2'b11 : 2'b00;
    assign B = video_active && pixel_on ? 2'b01 : 2'b00;

    // ---------- Animation ----------

    always @(posedge vsync or negedge rst_n) begin

        if (!rst_n) begin

            x0 <= 30;  y0 <= 30;
            x1 <= 180; y1 <= 100;
            x2 <= 350; y2 <= 200;
            x3 <= 500; y3 <= 350;
            x4 <= 250; y4 <= 400;

            dx0 <= 1; dy0 <= 1;
            dx1 <= 0; dy1 <= 1;
            dx2 <= 1; dy2 <= 0;
            dx3 <= 0; dy3 <= 0;
            dx4 <= 1; dy4 <= 0;

        end else begin

            // ---------- Thresh 1 ----------

            if (dx0 && x0 >= MAX_X - 7) begin
                x0 <= MAX_X;
                dx0 <= 0;
            end
            else if (!dx0 && x0 <= 7) begin
                x0 <= 0;
                dx0 <= 1;
            end
            else
                x0 <= dx0 ? x0 + 7 : x0 - 7;

            if (dy0 && y0 >= MAX_Y - 5) begin
                y0 <= MAX_Y;
                dy0 <= 0;
            end
            else if (!dy0 && y0 <= 5) begin
                y0 <= 0;
                dy0 <= 1;
            end
            else
                y0 <= dy0 ? y0 + 5 : y0 - 5;

            // ---------- Thresh 2 ----------

            if (dx1 && x1 >= MAX_X - 9) begin
                x1 <= MAX_X;
                dx1 <= 0;
            end
            else if (!dx1 && x1 <= 9) begin
                x1 <= 0;
                dx1 <= 1;
            end
            else
                x1 <= dx1 ? x1 + 9 : x1 - 9;

            if (dy1 && y1 >= MAX_Y - 6) begin
                y1 <= MAX_Y;
                dy1 <= 0;
            end
            else if (!dy1 && y1 <= 6) begin
                y1 <= 0;
                dy1 <= 1;
            end
            else
                y1 <= dy1 ? y1 + 6 : y1 - 6;

            // ---------- Thresh 3 ----------

            if (dx2 && x2 >= MAX_X - 11) begin
                x2 <= MAX_X;
                dx2 <= 0;
            end
            else if (!dx2 && x2 <= 11) begin
                x2 <= 0;
                dx2 <= 1;
            end
            else
                x2 <= dx2 ? x2 + 11 : x2 - 11;

            if (dy2 && y2 >= MAX_Y - 8) begin
                y2 <= MAX_Y;
                dy2 <= 0;
            end
            else if (!dy2 && y2 <= 8) begin
                y2 <= 0;
                dy2 <= 1;
            end
            else
                y2 <= dy2 ? y2 + 8 : y2 - 8;

            // ---------- Thresh 4 ----------

            if (dx3 && x3 >= MAX_X - 13) begin
                x3 <= MAX_X;
                dx3 <= 0;
            end
            else if (!dx3 && x3 <= 13) begin
                x3 <= 0;
                dx3 <= 1;
            end
            else
                x3 <= dx3 ? x3 + 13 : x3 - 13;

            if (dy3 && y3 >= MAX_Y - 9) begin
                y3 <= MAX_Y;
                dy3 <= 0;
            end
            else if (!dy3 && y3 <= 9) begin
                y3 <= 0;
                dy3 <= 1;
            end
            else
                y3 <= dy3 ? y3 + 9 : y3 - 9;

            // ---------- Thresh 5 ----------

            if (dx4 && x4 >= MAX_X - 15) begin
                x4 <= MAX_X;
                dx4 <= 0;
            end
            else if (!dx4 && x4 <= 15) begin
                x4 <= 0;
                dx4 <= 1;
            end
            else
                x4 <= dx4 ? x4 + 15 : x4 - 15;

            if (dy4 && y4 >= MAX_Y - 11) begin
                y4 <= MAX_Y;
                dy4 <= 0;
            end
            else if (!dy4 && y4 <= 11) begin
                y4 <= 0;
                dy4 <= 1;
            end
            else
                y4 <= dy4 ? y4 + 11 : y4 - 11;

        end
    end

endmodule
