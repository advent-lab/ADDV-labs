# Default UVM test, simulator, and verbosity can be overridden on the make command.
UVM_VERBOSITY = UVM_MEDIUM
TEST = serialalu_test
VERILATOR ?= verilator
IVERILOG ?= iverilog
VVP ?= vvp
GTKWAVE ?= gtkwave
SURFER ?= surfer
IVERILOG_OUT = serialalu_iverilog
WAVE_FILE = waves.vcd
TB_TOP = serialalu_tb_top
UVM_HOME = ./../UVM
UVM_PKG ?= $(UVM_HOME)/uvm_pkg_all_v2020_3_1_nodpi.svh


.PHONY: iverilog gtkwave surfer verilator verilator_cov
VCS =	$(VCS_HOME)/bin/vcs -full64 -sverilog -timescale=1ns/1ns \
	-ntb_opts uvm -debug_access+all -kdb -lca \
	-cm line+cond+fsm+branch+tgl -l comp.log 

SIMV = ./simv +UVM_VERBOSITY=$(UVM_VERBOSITY) \
	+UVM_TESTNAME=$(TEST) +UVM_TR_RECORD +UVM_LOG_RECORD \
	+verbose=1 +ntb_random_seed=244 -l vcs.log -cm line+cond+fsm+branch+tgl

# Compile with VCS.
comp:
	$(VCS) +incdir+. serialalu_tb_top.sv

# Run an already compiled VCS simulation.
run:
	$(SIMV)

# Open coverage or waveform databases in Verdi after simulation.
cov:
	$(VERDI_HOME)/bin/verdi -cov -covdir simv.vdb

verdi: comp run
	$(VERDI_HOME)/bin/verdi -dbdir ./simv.daidir -nologo

waves_verdi: comp run
	$(VERDI_HOME)/bin/verdi -dbdir ./simv.daidir -ssf novas.fsdb -nologo

gui:
	$(SIMV) -gui=verdi

# Compile and run the testbench with Verilator's binary backend.
verilator:
	${VERILATOR} -Wno-fatal -Wno-WIDTHEXPAND -Wno-WIDTHTRUNC --assert --coverage-user --sv -j 4 +incdir+${UVM_HOME} +define+UVM_NO_DPI +incdir+. \
	${UVM_PKG} ${TB_TOP}.sv --top-module ${TB_TOP} --binary --trace
	./obj_dir/V${TB_TOP} +UVM_TESTNAME=$(TEST) +UVM_VERBOSITY=$(UVM_VERBOSITY)

verilator_cov: verilator
	verilator_coverage --report hierarchy coverage.dat > cov.report.tmp && mv cov.report.tmp cov.report

# Run a standalone RTL smoke test; Icarus does not support UVM.
iverilog:
	$(IVERILOG) -g2012 -s serialalu_iverilog_tb -o $(IVERILOG_OUT) \
		serialalu.sv serialalu_iverilog_tb.v
	$(VVP) $(IVERILOG_OUT)

# Re-run the Icarus smoke test, then open its VCD waveform.
gtkwave: 
	$(GTKWAVE) $(WAVE_FILE)

surfer: 
	$(SURFER) $(WAVE_FILE)

clean:
	rm -rf *.vdb csrc DVEfiles *.vpd *.fsdb simv simv.daidir ucli.key vc_hdrs.h *.log verdiLog $(IVERILOG_OUT) obj_dir ${WAVE_FILE}
