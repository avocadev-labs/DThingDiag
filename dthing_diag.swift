// D-Thing MIDI diagnostic: sends a short, audible-by-design test sequence to ONE CoreMIDI
// destination and listens on all sources for anything echoed back. Never creates, renames
// or reroutes ports; it only opens a private client for the duration of the run.
import CoreMIDI
import Foundation

func displayName(_ o: MIDIObjectRef) -> String {
  var s: Unmanaged<CFString>?
  MIDIObjectGetStringProperty(o, kMIDIPropertyDisplayName, &s)
  return (s?.takeRetainedValue() as String?) ?? "?"
}

let args = CommandLine.arguments
if args.count < 2 || args[1] == "--list" {
  print("Destinations:")
  for i in 0..<MIDIGetNumberOfDestinations() { print("  [\(i)] \(displayName(MIDIGetDestination(i)))") }
  print("usage: dthing_diag <destination name> [channel 1-16, default 1] [bpm, default 120]")
  exit(0)
}
let target = args[1]
// D-Thing has no default channel documented; omni (button 8) accepts any.
let channel = UInt8((Int(args.count > 2 ? args[2] : "1") ?? 1) - 1) & 0x0F
let bpm = Double(args.count > 3 ? args[3] : "120") ?? 120

guard let dest = (0..<MIDIGetNumberOfDestinations()).map(MIDIGetDestination).first(where: { displayName($0) == target }) else {
  print("FAIL: no destination named \"\(target)\""); exit(1)
}

var client = MIDIClientRef(); MIDIClientCreate("DThingDiag" as CFString, nil, nil, &client)
var outPort = MIDIPortRef(); MIDIOutputPortCreate(client, "out" as CFString, &outPort)
var inPort = MIDIPortRef()
var received = [String: Int](); let lock = NSLock()
MIDIInputPortCreateWithProtocol(client, "in" as CFString, ._1_0, &inPort) { list, src in
  let name = src.map { Unmanaged<NSString>.fromOpaque($0).takeUnretainedValue() as String } ?? "?"
  lock.lock(); received[name, default: 0] += Int(list.pointee.numPackets); lock.unlock()
}
for i in 0..<MIDIGetNumberOfSources() {
  let s = MIDIGetSource(i)
  MIDIPortConnectSource(inPort, s, Unmanaged.passRetained(displayName(s) as NSString).toOpaque())
}

var sent = 0, failed = 0
func send(_ bytes: [UInt8], _ label: String? = nil) {
  var list = MIDIPacketList(); let pkt = MIDIPacketListInit(&list)
  _ = MIDIPacketListAdd(&list, MemoryLayout<MIDIPacketList>.size, pkt, 0, bytes.count, bytes)
  let err = MIDISend(outPort, dest, &list)
  if err == noErr { sent += 1 } else { failed += 1 }
  if let label { print(String(format: "  %-34@ %@ %@", label as NSString, bytes.map { String(format: "%02X", $0) }.joined(separator: " "), err == noErr ? "OK" : "ERR \(err)")) }
}
func clock(beats: Double) {
  let tick = 60.0 / bpm / 24.0
  for _ in 0..<Int(beats * 24) { send([0xF8]); Thread.sleep(forTimeInterval: tick) }
}
func step(_ title: String) { print("\n▶ \(title)") }

print("Target: \(target)  channel \(channel + 1)  \(bpm) BPM")
step("1. Clock only, 2 beats (sequencer must NOT run yet)"); clock(beats: 2); print("  sent \(2 * 24) × F8")
step("2. Start + clock 4 beats (sequencer should RUN from step 1)"); send([0xFA], "Start"); clock(beats: 4)
step("3. Stop, 1 beat of clock (sequencer should HALT)"); send([0xFC], "Stop"); clock(beats: 1)
step("4. Continue + clock 4 beats (should RESUME, not restart)"); send([0xFB], "Continue"); clock(beats: 4)
let cc: UInt8 = 0xB0 | channel
// D-Thing reads only the high bits of each CC (0, 16, 32 … 112 = 8 positions) and only in MIDI Clock mode.
let ccNames: [UInt8: String] = [16: "pattern length", 17: "pattern type", 18: "clock multiplier"]
for n: UInt8 in [16, 17, 18] {
  step("5. CC\(n) (\(ccNames[n]!)): 8 positions, 1 beat each, then back to 0")
  for v in stride(from: 0, through: 112, by: 16) { send([cc, n, UInt8(v)], "CC\(n)=\(v)"); clock(beats: 1) }
  send([cc, n, 0], "CC\(n)=0 (restore)"); clock(beats: 1)
}
step("6. Stop"); send([0xFC], "Stop")
Thread.sleep(forTimeInterval: 0.5)

print("\n== Host side ==\n  CoreMIDI accepted \(sent) messages, \(failed) errors (this proves the Mac sent them, NOT that the D-Thing received them)")
lock.lock(); print(received.isEmpty ? "  nothing came back on any input (expected if the D-Thing has no MIDI out)" : "  received: \(received)"); lock.unlock()
print("""
\n== Hardware confirmation (answer by ear/eye) ==
  1 silent?  2 ran from step 1?  3 halted?  4 resumed mid-pattern?  CC16 / CC17 / CC18 audible change?
""")
