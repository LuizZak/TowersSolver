import Testing

@testable import LoopySolver

struct DeadEndRemovalSolverStepTests {
    var sut: DeadEndRemovalSolverStep
    var delegate: SolverStepDelegate

    init() {
        sut = DeadEndRemovalSolverStep()
        delegate = TestSolverStepDelegate()
    }

    @Test
    func isEphemeral() {
        #expect(!sut.isEphemeral)
    }

    @Test
    func applyOnTrivial() {
        // Create a simple 2x2 square grid like so:
        //  .  .__.
        //  !__!__!
        //
        // Result should be a grid with the left and bottom-left edges disabled:
        //  .  .__.
        //  .  !__!
        //
        let gridGen = LoopySquareGridGen(width: 2, height: 1)
        var grid = gridGen.generate()
        grid.withEdge(0) { $0.state = .disabled }

        let result = sut.apply(to: grid, delegate)

        let edgeStatesForFace: (Int) -> [Edge.State] = {
            result.edges(forFace: $0).map(result.edgeState(forEdge:))
        }
        // left square
        #expect(edgeStatesForFace(0)[0] == .disabled)
        #expect(edgeStatesForFace(0)[1] == .normal)
        #expect(edgeStatesForFace(0)[2] == .disabled)
        #expect(edgeStatesForFace(0)[3] == .disabled)
        // right square
        #expect(edgeStatesForFace(1)[0] == .normal)
        #expect(edgeStatesForFace(1)[1] == .normal)
        #expect(edgeStatesForFace(1)[2] == .normal)
        #expect(edgeStatesForFace(1)[3] == .normal)
    }
}
