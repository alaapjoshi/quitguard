import Foundation

@main
struct HoldTimerTests {
    static func main() {
        var state = HoldTimerState()

        state.begin(at: 100)
        assert(state.isHolding)
        assert(!state.update(at: 100.5))
        assert(abs(state.progress - 0.5) < 0.0001)

        state.cancel()
        state.begin(at: 200)
        assert(state.progress == 0)

        assert(!state.update(at: 200.999))
        assert(state.update(at: 201.0))
        assert(state.didFire)
        assert(!state.update(at: 202.0))

        state.cancel()
        assert(!state.isHolding)
        assert(state.progress == 0)
        print("HoldTimerTests passed")
    }
}
