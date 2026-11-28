# CLAUDE.md: DThingDiag

A single-file Swift command-line tool that sends a short MIDI test sequence (clock, Start/Stop/Continue,
CC16/17/18) to one CoreMIDI destination, to check a Serendipity Synths D-Thing (DFAM sequencer).
The D-Thing has 5-pin DIN MIDI in only, so the tool can prove the Mac sent the messages; only ears or the
D-Thing screen confirm they arrived.

## Commands

| Task | Command |
|---|---|
| Build | `swiftc -O dthing_diag.swift -o dthing_diag 2>&1 \| tail -n 40` |
| List destinations | `./dthing_diag --list` (also printed when run with no arguments) |
| Run the test | `./dthing_diag "<destination name>" [channel 1-16, default 1] [bpm, default 120]` |
| Test suite | None exists. The run itself is the test, judged by ear (checklist printed at the end). |
| Install | None. The binary is run in place from the repo. |

Running the test sends audible MIDI to real hardware: ask the user before doing it.
`--list` is read-only and safe.

## Structure

```
dthing_diag.swift   the whole tool: top-level script, no package manager, imports CoreMIDI + Foundation
dthing_diag         compiled arm64 binary, tracked in git: rebuild and commit it when the source changes
icon.png            1024x1024 icon image
README.md           usage, D-Thing switch setup, test sequence, source link for the CC spec
```

`*.orig` files in the working tree are untracked leftovers, ignored via `.git/info/exclude`.

## How the tool runs

1. Finds the destination by exact display name; prints `FAIL: ...` and exits 1 if missing.
2. Opens a private CoreMIDI client with one output port and one input port connected to every source.
3. Sends the sequence in numbered steps (`▶ N. ...`), driving MIDI clock (24 ticks per beat) from `bpm`.
4. Prints a host-side summary (messages accepted, errors, anything received back) and a by-ear checklist.

## Conventions

- Never create, rename or reroute CoreMIDI ports; only open a private client for the run.
- Two-space indentation, compact top-level code, small helpers (`send`, `clock`, `step`, `displayName`).
- Comments record hardware facts the code depends on (e.g. CCs read in 8 bands 0,16,…,112;
  only honoured with the D-Thing Clock switch on MIDI Clock), not what the code does.
- User-facing output states what is proven (host side) versus what needs human confirmation.
- D-Thing behaviour reference: https://thewessens.net/Serendipity/DFAMThing.html (CCs need firmware 1.3+).

## Git

Default branch `main`, remote `origin` on GitHub. Branch and open a PR; never commit to `main`.
