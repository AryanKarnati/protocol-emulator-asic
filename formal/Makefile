# Formal proofs (SymbiYosys), the decoder check, and the mutant checks.
#
#   make -C formal all        everything below
#   make -C formal gen        the Verilog, including the debug netlists
#   make -C formal prove      all SymbiYosys proofs and covers
#   make -C formal decode     decoder: Cyclesim and Verilator enumeration, and its mutants
#   make -C formal mutants    the mutant checks except host link (needs `make gen`; runs `selftest` first)
#   make -C formal selftest   the runner's preflight rejects the planted bad mutants
#
# OPAM_EXEC runs dune inside the OCaml environment. Locally, set it to your switch, e.g.
#   make -C formal OPAM_EXEC="$$HOME/.local/bin/opam exec --switch=polyglot --"
# SBY and VERILATOR are the binaries (default: on PATH). PYTHON is python3.
#
# Several proofs run on a debug netlist: the generated Verilog plus extra output ports
# (tools/add_fifo_debug.py, tools/add_clkdiv_debug.py). The harnesses need internal state
# (storage words, pointers, phase). See PROPERTIES.md for the trade-off.

ROOT := ..
OPAM_EXEC ?= opam exec --
SBY ?= sby
VERILATOR ?= verilator
PYTHON ?= python3
export SBY

DUNE = cd $(ROOT) && $(OPAM_EXEC) dune

.PHONY: all gen prove decode mutants selftest d5_slow crc_slow loop_slow hostlink hostlink_slices clean

# The bounded D5 checks: manual only, not in CI. D1 (tick every cycle for 1/0, proven
# unbounded) already implies the 256-gap sum for 1/0, so this only adds evidence for the
# fractional divisor 1/255. Times: 1/0 about 594 s, 1/255 about 23 minutes and 1.2 GB.
d5_slow: gen
	$(SBY) -f clkdiv_d5.sby d5_1_0 -d build/d5_1_0
	$(SBY) -f clkdiv_d5.sby d5_1_255 -d build/d5_1_255

# The block 5 LCU bounded serial-vs-combinational CRC (S3b), manual or nightly, not in CI:
# depth 40, messages up to 32 bits (CRC-5 61 s, CRC-7 12 s, CRC-15 558 s, CRC-16 505 s).
# CRC-32 at depth 40 with up to 32 bits did not finish (stopped at step 30 after 8.7 hours).
# CRC-32 with up to 8 bits closes at depth 40 (about 11 minutes, under a 20-minute limit).
# CRC-32 with up to 16 bits was not run, because the 8-bit attempt closed.
crc_slow: gen
	$(call pass_task,lcu_crc_fixed.sby,crc5,build/lcu_crcfix_crc5)
	$(call pass_task,lcu_crc_fixed.sby,crc7,build/lcu_crcfix_crc7)
	$(call pass_task,lcu_crc_fixed.sby,crc15,build/lcu_crcfix_crc15)
	$(call pass_task,lcu_crc_fixed.sby,crc16,build/lcu_crcfix_crc16)
	$(call pass_task,lcu_crc_fixed.sby,crc32_l8,build/lcu_crcfix_crc32_l8)

# The block 5 LCU decode loopback at depth 160 (S2, all three codes), manual, not in CI (CI uses 96).
loop_slow: gen
	$(call pass_task,lcu_loop.sby,nrzi160,build/lcu_loop_nrzi160)
	$(call pass_task,lcu_loop.sby,nrz5_160,build/lcu_loop_nrz5_160)
	$(call pass_task,lcu_loop.sby,man_160,build/lcu_loop_man_160)

all: gen prove decode mutants

