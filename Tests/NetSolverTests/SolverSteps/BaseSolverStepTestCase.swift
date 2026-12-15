import Testing

@testable import NetSolver

class BaseSolverStepTestClass {
    var mockDelegate: MockNetSolverDelegate!

    init() {
        mockDelegate = MockNetSolverDelegate()
    }

    func assertEnqueuedNone(sourceLocation: SourceLocation = #_sourceLocation) {
        guard !mockDelegate.didCallEnqueue.isEmpty else {
            return
        }

        Issue.record(
            """
            Expected no solver steps enqueued, but \(mockDelegate.didCallEnqueue.count) steps where found:

            \(mockDelegate.didCallEnqueue.map(String.init(describing:)).joined(separator: "\n"))
            """,
            sourceLocation: sourceLocation
        )
    }

    func assertEnqueued<Step: NetSolverStep & Equatable>(
        _ step: Step,
        sourceLocation: SourceLocation = #_sourceLocation
    ) {
        guard !mockDelegate.didCallEnqueue.isEmpty else {
            Issue.record(
                """
                Expected solver step \(step) is not enqueued.
                0 steps are currently enqueued.
                """,
                sourceLocation: sourceLocation
            )
            return
        }

        for s in mockDelegate.didCallEnqueue {
            if s as? Step == step {
                return
            }
        }

        Issue.record(
            """
            Expected solver step \(step) to be present, but isn't.
            \(mockDelegate.didCallEnqueue.count) steps are currently enqueued:

            \(mockDelegate.didCallEnqueue.map(String.init(describing:)).joined(separator: "\n"))
            """,
            sourceLocation: sourceLocation
        )
    }

    func assertOrientation(
        of tile: Tile,
        oneOf orientations: Set<Tile.Orientation>,
        sourceLocation: SourceLocation = #_sourceLocation
    ) {
        #expect(
            orientations.contains(tile.orientation),
            """
            Expected either \
            [\(orientations.map(String.init(describing:)).joined(separator: ", "))] \
            but result is '\(tile.orientation)'
            """,
            sourceLocation: sourceLocation
        )
    }
}
