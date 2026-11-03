# D-Thing MIDI diagnostic

Sends a short, audible test sequence (Start/Stop/Continue, CC16/17/18) from the Mac to a
Serendipity D-Thing through one CoreMIDI destination, and listens on all sources for any echo.

Status: working; confirmed on hardware 2026-11-02 via a DOREMiDi interface. The D-Thing only has a
5-pin DIN MIDI IN, so it never replies and results are checked by ear and on its screen.

## Build and run

```sh
swiftc -O dthing_diag.swift -o dthing_diag
./dthing_diag --list                      # CoreMIDI destinations
./dthing_diag "<destination>" [ch] [bpm]  # ch 1-16 (default 1), bpm default 120
```

## Requirements

- macOS with the Swift toolchain (Command Line Tools is enough)
- The D-Thing Clock switch set to MIDI Clock for transport and CC tests; MIDI channel set with
  Control + button 1-7 (8 = omni)
