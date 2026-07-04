`include "../RTL/de_skew2.v"
interface de_skewif;
	logic i_clock;
	logic [3:0]i_stream1;
	logic [3:0]i_stream2;
	logic [7:0]o_stream;
	logic o_aligned;
endinterface

class de_skew_txn;
	rand bit [3:0]i_stream1;
	rand bit [3:0]i_stream2;
	rand bit i_clock;
	bit [7:0] o_stream;
	bit o_aligned;
	function void display(string name);
		$display("[%s] i_stream1= %d,i_stream2= %d, o_stream=%d",name,i_stream1,i_stream2,o_stream);
	endfunction
endclass

class generator;
	mailbox gen2drv;

	function new(mailbox gen2drv);
		this.gen2drv = gen2drv;
	endfunction

	task run();
		de_skew_txn tr;
		repeat(10)
		begin
			tr = new;
			assert(tr.randomize());
			gen2drv.put(tr);
			tr.display("GEN");
		end
	endtask
endclass

class driver;
	virtual de_skewif vif;
	mailbox gen2drv;
	function new(virtual de_skewif vif,mailbox gen2drv);
		this.vif = vif;
		this.gen2drv = gen2drv;
	endfunction

	task run();
		de_skew_txn tr;
		forever
		begin
			gen2drv.get(tr);

			vif.i_stream1 = tr.i_stream1;
			vif.i_stream2 = tr.i_stream2;
			#10;
			tr.display("DRV");
		end
	endtask
endclass

class monitor;
	virtual de_skewif vif;
	mailbox mon2scb;
	function new(virtual de_skewif vif,mailbox mon2scb);
		this.vif = vif;
		this.mon2scb = mon2scb;
	endfunction

	task run();
		de_skew_txn tr;
		forever
		begin
			#10;
			tr = new;
			tr.i_clock = vif.i_clock;
			tr.i_stream1 = vif.i_stream1;
			tr.i_stream2 = vif.i_stream2;
			tr.o_stream = vif.o_stream;
			tr.o_aligned = vif.o_aligned;
			mon2scb.put(tr);
			tr.display("MON");
		end
	endtask
endclass

class environment;
	generator gen;
	driver drv;
	monitor mon;
	mailbox gen2drv;
	mailbox mon2scb;

	function new(virtual de_skewif vif);
		gen2drv = new();
		mon2scb = new();
		gen = new(gen2drv);
		drv = new(vif,gen2drv);
		mon = new(vif,mon2scb);
	endfunction
	task run();
		fork
			gen.run();
			drv.run();
			mon.run();
		join_none
	endtask
endclass

class test;
    environment env;
    function new(virtual de_skewif vif);
        env = new(vif);
    endfunction

    task run();
        env.run();
        #200;

        $finish;
    endtask
endclass

module de_skew_tb_sv();
de_skewif vif();

de_skew2 uut (vif.i_clock,vif.i_stream1,vif.i_stream2,vif.o_stream,vif.o_aligned);
test t;
initial begin
	t = new(vif);
	t.run();
end
endmodule


