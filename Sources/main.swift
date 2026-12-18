import AppKit
import Foundation

if CommandLine.arguments.contains("--selftest") {
    var state = HoldTimerState()
    state.begin(at: 10)
    if state.update(at: 10.99) {
        fputs("failure: fired before threshold\n", stderr)
        exit(1)
    }
    if !state.update(at: 11.0) {
        fputs("failure: did not fire at threshold\n", stderr)
        exit(1)
    }
    if state.update(at: 11.5) {
        fputs("failure: fired twice\n", stderr)
        exit(1)
    }
    state.cancel()
    if state.isHolding || state.progress != 0 {
        fputs("failure: cancel did not reset state\n", stderr)
        exit(1)
    }
    print("QuitGuard self-test passed")
    exit(0)
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