gen:
	mkdir -p build
	$(DUNE) build --root . --display=quiet ./formal/gen/gen_formal.exe ./hw/bin/gen_verilog.exe ./formal/decode/dump_expected.exe
	$(DUNE) exec --root . --display=quiet ./hw/bin/gen_verilog.exe -- hostlink > $(CURDIR)/build/hostlink.v
	$(DUNE) exec --root . --display=quiet ./formal/gen/gen_formal.exe -- fifo_4x32 > $(CURDIR)/build/fifo_4x32.v
	$(DUNE) exec --root . --display=quiet ./formal/gen/gen_formal.exe -- clkdiv > $(CURDIR)/build/clkdiv.v
	$(DUNE) exec --root . --display=quiet ./formal/gen/gen_formal.exe -- clkdiv_dbg > $(CURDIR)/build/clkdiv_dbg.v
	$(DUNE) exec --root . --display=quiet ./formal/gen/gen_formal.exe -- fifo_join > $(CURDIR)/build/fifo_join.v
	$(DUNE) exec --root . --display=quiet ./hw/bin/gen_verilog.exe -- --full-lcu lcu > $(CURDIR)/build/lcu.v
	$(DUNE) exec --root . --display=quiet ./hw/bin/gen_verilog.exe -- --lcu-period-bits 16 --no-manch-rx lcu > $(CURDIR)/build/lcu_cut.v
	$(DUNE) exec --root . --display=quiet ./hw/bin/gen_verilog.exe -- decode > $(CURDIR)/build/decode.v
	$(DUNE) exec --root . --display=quiet ./formal/decode/dump_expected.exe > $(CURDIR)/build/decode_expected.txt
	$(PYTHON) tools/add_fifo_debug.py build/fifo_4x32.v build/fifo_4x32_dbg.v
	$(PYTHON) tools/add_clkdiv_debug.py build/clkdiv.v build/clkdiv_dbg_b1.v
	$(PYTHON) tools/add_fifo_join_debug.py build/fifo_join.v build/fifo_join_dbg.v

# Each task must end with "DONE (PASS": a FAIL, an ERROR or an UNKNOWN (k-induction did not
# close) fails the target, whatever sby's exit code is.
define pass_task
	$(SBY) -f $(1) $(2) -d $(3) || true
	grep -q "DONE (PASS" $(3)/logfile.txt || { echo "NOT PASS: $(1) $(2)"; exit 1; }
endef

prove: gen
	# Block 1 FIFO: flags by k-induction, the tracked token unbounded, covers.
	$(call pass_task,fifo.sby,flags_prove,build/fifo_flags_prove)
	$(call pass_task,fifo_ind.sby,prove,build/fifo_ind_prove)
	$(call pass_task,fifo.sby,cover_all,build/fifo_cover_all)
	# Block 1 and block 2 divider: the unbounded R10 proof on each netlist, cross-checks, covers.
	$(call pass_task,clkdiv_dbg.sby,prove,build/clkdiv_dbg_prove)
	$(call pass_task,clkdiv_dbg.sby,prove_b1,build/clkdiv_dbg_prove_b1)
	$(call pass_task,clkdiv_dbg.sby,cover,build/clkdiv_dbg_cover)
	$(call pass_task,clkdiv_gap.sby,prove,build/clkdiv_gap)
	$(call pass_task,clkdiv_d1.sby,prove,build/clkdiv_d1)
	$(call pass_task,clkdiv.sby,bmc_1_255,build/clkdiv_bmc_1_255)
	$(call pass_task,clkdiv.sby,cover_1_0,build/clkdiv_cover_1_0)
	$(call pass_task,clkdiv.sby,cover_1_255,build/clkdiv_cover_1_255)
	# Block 2 FIFO join: flags, reset state and mid-run reset by k-induction; the tracked
	# token, unbounded, k = 2, on the debug netlist; covers.
	$(call pass_task,fifo_join.sby,flags_prove,build/fj_flags)
	$(call pass_task,fifo_join.sby,cover_all,build/fj_cover_all)
	$(call pass_task,fifo_join_ind.sby,prove,build/fj_ind)
	# Block 5 LCU, all properties as parallel jobs (JOBS, default 4): the full netlist (build/lcu.v)
	# and the shipped netlist (build/lcu_cut.v, cuts 1 and 2, ruling 19), which runs the properties
	# that do not need the Manchester receiver. See PROPERTIES.md, Block 5 LCU.
	sh run_lcu_prove.sh full
	sh run_lcu_prove.sh cut

