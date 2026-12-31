module host_register_interface_Brtl
  (input  clk,
   input  reset_n,
   input  [3:0] reg_addr,
   input  reg_rd_en,
   input  reg_wr_en,
   input  [31:0] reg_wr_data,
   output [31:0] reg_rd_data,
   output reg_ready,
   input  fifo_empty,
   output fifo_rd_en,
   input  [47:0] fifo_data_out,
   input  fifo_data_valid);
  (* src="rtl/host_register_interface.vhd:36.12" *) wire [47:0] holding_reg;
  (* src="rtl/host_register_interface.vhd:39.12" *) wire record_valid;
  (* src="rtl/host_register_interface.vhd:43.12" *) wire fetch_pending;
  (* src="rtl/host_register_interface.vhd:51.23" *) wire n172;
  (* src="rtl/host_register_interface.vhd:52.24" *) wire n173;
  (* src="rtl/host_register_interface.vhd:51.29" *) wire n174;
  (* src="rtl/host_register_interface.vhd:53.21" *) wire n175;
  (* src="rtl/host_register_interface.vhd:52.30" *) wire n176;
  (* src="rtl/host_register_interface.vhd:50.23" *) wire n177;
  (* src="rtl/host_register_interface.vhd:64.24" *) wire n182;
  (* src="rtl/host_register_interface.vhd:74.21" *) wire n187;
  (* src="rtl/host_register_interface.vhd:81.36" *) wire n188;
  (* src="rtl/host_register_interface.vhd:81.57" *) wire n189;
  (* src="rtl/host_register_interface.vhd:81.42" *) wire n190;
  (* src="rtl/host_register_interface.vhd:81.17" *) wire n192;
  (* src="rtl/host_register_interface.vhd:72.17" *) wire n193;
  (* src="rtl/host_register_interface.vhd:72.17" *) wire [47:0] n194;
  (* src="rtl/host_register_interface.vhd:72.17" *) wire n195;
  (* src="rtl/host_register_interface.vhd:72.17" *) wire n196;
  (* src="rtl/host_register_interface.vhd:72.17" *) wire n197;
  (* src="rtl/host_register_interface.vhd:87.30" *) wire n198;
  (* src="rtl/host_register_interface.vhd:87.36" *) wire n199;
  (* src="rtl/host_register_interface.vhd:89.29" *) wire n201;
  (* src="rtl/host_register_interface.vhd:88.36" *) wire n202;
  (* src="rtl/host_register_interface.vhd:90.31" *) wire n203;
  (* src="rtl/host_register_interface.vhd:89.44" *) wire n204;
  (* src="rtl/host_register_interface.vhd:90.41" *) wire n205;
  (* src="rtl/host_register_interface.vhd:87.17" *) wire n207;
  (* src="rtl/host_register_interface.vhd:64.13" *) wire [47:0] n209;
  (* src="rtl/host_register_interface.vhd:64.13" *) wire n211;
  (* src="rtl/host_register_interface.vhd:64.13" *) wire n213;
  (* src="rtl/host_register_interface.vhd:114.17" *) wire n221;
  (* src="rtl/host_register_interface.vhd:118.47" *) wire [31:0] n222;
  (* src="rtl/host_register_interface.vhd:117.17" *) wire n224;
  (* src="rtl/host_register_interface.vhd:121.60" *) wire [15:0] n225;
  (* src="rtl/host_register_interface.vhd:120.17" *) wire n227;
  (* src="rtl/host_register_interface.vhd:112.13" *) wire [2:0] n228;
  (* src="rtl/host_register_interface.vhd:118.47" *) wire n229;
  (* src="rtl/host_register_interface.vhd:121.60" *) wire n230;
  (* src="rtl/host_register_interface.vhd:112.13" *) reg n232;
  (* src="rtl/host_register_interface.vhd:118.47" *) wire [14:0] n233;
  (* src="rtl/host_register_interface.vhd:121.60" *) wire [14:0] n234;
  (* src="rtl/host_register_interface.vhd:112.13" *) reg [14:0] n237;
  (* src="rtl/host_register_interface.vhd:118.47" *) wire [15:0] n238;
  (* src="rtl/host_register_interface.vhd:112.13" *) reg [15:0] n241;
  (* src="rtl/host_register_interface.vhd:110.9" *) wire [31:0] n242;
  (* src="rtl/host_register_interface.vhd:110.9" *) wire [31:0] n244;
  (* src="rtl/host_register_interface.vhd:144.37" *) wire n248;
  (* src="rtl/host_register_interface.vhd:144.23" *) wire n249;
  (* src="rtl/host_register_interface.vhd:145.17" *) wire n250;
  (* src="rtl/host_register_interface.vhd:145.23" *) wire n251;
  (* src="rtl/host_register_interface.vhd:144.44" *) wire n252;
  (* src="rtl/host_register_interface.vhd:143.22" *) wire n253;
  (* src="rtl/host_register_interface.vhd:62.9" *) reg [47:0] n255;
  (* src="rtl/host_register_interface.vhd:62.9" *) reg n256;
  (* src="rtl/host_register_interface.vhd:62.9" *) reg n257;
  assign reg_rd_data = n244; //(module output)
  assign reg_ready = n253; //(module output)
  assign fifo_rd_en = n177; //(module output)
  /*# rtl/host_register_interface.vhd:36:12 */
  assign holding_reg = n255; // (signal)
  /*# rtl/host_register_interface.vhd:39:12 */
  assign record_valid = n256; // (signal)
  /*# rtl/host_register_interface.vhd:43:12 */
  assign fetch_pending = n257; // (signal)
  /*# rtl/host_register_interface.vhd:51:23 */
  assign n172 = ~(* src="rtl/host_register_interface.vhd:51.23" *) record_valid;
  /*# rtl/host_register_interface.vhd:52:24 */
  assign n173 = ~(* src="rtl/host_register_interface.vhd:52.24" *) fetch_pending;
  /*# rtl/host_register_interface.vhd:51:29 */
  assign n174 = n173 & (* src="rtl/host_register_interface.vhd:51.29" *) n172;
  /*# rtl/host_register_interface.vhd:53:21 */
  assign n175 = ~(* src="rtl/host_register_interface.vhd:53.21" *) fifo_empty;
  /*# rtl/host_register_interface.vhd:52:30 */
  assign n176 = n175 & (* src="rtl/host_register_interface.vhd:52.30" *) n174;
  /*# rtl/host_register_interface.vhd:50:23 */
  assign n177 = n176 ? (* src="rtl/host_register_interface.vhd:50.23" *) 1'b1 : 1'b0;
  /*# rtl/host_register_interface.vhd:64:24 */
  assign n182 = ~(* src="rtl/host_register_interface.vhd:64.24" *) reset_n;
  /*# rtl/host_register_interface.vhd:74:21 */
  assign n187 = fifo_data_valid ? (* src="rtl/host_register_interface.vhd:74.21" *) 1'b0 : fetch_pending;
  /*# rtl/host_register_interface.vhd:81:36 */
  assign n188 = ~(* src="rtl/host_register_interface.vhd:81.36" *) record_valid;
  /*# rtl/host_register_interface.vhd:81:57 */
  assign n189 = ~(* src="rtl/host_register_interface.vhd:81.57" *) fifo_empty;
  /*# rtl/host_register_interface.vhd:81:42 */
  assign n190 = n189 & (* src="rtl/host_register_interface.vhd:81.42" *) n188;
  /*# rtl/host_register_interface.vhd:81:17 */
  assign n192 = n190 ? (* src="rtl/host_register_interface.vhd:81.17" *) 1'b1 : fetch_pending;
  /*# rtl/host_register_interface.vhd:72:17 */
  assign n193 = fifo_data_valid & (* src="rtl/host_register_interface.vhd:72.17" *) fetch_pending;
  /*# rtl/host_register_interface.vhd:72:17 */
  assign n194 = n193 ? (* src="rtl/host_register_interface.vhd:72.17" *) fifo_data_out : holding_reg;
  /*# rtl/host_register_interface.vhd:72:17 */
  assign n195 = fifo_data_valid & (* src="rtl/host_register_interface.vhd:72.17" *) fetch_pending;
  /*# rtl/host_register_interface.vhd:72:17 */
  assign n196 = n195 ? (* src="rtl/host_register_interface.vhd:72.17" *) 1'b1 : record_valid;
  /*# rtl/host_register_interface.vhd:72:17 */
  assign n197 = fetch_pending ? (* src="rtl/host_register_interface.vhd:72.17" *) n187 : n192;
  /*# rtl/host_register_interface.vhd:87:30 */
  assign n198 = ~(* src="rtl/host_register_interface.vhd:87.30" *) reg_rd_en;
  /*# rtl/host_register_interface.vhd:87:36 */
  assign n199 = reg_wr_en & (* src="rtl/host_register_interface.vhd:87.36" *) n198;
  /*# rtl/host_register_interface.vhd:89:29 */
  assign n201 = reg_addr == (* src="rtl/host_register_interface.vhd:89.29" *) 4'b1100;
  /*# rtl/host_register_interface.vhd:88:36 */
  assign n202 = n201 & (* src="rtl/host_register_interface.vhd:88.36" *) n199;
  /*# rtl/host_register_interface.vhd:90:31 */
  assign n203 = reg_wr_data[0]; // extract
  /*# rtl/host_register_interface.vhd:89:44 */
  assign n204 = n203 & (* src="rtl/host_register_interface.vhd:89.44" *) n202;
  /*# rtl/host_register_interface.vhd:90:41 */
  assign n205 = record_valid & (* src="rtl/host_register_interface.vhd:90.41" *) n204;
  /*# rtl/host_register_interface.vhd:87:17 */
  assign n207 = n205 ? (* src="rtl/host_register_interface.vhd:87.17" *) 1'b0 : n196;
  /*# rtl/host_register_interface.vhd:64:13 */
  assign n209 = n182 ? (* src="rtl/host_register_interface.vhd:64.13" *) 48'b000000000000000000000000000000000000000000000000 : n194;
  /*# rtl/host_register_interface.vhd:64:13 */
  assign n211 = n182 ? (* src="rtl/host_register_interface.vhd:64.13" *) 1'b0 : n207;
  /*# rtl/host_register_interface.vhd:64:13 */
  assign n213 = n182 ? (* src="rtl/host_register_interface.vhd:64.13" *) 1'b0 : n197;
  /*# rtl/host_register_interface.vhd:114:17 */
  assign n221 = reg_addr == (* src="rtl/host_register_interface.vhd:114.17" *) 4'b0000;
  /*# rtl/host_register_interface.vhd:118:47 */
  assign n222 = holding_reg[31:0]; // extract
  /*# rtl/host_register_interface.vhd:117:17 */
  assign n224 = reg_addr == (* src="rtl/host_register_interface.vhd:117.17" *) 4'b0100;
  /*# rtl/host_register_interface.vhd:121:60 */
  assign n225 = holding_reg[47:32]; // extract
  /*# rtl/host_register_interface.vhd:120:17 */
  assign n227 = reg_addr == (* src="rtl/host_register_interface.vhd:120.17" *) 4'b1000;
  /*# rtl/host_register_interface.vhd:112:13 */
  assign n228 = {n227, n224, n221};
  /*# rtl/host_register_interface.vhd:118:47 */
  assign n229 = n222[0]; // extract
  /*# rtl/host_register_interface.vhd:121:60 */
  assign n230 = n225[0]; // extract
  /*# rtl/host_register_interface.vhd:112:13 */
  (* src="rtl/host_register_interface.vhd:112.13" *) always @*
    case (n228)
      3'b100: n232 = n230;
      3'b010: n232 = n229;
      3'b001: n232 = record_valid;
      default: n232 = 1'b0;
    endcase
  /*# rtl/host_register_interface.vhd:118:47 */
  assign n233 = n222[15:1]; // extract
  /*# rtl/host_register_interface.vhd:121:60 */
  assign n234 = n225[15:1]; // extract
  /*# rtl/host_register_interface.vhd:112:13 */
  (* src="rtl/host_register_interface.vhd:112.13" *) always @*
    case (n228)
      3'b100: n237 = n234;
      3'b010: n237 = n233;
      3'b001: n237 = 15'b000000000000000;
      default: n237 = 15'b000000000000000;
    endcase
  /*# rtl/host_register_interface.vhd:118:47 */
  assign n238 = n222[31:16]; // extract
  /*# rtl/host_register_interface.vhd:112:13 */
  (* src="rtl/host_register_interface.vhd:112.13" *) always @*
    case (n228)
      3'b100: n241 = 16'b0000000000000000;
      3'b010: n241 = n238;
      3'b001: n241 = 16'b0000000000000000;
      default: n241 = 16'b0000000000000000;
    endcase
  /*# rtl/host_register_interface.vhd:110:9 */
  assign n242 = {n241, n237, n232};
  /*# rtl/host_register_interface.vhd:110:9 */
  assign n244 = record_valid ? (* src="rtl/host_register_interface.vhd:110.9" *) n242 : 32'b00000000000000000000000000000000;
  /*# rtl/host_register_interface.vhd:144:37 */
  assign n248 = ~(* src="rtl/host_register_interface.vhd:144.37" *) reg_wr_en;
  /*# rtl/host_register_interface.vhd:144:23 */
  assign n249 = n248 & (* src="rtl/host_register_interface.vhd:144.23" *) reg_rd_en;
  /*# rtl/host_register_interface.vhd:145:17 */
  assign n250 = ~(* src="rtl/host_register_interface.vhd:145.17" *) reg_rd_en;
  /*# rtl/host_register_interface.vhd:145:23 */
  assign n251 = reg_wr_en & (* src="rtl/host_register_interface.vhd:145.23" *) n250;
  /*# rtl/host_register_interface.vhd:144:44 */
  assign n252 = n249 | (* src="rtl/host_register_interface.vhd:144.44" *) n251;
  /*# rtl/host_register_interface.vhd:143:22 */
  assign n253 = n252 ? (* src="rtl/host_register_interface.vhd:143.22" *) 1'b1 : 1'b0;
  /*# rtl/host_register_interface.vhd:62:9 */
  (* src="rtl/host_register_interface.vhd:62.9" *) always @(posedge clk)
    n255 <= n209;
  /*# rtl/host_register_interface.vhd:62:9 */
  (* src="rtl/host_register_interface.vhd:62.9" *) always @(posedge clk)
    n256 <= n211;
  /*# rtl/host_register_interface.vhd:62:9 */
  (* src="rtl/host_register_interface.vhd:62.9" *) always @(posedge clk)
    n257 <= n213;
