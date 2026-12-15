import Testing

@testable import LoopySolver

struct ZeroSolverStepTests {
    var sut: ZeroSolverStep
    var delegate: SolverStepDelegate

    init() {
        sut = ZeroSolverStep()
        delegate = TestSolverStepDelegate()
    }

    @Test
    func isEphemeral() {
        #expect(sut.isEphemeral)
    }

    @Test
    func applyOnTrivial() {
        // Create a simple 2x2 square grid like so:
        //   _______
        //  |_0_|_1_|
        //  |_2_|_3_|
        //
        // Result should be a grid with all surrounding edges of `0` being disabled.
        let gridGen = LoopySquareGridGen(width: 2, height: 2)
        gridGen.setHint(x: 0, y: 0, hint: 0)
        gridGen.setHint(x: 1, y: 0, hint: 1)
        gridGen.setHint(x: 0, y: 1, hint: 2)
        gridGen.setHint(x: 1, y: 1, hint: 3)
        let grid = gridGen.generate()

        let result = sut.apply(to: grid, delegate)

        let edgeStatesForFace: (Int) -> [Edge.State] = {
            result.edges(forFace: $0).map(result.edgeState(forEdge:))
        }
        // `0`
        #expect(edgeStatesForFace(0)[0] == .disabled)
        #expect(edgeStatesForFace(0)[1] == .disabled)
        #expect(edgeStatesForFace(0)[2] == .disabled)
        #expect(edgeStatesForFace(0)[3] == .disabled)
        // `1`
        #expect(edgeStatesForFace(1)[0] == .normal)
        #expect(edgeStatesForFace(1)[1] == .normal)
        #expect(edgeStatesForFace(1)[2] == .normal)
        #expect(edgeStatesForFace(1)[3] == .disabled)
        // `2`
        #expect(edgeStatesForFace(2)[0] == .disabled)
        #expect(edgeStatesForFace(2)[1] == .normal)
        #expect(edgeStatesForFace(2)[2] == .normal)
        #expect(edgeStatesForFace(2)[3] == .normal)
        // `3`
        #expect(edgeStatesForFace(3)[0] == .normal)
        #expect(edgeStatesForFace(3)[1] == .normal)
        #expect(edgeStatesForFace(3)[2] == .normal)
        #expect(edgeStatesForFace(3)[3] == .normal)
    }
}
