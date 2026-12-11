(** The Line Coding Unit of block 5 (docs/lcu.md, DESIGN.md section 10). One per SM, present
    when the [lcu] parameter of [Pio_block] / [Sm] is set. This interface is written for the
    proofs lane, which works from lcu.md and this file, not from the implementation.

    {b Clocking.} Every state register is on [clk] (rising edge) and has an asynchronous
    active-low reset [rst_n] (falling edge). Reset values: LCU_CFG, LCU_POLY, LCU_RXCFG, the
    CRC, the enables, the TX and RX stuffing runs, the DPLL [p], [t], [idle], the staging
    register and count, and [err] are 0; [tx_level], [rx_level] and [armed] are 1; the rest
    are 0 (lcu.md 3 and 4.0).

    {b Timing conventions.} "Combinational" means the output depends on the inputs of the
    cycle as well as on the state. "Registered" means it depends on the state only, so it
    changes only at a rising edge (a register output, or a function of registers). An input
    "in this cycle" is its value during the cycle; an input that causes a state change takes
    effect at the rising edge that ends the cycle.

    {b Assumptions about the inputs} (the SM and the host guarantee them; the LCU does not
    check them):
    - [set_fire] is 1 in at most one cycle at a time, from one SM's set-LCU instruction.
    - [in_fire] implies [in_n] ≤ the staged count (the SM takes the stall of
      [in_short] first). [in_n] is the IN bit count, 1 to 32 (a count of 0 is encoded as 32 by
      the decoder before it reaches the LCU).
    - [out_proc] implies [out_pins1]. [out_pins1] is an OUT PINS, 1 attempted in this cycle; if
      it stalls, [out_proc] is 0 and nothing changes.
    - [wr] is 1 in at most one cycle at a time, for one LCU register at [wr_reg].
    - [out_data0] is the bit the OUT would shift out next: bit 0 of the OSR for a right shift,
      bit 31 for a left shift (lcu.md 4.4). It is only used when [out_pins1] is 1.
    - The LCU ignores [pins] bits 24 to 31 (lcu.md 4.7: a pin read sees the LCU's own virtual
      pins there, and RX_PIN 24 to 31 reads 0). [pins] are the engine's input pin vector after
      the synchroniser, as the engine reads them (engine.md R1).
    - Nothing is assumed about [wdata] except what each register's write mask says (lcu.md 2).

    {b Priority.} Within one cycle, a host LCU_CRC write ([wr] with [wr_reg] 3) takes the CRC
    register over CLR, and CLR takes it over a CRC step (lcu.md 4.0, 2). The host writes of
    the other three registers and [set_fire] change disjoint fields, so they never conflict.

    The module is named [lcu] when printed; {!circuit} builds it alone (gen_verilog lcu). *)

open Hardcaml

module I : sig
  type 'a t =
    { clk : 'a
      (** Clock. All state updates on its rising edge (see Clocking above). 1 bit. *)
    ; rst_n : 'a
      (** Active-low reset, asynchronous (falling edge). 1 bit. Reset values above. *)
    ; wr : 'a
      (** Host write strobe (lcu.md 3, [lcu_write] bit n of the SM). 1 bit. Registered: the
          write is applied at the rising edge that ends the cycle. *)
    ; wr_reg : 'a
      (** Which LCU register [wr] writes (lcu.md 3): 0 LCU_CFG (bits 23:0, mask 0x00FFFFFF),
          1 LCU_POLY (32 bits), 2 LCU_RXCFG (mask 0x0FFFFF1F), 3 LCU_CRC (masked to the CRC
          window). 2 bits. *)
    ; wdata : 'a
      (** Host write data (lcu.md 2, 3). 32 bits. Used only when [wr] is 1. *)
    ; pins : 'a
      (** The engine's input pin vector (engine.md R1), after the synchroniser. The LCU reads
          bits 0 to 23 only (lcu.md 4.7). Combinational for [vpins] and [cfg_rd] (the
          virtual pins are of the cycle); sampled at the rising edge for the RX chain. 32
          bits. *)
    ; set_fire : 'a
      (** A set-LCU instruction completes in this cycle (engine.md, SET dst 011 with
          destination LCU; lcu.md 4.1). 1 bit. The enable bits and CLR take effect at the
          rising edge that ends the cycle. *)
    ; set_imm : 'a
      (** The 5-bit immediate of set lcu, used when [set_fire] is 1 (lcu.md 4.1). Bits 3:0
          are CRC_EN (0), STUFF_EN (1), TXCODE_EN (2) and RX_EN (3); bit 4 is CLR. 5 bits. *)
    ; out_pins1 : 'a
      (** An OUT PINS, 1 is attempted in this cycle (lcu.md 4.4, 4.5). Combinational for
          [coded], [stuff_out], [no_shift], [level] and [dm] of this cycle. 1 bit. *)
    ; out_proc : 'a
      (** The OUT of [out_pins1] completes in this cycle, a stuff-bit OUT included (it never
          stalls, lcu.md 4.4). Registered: the TX state changes at the rising edge. 1 bit. *)
    ; out_base : 'a
      (** OUT_BASE of the SM (engine.md, PINCTRL). [dm] marks pin (OUT_BASE + 1) mod 32
          (lcu.md 4.4). 5 bits. *)
    ; out_data0 : 'a
      (** The bit the OUT would shift out (see Assumptions). Combinational: it decides [b],
          the bit a coded OUT sends. 1 bit. *)
    ; in_fire : 'a
      (** An IN of the LCU source completes in this cycle (lcu.md 4.3). At the rising edge the
          [in_n] oldest staged bits leave the staging register. 1 bit. *)
    ; in_n : 'a
      (** The IN bit count n, 1 to 32 (lcu.md 4.3). Combinational for [in_short] and
          [in_val]. 6 bits. *)
    ; in_right : 'a
      (** The SM's IN_SHIFTDIR: 1 for a right shift, 0 for a left shift (lcu.md 4.3). It
          selects the form of [in_val]. 1 bit. *)
    }
  [@@deriving hardcaml]