endmodule

module sync_fifo_Brtl
  (input  clk,
   input  reset_n,
   input  wr_en,
   input  [47:0] data_in,
   output full,
   input  rd_en,
   output [47:0] data_out,
   output empty,
   output data_valid);
  (* src="rtl/sync_fifo.vhd:31.12" *) reg [3:0] wr_ptr;
  (* src="rtl/sync_fifo.vhd:32.12" *) reg [3:0] rd_ptr;
  (* src="rtl/sync_fifo.vhd:34.12" *) reg [4:0] count;
  (* src="rtl/sync_fifo.vhd:36.12" *) reg [47:0] data_out_reg;
  (* src="rtl/sync_fifo.vhd:39.12" *) reg data_valid_reg;
  (* src="rtl/sync_fifo.vhd:43.34" *) wire [30:0] n70;
  (* src="rtl/sync_fifo.vhd:43.34" *) wire n72;
  (* src="rtl/sync_fifo.vhd:43.23" *) wire n73;
  (* src="rtl/sync_fifo.vhd:44.34" *) wire [30:0] n76;
  (* src="rtl/sync_fifo.vhd:44.34" *) wire n78;
  (* src="rtl/sync_fifo.vhd:44.23" *) wire n79;
  (* src="rtl/sync_fifo.vhd:55.24" *) wire n86;
  (* src="rtl/sync_fifo.vhd:69.42" *) wire [30:0] n87;
  (* src="rtl/sync_fifo.vhd:69.42" *) wire n89;
  (* src="rtl/sync_fifo.vhd:69.32" *) wire n90;
  (* src="rtl/sync_fifo.vhd:71.38" *) wire [3:0] n97;
  (* src="rtl/sync_fifo.vhd:69.17" *) wire [3:0] n99;
  (* src="rtl/sync_fifo.vhd:69.17" *) wire n102;
  (* src="rtl/sync_fifo.vhd:76.42" *) wire [30:0] n104;
  (* src="rtl/sync_fifo.vhd:76.42" *) wire n106;
  (* src="rtl/sync_fifo.vhd:76.32" *) wire n107;
  (* src="rtl/sync_fifo.vhd:78.38" *) wire [3:0] n114;
  (* src="rtl/sync_fifo.vhd:76.17" *) wire [3:0] n115;
  (* src="rtl/sync_fifo.vhd:76.17" *) wire [47:0] n116;
  (* src="rtl/sync_fifo.vhd:76.17" *) wire n119;
  (* src="rtl/sync_fifo.vhd:76.17" *) wire n123;
  (* src="rtl/sync_fifo.vhd:84.39" *) wire n125;
  (* src="rtl/sync_fifo.vhd:84.35" *) wire n126;
  (* src="rtl/sync_fifo.vhd:85.36" *) wire [4:0] n128;
  (* src="rtl/sync_fifo.vhd:87.41" *) wire n129;
  (* src="rtl/sync_fifo.vhd:87.37" *) wire n130;
  (* src="rtl/sync_fifo.vhd:88.36" *) wire [4:0] n132;
  (* src="rtl/sync_fifo.vhd:87.17" *) wire [4:0] n133;
  (* src="rtl/sync_fifo.vhd:84.17" *) wire [4:0] n134;
  (* src="rtl/sync_fifo.vhd:55.13" *) wire [3:0] n137;
  (* src="rtl/sync_fifo.vhd:55.13" *) wire [3:0] n139;
  (* src="rtl/sync_fifo.vhd:55.13" *) wire [4:0] n141;
  (* src="rtl/sync_fifo.vhd:55.13" *) wire [47:0] n143;
  (* src="rtl/sync_fifo.vhd:55.13" *) wire n145;
  (* src="rtl/sync_fifo.vhd:55.13" *) wire n157;
  (* src="rtl/sync_fifo.vhd:55.13" *) wire n158;
  (* src="rtl/sync_fifo.vhd:53.9" *) reg [3:0] n161;
  (* src="rtl/sync_fifo.vhd:53.9" *) reg [3:0] n162;
  (* src="rtl/sync_fifo.vhd:53.9" *) reg [4:0] n163;
  (* src="rtl/sync_fifo.vhd:53.9" *) reg [47:0] n164;
  (* src="rtl/sync_fifo.vhd:53.9" *) reg n165;
  (* src="rtl/sync_fifo.vhd:77.41" *) wire [47:0] n166; // mem_rd
  assign full = n73; //(module output)
  assign data_out = data_out_reg; //(module output)
  assign empty = n79; //(module output)
  assign data_valid = data_valid_reg; //(module output)
  /*# rtl/sync_fifo.vhd:31:12 */
  (* src="rtl/sync_fifo.vhd:31.12" *) always @*
    wr_ptr = n161; // (isignal)
  (* src="rtl/sync_fifo.vhd:31.12" *) initial
    wr_ptr = 4'b0000;
  /*# rtl/sync_fifo.vhd:32:12 */
  (* src="rtl/sync_fifo.vhd:32.12" *) always @*
    rd_ptr = n162; // (isignal)
  (* src="rtl/sync_fifo.vhd:32.12" *) initial
    rd_ptr = 4'b0000;
  /*# rtl/sync_fifo.vhd:34:12 */
  (* src="rtl/sync_fifo.vhd:34.12" *) always @*
    count = n163; // (isignal)
  (* src="rtl/sync_fifo.vhd:34.12" *) initial
    count = 5'b00000;
  /*# rtl/sync_fifo.vhd:36:12 */
  (* src="rtl/sync_fifo.vhd:36.12" *) always @*
    data_out_reg = n164; // (isignal)
  (* src="rtl/sync_fifo.vhd:36.12" *) initial
    data_out_reg = 48'b000000000000000000000000000000000000000000000000;
  /*# rtl/sync_fifo.vhd:39:12 */
  (* src="rtl/sync_fifo.vhd:39.12" *) always @*
    data_valid_reg = n165; // (isignal)
  (* src="rtl/sync_fifo.vhd:39.12" *) initial
    data_valid_reg = 1'b0;
  /*# rtl/sync_fifo.vhd:43:34 */
  assign n70 = {26'b0, count};  // uext
  /*# rtl/sync_fifo.vhd:43:34 */
  assign n72 = n70 == (* src="rtl/sync_fifo.vhd:43.34" *) 31'b0000000000000000000000000010000;
  /*# rtl/sync_fifo.vhd:43:23 */
  assign n73 = n72 ? (* src="rtl/sync_fifo.vhd:43.23" *) 1'b1 : 1'b0;
  /*# rtl/sync_fifo.vhd:44:34 */
  assign n76 = {26'b0, count};  // uext
  /*# rtl/sync_fifo.vhd:44:34 */
  assign n78 = n76 == (* src="rtl/sync_fifo.vhd:44.34" *) 31'b0000000000000000000000000000000;
  /*# rtl/sync_fifo.vhd:44:23 */
  assign n79 = n78 ? (* src="rtl/sync_fifo.vhd:44.23" *) 1'b1 : 1'b0;
  /*# rtl/sync_fifo.vhd:55:24 */
  assign n86 = ~(* src="rtl/sync_fifo.vhd:55.24" *) reset_n;
  /*# rtl/sync_fifo.vhd:69:42 */
  assign n87 = {26'b0, count};  // uext
  /*# rtl/sync_fifo.vhd:69:42 */
  assign n89 = $unsigned(n87) < (* src="rtl/sync_fifo.vhd:69.42" *) $unsigned(31'b0000000000000000000000000010000);
  /*# rtl/sync_fifo.vhd:69:32 */
  assign n90 = n89 & (* src="rtl/sync_fifo.vhd:69.32" *) wr_en;
  /*# rtl/sync_fifo.vhd:71:38 */
  assign n97 = wr_ptr + (* src="rtl/sync_fifo.vhd:71.38" *) 4'b0001;
  /*# rtl/sync_fifo.vhd:69:17 */
  assign n99 = n90 ? (* src="rtl/sync_fifo.vhd:69.17" *) n97 : wr_ptr;
  /*# rtl/sync_fifo.vhd:69:17 */
  assign n102 = n90 ? (* src="rtl/sync_fifo.vhd:69.17" *) 1'b1 : 1'b0;
  /*# rtl/sync_fifo.vhd:76:42 */
  assign n104 = {26'b0, count};  // uext
  /*# rtl/sync_fifo.vhd:76:42 */
  assign n106 = $unsigned(n104) > (* src="rtl/sync_fifo.vhd:76.42" *) $unsigned(31'b0000000000000000000000000000000);
  /*# rtl/sync_fifo.vhd:76:32 */
  assign n107 = n106 & (* src="rtl/sync_fifo.vhd:76.32" *) rd_en;
  /*# rtl/sync_fifo.vhd:78:38 */
  assign n114 = rd_ptr + (* src="rtl/sync_fifo.vhd:78.38" *) 4'b0001;
  /*# rtl/sync_fifo.vhd:76:17 */
  assign n115 = n107 ? (* src="rtl/sync_fifo.vhd:76.17" *) n114 : rd_ptr;
  /*# rtl/sync_fifo.vhd:76:17 */
  assign n116 = n107 ? (* src="rtl/sync_fifo.vhd:76.17" *) n166 : data_out_reg;
  /*# rtl/sync_fifo.vhd:76:17 */
  assign n119 = n107 ? (* src="rtl/sync_fifo.vhd:76.17" *) 1'b1 : 1'b0;
  /*# rtl/sync_fifo.vhd:76:17 */
  assign n123 = n107 ? (* src="rtl/sync_fifo.vhd:76.17" *) 1'b1 : 1'b0;
  /*# rtl/sync_fifo.vhd:84:39 */
  assign n125 = ~(* src="rtl/sync_fifo.vhd:84.39" *) n123;
  /*# rtl/sync_fifo.vhd:84:35 */
  assign n126 = n125 & (* src="rtl/sync_fifo.vhd:84.35" *) n102;
  /*# rtl/sync_fifo.vhd:85:36 */
  assign n128 = count + (* src="rtl/sync_fifo.vhd:85.36" *) 5'b00001;
  /*# rtl/sync_fifo.vhd:87:41 */
  assign n129 = ~(* src="rtl/sync_fifo.vhd:87.41" *) n102;
  /*# rtl/sync_fifo.vhd:87:37 */
  assign n130 = n129 & (* src="rtl/sync_fifo.vhd:87.37" *) n123;
  /*# rtl/sync_fifo.vhd:88:36 */
  assign n132 = count - (* src="rtl/sync_fifo.vhd:88.36" *) 5'b00001;
  /*# rtl/sync_fifo.vhd:87:17 */
  assign n133 = n130 ? (* src="rtl/sync_fifo.vhd:87.17" *) n132 : count;
  /*# rtl/sync_fifo.vhd:84:17 */
  assign n134 = n126 ? (* src="rtl/sync_fifo.vhd:84.17" *) n128 : n133;
  /*# rtl/sync_fifo.vhd:55:13 */
  assign n137 = n86 ? (* src="rtl/sync_fifo.vhd:55.13" *) 4'b0000 : n99;
  /*# rtl/sync_fifo.vhd:55:13 */
  assign n139 = n86 ? (* src="rtl/sync_fifo.vhd:55.13" *) 4'b0000 : n115;
  /*# rtl/sync_fifo.vhd:55:13 */
  assign n141 = n86 ? (* src="rtl/sync_fifo.vhd:55.13" *) 5'b00000 : n134;
  /*# rtl/sync_fifo.vhd:55:13 */
  assign n143 = n86 ? (* src="rtl/sync_fifo.vhd:55.13" *) 48'b000000000000000000000000000000000000000000000000 : n116;
  /*# rtl/sync_fifo.vhd:55:13 */
  assign n145 = n86 ? (* src="rtl/sync_fifo.vhd:55.13" *) 1'b0 : n119;
  /*# rtl/sync_fifo.vhd:55:13 */
  assign n157 = ~(* src="rtl/sync_fifo.vhd:55.13" *) n86;
  /*# rtl/sync_fifo.vhd:55:13 */
  assign n158 = n157 & (* src="rtl/sync_fifo.vhd:55.13" *) n90;
  /*# rtl/sync_fifo.vhd:53:9 */
  (* src="rtl/sync_fifo.vhd:53.9" *) always @(posedge clk)
    n161 <= n137;
  (* src="rtl/sync_fifo.vhd:53.9" *) initial
    n161 = 4'b0000;
  /*# rtl/sync_fifo.vhd:53:9 */
  (* src="rtl/sync_fifo.vhd:53.9" *) always @(posedge clk)
    n162 <= n139;
  (* src="rtl/sync_fifo.vhd:53.9" *) initial
    n162 = 4'b0000;
  /*# rtl/sync_fifo.vhd:53:9 */
  (* src="rtl/sync_fifo.vhd:53.9" *) always @(posedge clk)
    n163 <= n141;
  (* src="rtl/sync_fifo.vhd:53.9" *) initial
    n163 = 5'b00000;
  /*# rtl/sync_fifo.vhd:53:9 */
  (* src="rtl/sync_fifo.vhd:53.9" *) always @(posedge clk)
    n164 <= n143;
  (* src="rtl/sync_fifo.vhd:53.9" *) initial
    n164 = 48'b000000000000000000000000000000000000000000000000;
  /*# rtl/sync_fifo.vhd:53:9 */
  (* src="rtl/sync_fifo.vhd:53.9" *) always @(posedge clk)
    n165 <= n145;
  (* src="rtl/sync_fifo.vhd:53.9" *) initial
    n165 = 1'b0;
  /*# rtl/sync_fifo.vhd:77:41 */
  (* src="rtl/sync_fifo.vhd:77.41" *) reg [47:0] mem[15:0] ; // memory
  assign n166 = mem[rd_ptr];
  (* src="rtl/sync_fifo.vhd:70.25" *) always @(posedge clk)
    begin
      if (n158)
        mem[wr_ptr] = data_in;
    end
  /*# rtl/sync_fifo.vhd:77:41 */
  /*# rtl/sync_fifo.vhd:70:25 */
endmodule

module event_capture_Brtl
  (input  event_pulse,
   input  [31:0] timestamp,
   input  fifo_full,
   output fifo_wr_en,
   output [47:0] fifo_data,
   output lost_event);
  (* src="rtl/event_capture.vhd:29.28" *) wire [39:0] n54;
  (* src="rtl/event_capture.vhd:29.39" *) wire [47:0] n56;
  (* src="rtl/event_capture.vhd:33.35" *) wire n57;
  (* src="rtl/event_capture.vhd:33.31" *) wire n58;
  (* src="rtl/event_capture.vhd:36.31" *) wire n59;
  assign fifo_wr_en = n58; //(module output)
  assign fifo_data = n56; //(module output)
  assign lost_event = n59; //(module output)
  /*# rtl/event_capture.vhd:29:28 */
  assign n54 = {timestamp, 8'b00000001};
  /*# rtl/event_capture.vhd:29:39 */
  assign n56 = {n54, 8'b00000000};
  /*# rtl/event_capture.vhd:33:35 */
  assign n57 = ~(* src="rtl/event_capture.vhd:33.35" *) fifo_full;
  /*# rtl/event_capture.vhd:33:31 */
  assign n58 = event_pulse & (* src="rtl/event_capture.vhd:33.31" *) n57;
  /*# rtl/event_capture.vhd:36:31 */
  assign n59 = event_pulse & (* src="rtl/event_capture.vhd:36.31" *) fifo_full;
endmodule

module timestamp_counter_Brtl
  (input  clk,
   input  reset_n,
   output [31:0] timestamp);
  (* src="rtl/timestamp_counter.vhd:15.12" *) wire [31:0] count;
  (* src="rtl/timestamp_counter.vhd:22.24" *) wire n42;
  (* src="rtl/timestamp_counter.vhd:25.32" *) wire [31:0] n44;
  (* src="rtl/timestamp_counter.vhd:22.13" *) wire [31:0] n46;
  (* src="rtl/timestamp_counter.vhd:21.9" *) reg [31:0] n49;
  assign timestamp = count; //(module output)
  /*# rtl/timestamp_counter.vhd:15:12 */
  assign count = n49; // (signal)
  /*# rtl/timestamp_counter.vhd:22:24 */
  assign n42 = ~(* src="rtl/timestamp_counter.vhd:22.24" *) reset_n;
  /*# rtl/timestamp_counter.vhd:25:32 */
  assign n44 = count + (* src="rtl/timestamp_counter.vhd:25.32" *) 32'b00000000000000000000000000000001;
  /*# rtl/timestamp_counter.vhd:22:13 */
  assign n46 = n42 ? (* src="rtl/timestamp_counter.vhd:22.13" *) 32'b00000000000000000000000000000000 : n44;
  /*# rtl/timestamp_counter.vhd:21:9 */
  (* src="rtl/timestamp_counter.vhd:21.9" *) always @(posedge clk)
    n49 <= n46;
endmodule

module event_synchronizer_Brtl
  (input  clk,
   input  reset_n,
   input  event_in,
   output event_pulse);
  (* src="rtl/event_synchronizer.vhd:15.12" *) reg sync_ff1;
  (* src="rtl/event_synchronizer.vhd:16.12" *) reg sync_ff2;
  (* src="rtl/event_synchronizer.vhd:17.12" *) reg sync_ff2_d;
  (* src="rtl/event_synchronizer.vhd:24.24" *) wire n22;
  (* src="rtl/event_synchronizer.vhd:24.13" *) wire n24;
  (* src="rtl/event_synchronizer.vhd:24.13" *) wire n26;
  (* src="rtl/event_synchronizer.vhd:24.13" *) wire n28;
  (* src="rtl/event_synchronizer.vhd:36.33" *) wire n33;
  (* src="rtl/event_synchronizer.vhd:36.29" *) wire n34;
  (* src="rtl/event_synchronizer.vhd:23.9" *) reg n35;
  (* src="rtl/event_synchronizer.vhd:23.9" *) reg n36;
  (* src="rtl/event_synchronizer.vhd:23.9" *) reg n37;
  assign event_pulse = n34; //(module output)
  /*# rtl/event_synchronizer.vhd:15:12 */
  (* src="rtl/event_synchronizer.vhd:15.12" *) always @*
    sync_ff1 = n35; // (isignal)
  (* src="rtl/event_synchronizer.vhd:15.12" *) initial
    sync_ff1 = 1'b0;
  /*# rtl/event_synchronizer.vhd:16:12 */
  (* src="rtl/event_synchronizer.vhd:16.12" *) always @*
    sync_ff2 = n36; // (isignal)
  (* src="rtl/event_synchronizer.vhd:16.12" *) initial
    sync_ff2 = 1'b0;
  /*# rtl/event_synchronizer.vhd:17:12 */
  (* src="rtl/event_synchronizer.vhd:17.12" *) always @*
    sync_ff2_d = n37; // (isignal)
  (* src="rtl/event_synchronizer.vhd:17.12" *) initial
    sync_ff2_d = 1'b0;
  /*# rtl/event_synchronizer.vhd:24:24 */
  assign n22 = ~(* src="rtl/event_synchronizer.vhd:24.24" *) reset_n;
  /*# rtl/event_synchronizer.vhd:24:13 */
  assign n24 = n22 ? (* src="rtl/event_synchronizer.vhd:24.13" *) 1'b0 : event_in;
  /*# rtl/event_synchronizer.vhd:24:13 */
  assign n26 = n22 ? (* src="rtl/event_synchronizer.vhd:24.13" *) 1'b0 : sync_ff1;
  /*# rtl/event_synchronizer.vhd:24:13 */
  assign n28 = n22 ? (* src="rtl/event_synchronizer.vhd:24.13" *) 1'b0 : sync_ff2;
  /*# rtl/event_synchronizer.vhd:36:33 */
  assign n33 = ~(* src="rtl/event_synchronizer.vhd:36.33" *) sync_ff2_d;
  /*# rtl/event_synchronizer.vhd:36:29 */
  assign n34 = sync_ff2 & (* src="rtl/event_synchronizer.vhd:36.29" *) n33;
  /*# rtl/event_synchronizer.vhd:23:9 */
  (* src="rtl/event_synchronizer.vhd:23.9" *) always @(posedge clk)
    n35 <= n24;
  (* src="rtl/event_synchronizer.vhd:23.9" *) initial
    n35 = 1'b0;
  /*# rtl/event_synchronizer.vhd:23:9 */
  (* src="rtl/event_synchronizer.vhd:23.9" *) always @(posedge clk)
    n36 <= n26;
  (* src="rtl/event_synchronizer.vhd:23.9" *) initial
    n36 = 1'b0;
  /*# rtl/event_synchronizer.vhd:23:9 */
  (* src="rtl/event_synchronizer.vhd:23.9" *) always @(posedge clk)
    n37 <= n28;
  (* src="rtl/event_synchronizer.vhd:23.9" *) initial
    n37 = 1'b0;
endmodule

module fpga_event_acquisition_top
  (input  clk,
   input  reset_n,
   input  event_in,
   output lost_event,
   input  [3:0] reg_addr,
   input  reg_rd_en,
   input  reg_wr_en,
   input  [31:0] reg_wr_data,
   output [31:0] reg_rd_data,
   output reg_ready);
  (* src="rtl/fpga_event_acquisition_top.vhd:29.12" *) wire event_pulse;
  (* src="rtl/fpga_event_acquisition_top.vhd:30.12" *) wire [31:0] timestamp;
  (* src="rtl/fpga_event_acquisition_top.vhd:33.12" *) wire fifo_full;
  (* src="rtl/fpga_event_acquisition_top.vhd:34.12" *) wire fifo_wr_en;
  (* src="rtl/fpga_event_acquisition_top.vhd:35.12" *) wire [47:0] fifo_data;
  (* src="rtl/fpga_event_acquisition_top.vhd:38.12" *) wire fifo_empty;
  (* src="rtl/fpga_event_acquisition_top.vhd:39.12" *) wire fifo_rd_en;
  (* src="rtl/fpga_event_acquisition_top.vhd:40.12" *) wire [47:0] fifo_data_out;
  (* src="rtl/fpga_event_acquisition_top.vhd:41.12" *) wire fifo_data_valid;
  /*# rtl/fpga_event_acquisition_top.vhd:48:5 */
  (* src="rtl/fpga_event_acquisition_top.vhd:48.5" *) event_synchronizer_Brtl u_event_synchronizer (
    .clk(clk),
    .reset_n(reset_n),
    .event_in(event_in),
    .event_pulse(event_pulse));
  /*# rtl/fpga_event_acquisition_top.vhd:60:5 */
  (* src="rtl/fpga_event_acquisition_top.vhd:60.5" *) timestamp_counter_Brtl u_timestamp_counter (
    .clk(clk),
    .reset_n(reset_n),
    .timestamp(timestamp));
  /*# rtl/fpga_event_acquisition_top.vhd:71:5 */
  (* src="rtl/fpga_event_acquisition_top.vhd:71.5" *) event_capture_Brtl u_event_capture (
    .event_pulse(event_pulse),
    .timestamp(timestamp),
    .fifo_full(fifo_full),
    .fifo_wr_en(fifo_wr_en),
    .fifo_data(fifo_data),
    .lost_event(lost_event));
  /*# rtl/fpga_event_acquisition_top.vhd:85:5 */
  (* src="rtl/fpga_event_acquisition_top.vhd:85.5" *) sync_fifo_Brtl u_sync_fifo (
    .clk(clk),
    .reset_n(reset_n),
    .wr_en(fifo_wr_en),
    .data_in(fifo_data),
    .rd_en(fifo_rd_en),
    .full(fifo_full),
    .data_out(fifo_data_out),
    .empty(fifo_empty),
    .data_valid(fifo_data_valid));
  /*# rtl/fpga_event_acquisition_top.vhd:104:5 */
  (* src="rtl/fpga_event_acquisition_top.vhd:104.5" *) host_register_interface_Brtl u_host_register_interface (
    .clk(clk),
    .reset_n(reset_n),
    .reg_addr(reg_addr),
    .reg_rd_en(reg_rd_en),
    .reg_wr_en(reg_wr_en),
    .reg_wr_data(reg_wr_data),
    .fifo_empty(fifo_empty),
    .fifo_data_out(fifo_data_out),
    .fifo_data_valid(fifo_data_valid),
    .reg_rd_data(reg_rd_data),
    .reg_ready(reg_ready),
    .fifo_rd_en(fifo_rd_en));
endmodule