# The decoder: exhaustive Cyclesim test (dune test), then the generated Verilog through
# Verilator on the same table, then the decoder's own kill-checks.
decode: gen
	$(DUNE) test --root . formal/decode
	$(VERILATOR) --cc --exe --build -j 0 -Wno-fatal -Wno-lint -Wno-style \
	  --top-module decode -Mdir build/decode_obj build/decode.v decode/verilator/tb.cpp -o vdecode
	build/decode_obj/vdecode build/decode_expected.txt
	./decode/run_mutants.sh

# The runner's preflight must reject the planted bad mutants (mutants_selftest/): exit 2, each
# named as BAD MUTANT, and no solver run. The mutant checks run only after this passes.
selftest: gen
	@out=$$(MUTANT_DIR=mutants_selftest ./run_mutants.sh 2>&1); rc=$$?; echo "$$out"; \
	if [ $$rc -ne 2 ]; then echo "selftest: expected exit 2, got $$rc"; exit 1; fi; \
	for m in fifo__selftest_noop fifo__selftest_wrong_net fifo__selftest_dead_net \
	         fifo__selftest_other_net_same_line fifo__selftest_comment_only; do \
	  echo "$$out" | grep -q "BAD MUTANT $$m" || { echo "selftest: $$m was not rejected"; exit 1; }; \
	done; echo "selftest: all planted bad mutants rejected"

# The host-link mutants (hostlink__, hostlink_slice__) are run by the hostlink target, not here,
# so each mutant runs once in CI (the mutants and hostlink jobs both call make).
mutants: gen selftest
	EXCLUDE=hostlink_ ./run_mutants.sh
	# The block 5 LCU kill-checks, as parallel jobs (JOBS, default 4): 25 one-line mutants of
	# build/lcu.v (full) and 2 of build/lcu_cut.v (cut). Each baseline must pass first.
	./run_lcu_mutants.sh full
	./run_lcu_mutants.sh cut

# Host link (block 3): bounded BMC to 72 cycles, the 184-cycle cover, the negative check
# (the hold rule without the host obligations must fail), and the hostlink mutants.
# The unbounded proof is not run here: k-induction returns UNKNOWN (PROPERTIES.md).
hostlink: gen hostlink_slices
	$(SBY) -f hostlink.sby bmc -d build/hl_bmc
	$(SBY) -f hostlink.sby cover -d build/hl_cover
	-$(SBY) -f hostlink_miso_uncond.sby -d build/hl_uncond
	grep -q "DONE (FAIL" build/hl_uncond/logfile.txt
	ONLY=hostlink__ ./run_mutants.sh
	ONLY=hostlink_slice__ ./run_mutants.sh

# Unbounded host-link slices (abc pdr) and the two lemmas (k-induction, depth 4). About 4 minutes.
# Each slice must return PASS. The lemmas tie the closed-form address (adr + 4m) and the
# position-form pulses to the monitor; see PROPERTIES.md.
hostlink_slices: gen
	for t in rst miso ctrl data l1 l2 addr_inc addr_f1; do \
	  $(SBY) -f hostlink_slice_$$t.sby pdr -d build/sl_$$t || exit 1; \
	  grep -q "DONE (PASS" build/sl_$$t/logfile.txt || exit 1; \
	done
	$(SBY) -f hostlink_lemma_pos.sby ind -d build/lem_pos
	grep -q "DONE (PASS" build/lem_pos/logfile.txt
	$(SBY) -f hostlink_lemma_addr.sby ind -d build/lem_addr
	grep -q "DONE (PASS" build/lem_addr/logfile.txt

clean:
	rm -rf build