end

module O : sig
  type 'a t =
    { vpins : 'a
      (** Virtual pins 24 to 31 of this engine, as bits 0 to 7 (lcu.md 4.7). Bit 0 is SE0
          (pin 24): combinational from [pins] and RX_SE0_EN; bit 1 BITRDY (pin 25) is registered ("staging count not 0");
          bit 2 ERR (pin 26) is registered; bit 3 IDLE (pin 27) is registered, through RX_EN,
          [viol] and the idle count; bit 4 STUFF_DUE (pin 28) is combinational from
          [txcode_en], the TX stuffing run, STUFF_N and [tx_second]. Bits 5 to 7 are 0. 8 bits. *)
    ; stuff_out : 'a
      (** This OUT sends a stuff bit (lcu.md 4.4). Combinational: 1 when [out_pins1] and the
          TX run is due. It never stalls and never shifts the OSR. 1 bit. *)
    ; no_shift : 'a
      (** The coded OUT does not shift the OSR (a stuff bit, or the first half of a Manchester
          bit). Combinational. 1 bit. *)
    ; coded : 'a
      (** The OUT PINS, 1 is coded (TXCODE_EN and [out_pins1]). Combinational. 1 bit. *)
    ; level : 'a
      (** The line level written by a coded OUT: the NRZ bit, the NRZI level after the flip, or
          the Manchester half-bit level with MANCH_INV (lcu.md 4.4). Meaningful only when
          [coded] is 1. Combinational. 1 bit. *)
    ; dm : 'a
      (** TX_DIFF: a one-hot mask of pin (OUT_BASE + 1) mod 32 when [coded] and TX_DIFF are 1,
          else 0 (lcu.md 4.4). Combinational. 32 bits. *)
    ; in_val : 'a
      (** The source word of an [in lcu] (lcu.md 4.3). Right form: the staged bits in order in
          bits 0 to n−1, zero above. Left form: the same bits reversed into bits 0 to n−1 (the
          oldest bit at n−1), zero above. Combinational from the staging register and [in_n]
          and [in_right]. 32 bits. *)
    ; in_short : 'a
      (** The staged count is below [in_n]: the IN stalls with reason 8 (lcu.md 4.3).
          Combinational from the count and [in_n]. 1 bit. *)
    ; crc : 'a
      (** The CRC register (lcu.md 5), in its hardware form (window bits as stored; a read
          may show bits outside the window after a width change until the next step, CLR or
          host write). Registered. 32 bits. *)
    ; cfg_rd : 'a
      (** LCU_CFG as the host reads it (lcu.md 2): bits 23:0 the config, 27:24 CRC_EN, STUFF_EN,
          TXCODE_EN and RX_EN, 28 SE0, 29 BITRDY, 30 ERR, 31 IDLE. Combinational for bits 28 to
          31 (they come from [pins] and the state). 32 bits. *)
    ; poly_rd : 'a
      (** LCU_POLY (lcu.md 2). Registered. 32 bits. *)
    ; rxcfg_rd : 'a
      (** LCU_RXCFG (lcu.md 2): RX_PIN in bits 4:0, PERIOD in bits 27:8 (16.4 fixed point).
          Registered. 32 bits. *)
    ; dbg_flags : 'a
      (** The debug word of lcu.md 3 (dbg_lcu_flags): bits 5:0 the staging count, 8:6 the
          RX stuffing length, 9 its value, 12:10 the TX stuffing length, 13 its value, 14
          tx_level, 15 tx_second, 16 tx_bit, 17 tx_bstuff, 18 rx_level, 19 sampled, 20 armed,
          21 viol, 22 rx_prev, 23 ERR, 31:24 zero. Registered. 32 bits. *)
    ; dbg_stage : 'a
      (** The 32-bit staging register (lcu.md 3, dbg_lcu_stage). Registered. 32 bits. *)
    ; dbg_p : 'a
      (** The DPLL phase P (lcu.md 4.6). Registered. 21 bits. *)
    ; dbg_t : 'a
      (** The Manchester count T (lcu.md 4.6). Registered. 17 bits. *)
    ; dbg_i : 'a
      (** The idle count I (lcu.md 4.6). Registered. 5 bits. *)
    }
  [@@deriving hardcaml]
end

(** The LCU of one engine. Reads [I], drives [O]; the state is as described above. *)
val create : ?period_bits:int -> ?manch_rx:bool -> Signal.t I.t -> Signal.t O.t

(** The fallback cuts of lcu.md 9, both defaulting to the full LCU. [period_bits] (default 20)
    is the PERIOD field width of LCU_RXCFG (16 is 12.4 fixed point). [manch_rx] (default
    true) false removes the Manchester receiver: RX_CODE 2 decodes as NRZ, [viol] is 0 and
    T is 0. *)

(** The LCU as a submodule named [lcu] inside [scope]'s parent module (used by [Sm]). *)
val hierarchical
  :  ?period_bits:int
  -> ?manch_rx:bool
  -> Scope.t
  -> Signal.t I.t
  -> Signal.t O.t

(** The LCU alone, as a circuit named [lcu] (gen_verilog lcu). Its ports are the fields of
    [I] and [O] above. *)
val circuit : ?period_bits:int -> ?manch_rx:bool -> unit -> Circuit.t
