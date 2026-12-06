VERILATOR ?= verilator
# Set this to an installed constraint solver for the randomization target.
VERILATOR_SOLVER ?= z3 --in
BUILD_DIR = build

RANDOMIZATION_BINARY = $(BUILD_DIR)/randomization/Vrandomization_examples
ASSERTION_BINARY = $(BUILD_DIR)/assertions/Vassertion_examples
COVERAGE_BINARY = $(BUILD_DIR)/coverage/Vcoverage_examples

.PHONY: all compile randomization assertions coverage clean

all: compile assertions coverage randomization

compile: $(RANDOMIZATION_BINARY) $(ASSERTION_BINARY) $(COVERAGE_BINARY)

$(RANDOMIZATION_BINARY): randomization_examples.sv
	mkdir -p $(BUILD_DIR)/randomization
	$(VERILATOR) --binary --timing --sv --Mdir $(BUILD_DIR)/randomization \
		--top-module randomization_examples $<

$(ASSERTION_BINARY): assertion_examples.sv
	mkdir -p $(BUILD_DIR)/assertions
	$(VERILATOR) --binary --timing --assert --sv --Mdir $(BUILD_DIR)/assertions \
		--top-module assertion_examples $<

$(COVERAGE_BINARY): coverage_examples.sv
	mkdir -p $(BUILD_DIR)/coverage
	$(VERILATOR) --binary --timing --coverage-user --sv --Mdir $(BUILD_DIR)/coverage \
		--top-module coverage_examples $<

verilator_cov: 
	verilator_coverage --report hierarchy ${BUILD_DIR}/coverage/coverage.dat > ${BUILD_DIR}/coverage/cov.report.tmp && mv ${BUILD_DIR}/coverage/cov.report.tmp ${BUILD_DIR}/coverage/cov.report

randomization: $(RANDOMIZATION_BINARY)
	cd $(BUILD_DIR)/randomization && VERILATOR_SOLVER="$(VERILATOR_SOLVER)" ./Vrandomization_examples

assertions: $(ASSERTION_BINARY)
	./$(ASSERTION_BINARY)

coverage: $(COVERAGE_BINARY)
	cd $(BUILD_DIR)/coverage && ./Vcoverage_examples

clean:
	rm -rf build
