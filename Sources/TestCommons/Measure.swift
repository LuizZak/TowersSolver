/// Auxiliary performance test function, that optionally only executes if the
/// current build mode is release (optimized).
public func measure(releaseOnly: Bool, _ closure: () -> Void) {
    if releaseOnly == isRelease() {
        measure(closure)
    }
}

/// Auxiliary performance test function
public func measure(_ closure: () -> Void) {
    var runs: [Stopwatch.Seconds] = []

    for _ in 0..<10 {
        let sw = Stopwatch.startNew()

        closure()

        runs.append(sw.stop())
    }

    let average = runs.reduce(0, +) / Float(runs.count)
    let averageFormatted = _intervalString(average)

    print("Measured [Time, seconds] average: \(averageFormatted), values: \(runs)")
}

private func _intervalString(_ interval: Stopwatch.Seconds) -> String {
    if interval < 0.001 {
        return "0.000s"
    }

    return "\(String(format: "%.3f", interval))s"
}
