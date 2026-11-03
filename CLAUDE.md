# CLAUDE.md — DThingDiag

Coding guidelines: @~/private-projects/claude-infra/global/guidelines/swift.md, @~/private-projects/claude-infra/global/guidelines/hardware.md

Single-file CoreMIDI diagnostic for the Serendipity D-Thing (DFAM sequencer): sends a short test
sequence (Start/Stop/Continue, CC16/17/18) to one CoreMIDI destination and listens for echoes.
The D-Thing has 5-pin DIN MIDI IN only, so nothing ever comes back; confirmation is by ear/screen.
Stack: Swift (CoreMIDI, Foundation), compiled with `swiftc`, no package manager.

Team rules come from the global `CLAUDE.md`; this file only adds project specifics.

## Commands

| Task | Command |
|---|---|
| Build | `swiftc -O dthing_diag.swift -o dthing_diag 2>&1 \| tail -n 40` |
| List destinations | `./dthing_diag --list` |
| Run test | `./dthing_diag "<destination>" [channel 1-16] [bpm]` (defaults 1, 120) |

There is no test suite; the run itself is the test and it never creates or reroutes MIDI ports.

## Architecture (one line)

`dthing_diag.swift` is the whole tool: pick destination by display name, send sequence, report.

## Where things live

```
dthing_diag.swift   source
dthing_diag         built binary (tracked)
icon.png            D-Thing faceplate icon (from MIDI Hub Faceplate.swift)
README.md
```

## Conventions specific to this project

- Never create, rename or reroute CoreMIDI ports; only a private client for the run's duration.
- Sending to hardware needs the user's go-ahead; the tool is audible by design.

## Branches

`diag` is the only branch (no remote, no `main`); it is the most advanced. Worktree/branch
`docs/claude-md-readme` carries only these docs.

## Workflow

- Plan/decisions: `docs/PLAN.md` and `docs/DECISIONS.md` once created by /plan-project.

## Gotchas

- D-Thing: Start/Stop/Continue and CC16 (length), CC17 (pattern type), CC18 (clock mult) only act with the
  Clock switch on MIDI Clock; CCs use 8 bands (0,16,...,112), firmware >= 1.3. Channel: Control+button 1-7, 8 = omni.
- fw 1.9 disassembly: CC16 band n = n+1 steps (ignored while Custom plays); CC17 bands 0-6 =
  Normal/Reverse/Bounce/Odd-Even/Shuffle/Random/Custom; CC18 bands 0-6 = /4 /3 /2 x1 x2 x3 x4; band 7 ignored;
  no MIDI out ever, SPP not handled. Full matrix: ~/github/DThingController docs/CAPABILITIES.md.
- CC16 restore=0 may leave length at 1 step after a run.
- 2026-11-02 test via DOREMiDi: 943 messages, 0 errors, user confirmed it works.
