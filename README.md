# D-Thing MIDI diagnostic

`./dthing_diag --list` lists CoreMIDI destinations. `./dthing_diag "<destination>" [ch] [bpm]` runs the test.
Build with `swiftc -O dthing_diag.swift -o dthing_diag`.

The D-Thing (Serendipity Synths, DFAM sequencer) has a **5-pin DIN MIDI input only**: no USB, no MIDI out.
The tool can prove the Mac sent the messages; only your ears or the D-Thing screen can prove it received them.

Before running, set the D-Thing **Clock switch to MIDI Clock** (Start/Stop/Continue and CC16-18 are ignored otherwise),
check the MIDI/programming switch is on MIDI, and set channel (Control + button 1-7, 8 = omni).

Sequence: clock only → Start → Stop → Continue → CC16 length / CC17 pattern type / CC18 clock multiplier,
8 positions each (0,16,…,112), restored to 0 → Stop.
Source: https://thewessens.net/Serendipity/DFAMThing.html (firmware ≥ 1.3 for CCs).
