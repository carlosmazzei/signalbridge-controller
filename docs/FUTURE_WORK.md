# Future work

Features that were prepared in the code but never finished. The unused code is
being removed; this file records the intent so it can be picked up later. The
diff of each pull request holds the removed code.

## Runtime encoder enable mask

- **Goal:** enable or disable individual rotary encoders at runtime (runtime
  configuration, power saving, diagnostics).
- **What existed:** `encoder_set_mask(uint8_t mask)` in `src/app_inputs.c`
  (bit N = encoder N). It updated the encoder map and rebuilt the skip list.
- **What is missing:** a public prototype in `app_inputs.h`, a caller (for
  example a host command), protection against concurrent access by the input
  task, and tests.
- **Removed code:** [PR #118](https://github.com/carlosmazzei/signalbridge-controller/pull/118).

## TM1639 key scanning

- **Goal:** read the buttons wired to TM1639 modules.
- **What existed:** `tm1639_read_bytes()` (bit-banged read on the DIO pin), the
  helpers that switch the pins between read and write mode, the
  `TM1639_CMD_DATA_READ_KEYS` command, the `tm1639_key_t` type and a prototype
  for `tm1639_get_key_states()`.
- **What is missing:** the implementation of `tm1639_get_key_states()`, a path
  that delivers key events to the host, tests and validation on hardware.
- **Removed code:** [PR #120](https://github.com/carlosmazzei/signalbridge-controller/pull/120).
