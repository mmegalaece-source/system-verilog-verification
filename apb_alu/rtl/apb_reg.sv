module apb_master #(parameter DW=32
                   )(input wire clk,
                     input wire presetn,
                     input wire psel,
                     input wire pena,
                     input wire pwrite,
                     input wire [7:0]paddr,
                     input wire [31:0]pwdata,
                     
                     output reg[31:0]prdata,
                     output wire pready,
                     output reg pslverr,
                     
                     //csr output signal
                     output reg [DW-1:0] op_a,
                     output reg [DW-1:0] op_b,
                     output reg [3:0] opcode,
                     output reg start_pulse,
                   
                     //status and result inputs
                     
                     input wire busy,
                     input wire done,
                     input wire err_illegal_op,
                     input wire [DW-1:0] result,
                     input wire [3:0] flags
                    );
  localparam [7:0]A_CTRL=8'h00;
  localparam [7:0]A_STATUS=8'h04;
  localparam [7:0]A_OPA=8'h08;
  localparam [7:0]A_OPB=8'h0C;
  localparam [7:0]A_OPCODE=8'h10;
  localparam [7:0]A_RESULT=8'h14;
  localparam [7:0]A_FLAGS=8'h18;
  
  wire apb_access;
  
  assign pready =1'b1;
  assign apb_access = psel && pena;
  
  //address validation
  
 always @(*) begin
    pslverr = 1'b0;
    if (apb_access) begin
        case (paddr)
            A_CTRL,
            A_STATUS,
            A_OPA,
            A_OPB,
            A_OPCODE,
            A_RESULT,
            A_FLAGS: pslverr = 1'b0;
            default: pslverr = 1'b1;
       endcase
    end
  end
        
  
  //APB read logic
  
  always@(*)begin
    prdata=32'h00000000;
    
    if(apb_access && !pwrite && !pslverr)begin
      case (paddr)
        
          A_CTRL:begin
            prdata=32'h00000000;
          end
        
        A_STATUS:begin
          prdata[0]=busy;
          prdata[1]=done;
          prdata[2]=err_illegal_op;
        end
        
        A_OPA: prdata=op_a;
        A_OPB: prdata = op_b;
        A_OPCODE: prdata={28'h0,opcode};
        A_RESULT: prdata=result;
        A_FLAGS: prdata={28'h0,flags};
        default:
          prdata=32'h00000000;
      endcase
    end
  end
  
  //APB write logic
        
        always@(posedge clk or negedge presetn)begin
          if(!presetn)begin
            op_a <= {DW{1'b0}};
            op_b <= {DW{1'b0}};
            opcode <= 4'b0000;
            start_pulse <= 1'b0;
      
          end
          else begin
            start_pulse <= 1'b0;
            
            if(apb_access && pwrite && pready && !pslverr)begin
              case(paddr)
                
                A_CTRL: begin
                  if(pwdata[0])
                    start_pulse <= 1'b1;
                end
                
                A_OPA: begin
                  op_a <=pwdata[DW-1:0];
                end
                
                A_OPB: begin
                  op_b <= pwdata[DW-1:0];
                end
                
                A_OPCODE: begin
                  opcode <= pwdata[3:0];
                end
                
                default:begin
                end
              endcase
            end
          end
        end
            
endmodule
        
                     
