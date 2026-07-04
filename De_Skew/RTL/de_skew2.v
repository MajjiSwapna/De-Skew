////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// File name        : de_skew2.v                                                                                                  //
//                                                                                                                                //
// Port names       : Inputs : i_clock,i_stream1,i_stream2                                                                        //                                //                                                                                                                                //
//                    Outputs: o_stream,o_aligned                                                                                 //
//                                                                                                                                //
// Description      : Given two input streams stream1 and stream2,this code detects the hexadecimal value A and interprets        //
//                    which input stream has value A first and checks the other stream to detect value A within a clock skew      //                                //                    of 2. If detected then it concatenates the both input streams values keeping the first detected value at    //
//                    LSB and other at MSB and it concatenates each bit after detecting A value only.Those input streams are      //
//                    concatenated and given to o_stream which displays the 8 bit output.Whenever the concatenation starts        //
//                    from AA the o_aligned is changed from 0 to 1 showing a high value that the output is aligned.               //
//                                                                                                                                //
//                                                                                                                                //
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////


module de_skew2 (
    input i_clock,
    input [3:0] i_stream1,
    input [3:0] i_stream2,
    output reg [7:0] o_stream,
    output reg o_aligned
);
  reg c_loop = 1, d_loop = 1;  //to maintain a single loop for detecting A at second level of fsm
  reg
      c_loop_next = 1,
      d_loop_next = 1;  //to maintain a single loop for detecting A at third level of fsm
  reg [3:0] in1, in2, in11, in22;  // to store values of previous inputs in seq always block
  reg [2:0] state, next_state;
  reg [3:0]
      next_in1,
      next_in2,
      next_in11,
      next_in22;  //used in comb always block to store previous inputs
  parameter s_reset = 1, s_a1 = 2, s_a2 = 3, s_aa1 = 4, s_aa2 = 5, s_aa = 6;  //states in fsm
  always @(posedge i_clock) begin
    state <= next_state;
    in1 <= next_in1;
    in2 <= next_in2;
    in11 <= next_in11;
    in22 <= next_in22;
    next_in1 <= i_stream1;
    next_in2 <= i_stream2;
  end
  always @(*) begin
    case (state)
      s_reset: begin
        if (i_stream1 != 4'hA && i_stream2 != 4'hA) begin      //if A bit is not avaiable in any input stream
          next_state = s_reset;  //it will be in the same state
        end else if (i_stream1 == 4'hA) begin  //if stream1 has A
          next_state = s_a1;  //the next state will be s_a1
          next_in1   = i_stream1;      //Input A is stored in next_in1 as it will be used next in concatenation
        end else if (i_stream2 == 4'hA) begin      //if stream2 has A then it goes to s_a2 state and the input bit is stored in next_in2
          next_state = s_a2;
          next_in2   = i_stream2;
        end else if (i_stream1 == 4'hA && i_stream2 == 4'hA) begin   //if both streams have A then it directly goes to s_aa state
          next_state = s_aa;
          o_stream   = {i_stream1, i_stream2};  //output is concatenation of both inputs
          o_aligned  = 1'b1;  //o_aligned becomes 1 to align with inputs concatenation
        end
      end
      s_a1: begin
        if (c_loop == 1) begin       //this condition makes the detecting of value A only once for this state 
          if (i_stream2 == 4'hA) begin
            next_state = s_a1;
            o_stream = {
              i_stream2, in1
            };  //concatenates stream2 in MSB and stored input value in1 in LSB 
            next_in1 = i_stream1;  //the next input value of stream1 is stored in next_in1   
            o_aligned = 1'b1;
            c_loop = 1'b0;        //this condition makes sure that the detecting of A stops and it concatenates other inputs
          end else begin
            next_state = s_aa1;
            next_in11  = next_in1;  //now to store next_in1 ,store it in next_in11
            next_in1   = i_stream1;
          end
        end else begin            //when c is 0,it concatenates stored values of input1 stream in lsb and o_aligned is 1
          next_state = s_a1;
          next_in1   = i_stream1;
          o_stream   = {i_stream2, in1};
          o_aligned  = 1'b1;
        end
      end
      s_a2: begin
        if (d_loop == 1) begin        //if stream2 detects A then it comes to s_a2 state where d=1 loop runs to detect A
          if (i_stream1 == 4'hA) begin
            next_state = s_a2;
            o_stream = {
              i_stream1, in2
            };  //output concatenates stored value of stream2 in lsb and stream1 in msb
            next_in2 = i_stream2;  //the next input value to be stored in next_in2
            o_aligned = 1'b1;
            d_loop = 1'b0;
          end else begin
            next_state = s_aa2;
            next_in22  = next_in2;  //next_in2 will be stored in next_in22
            next_in2   = i_stream2;
          end
        end else begin
          next_state = s_a2;
          o_stream   = {i_stream1, in2};  //if d_loop = 0 then output will be the concatenation
          next_in2   = i_stream2;
          o_aligned  = 1'b1;
        end
      end
      s_aa1: begin
        if (c_loop_next == 1) begin  //to check value A only once,c_loop_next runs when it is high
          if (i_stream2 == 4'hA) begin
            next_state = s_aa1;
            o_aligned = 1'b1;
            next_in11 = next_in1;    //if A is detected every stored input is stored again in other variables
            next_in1 = i_stream1;
            o_stream = {
              i_stream2, in11
            };  //concatenation of stream2 and in11 which stored the first input A from stream1
            c_loop_next = 1'b0;
          end else begin
            next_state = s_aa1;
            next_in11  = next_in1;              //if A is not detected,it stores the previous values of input stream1
            next_in1 = i_stream1;
          end
        end else begin
          next_state = s_aa1;
          o_stream = {
            i_stream2, in11
          };  //c_loop_next goes low then o_stream is concatenated with stream2 in msb and in11 in lsb 
          next_in11 = next_in1;
          next_in1 = i_stream1;
          o_aligned = 1'b1;
        end
      end
      s_aa2: begin
        if (d_loop_next == 1) begin     //to check A in stream1 if stream2 detects A first and the loop runs only once when d_loop_next is high
          if (i_stream1 == 4'hA) begin  //if A is detected
            next_state = s_aa2;
            o_aligned = 1'b1;
            next_in22 = next_in2;
            next_in2 = i_stream2;
            o_stream = {
              i_stream1, in22
            };  //every input is stored for concatenation and outputs the 8 bit concatenation
            d_loop_next = 1'b0;
          end else begin
            next_state = s_aa2;
            next_in22  = next_in2;
            next_in2   = i_stream2;
          end
        end else begin
          next_state = s_aa2;
          o_stream = {
            i_stream1, in22
          };  //when d_loop_next is low it concatenates stream1 in msb and starting from previous inputs after A it concatenates in lsb 
          next_in22 = next_in2;
          next_in2 = i_stream2;
          o_aligned = 1'b1;
        end
      end
      s_aa: begin
        next_state = s_aa;  //if both streams exhibit A at the same time it moves to s_aa state
        o_stream   = {i_stream1, i_stream2};  //concatenates both streams
        o_aligned  = 1'b1;  //o_aligned becomes high
      end
      default: next_state = s_reset;  //default state is s_reset
    endcase
  end
endmodule




