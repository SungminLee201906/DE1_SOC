QRUN   := qrun.exe
OUTDIR := C:\temp\qrun_fifo
TEST   ?= fifo_base_test
SEED   ?= 1

RTL := ../RTL/synchronizer.sv ../RTL/write_pointer.sv ../RTL/read_pointer.sv \
       ../RTL/asynch_FIFO_mem.sv ../RTL/async_FIFO.sv
TB  := wr_if.sv rd_if.sv fifo_pkg.sv tb_top.sv

COMMON := -uvm -uvmhome uvm-1.2 -timescale 1ns/1ps +incdir+. $(RTL) $(TB) \
          -top tb_top -outdir '$(OUTDIR)' \
          +UVM_TESTNAME=$(TEST) -sv_seed $(SEED) +UVM_NO_RELNOTES

.PHONY: sim gui clean

sim:
	$(QRUN) $(COMMON)

gui:
	$(QRUN) $(COMMON) -gui -voptargs=+acc -onfinish stop \
	  -do "add wave -r /tb_top/dut/*; run -all"

clean:
	rm -rf qrun.log qrun.out
