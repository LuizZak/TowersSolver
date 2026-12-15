import Testing

@testable import LoopySolver

struct TwoEdgesPerVertexSolverStepTests {
    var sut: TwoEdgesPerVertexSolverStep
    var delegate: SolverStepDelegate

    init() {
        sut = TwoEdgesPerVertexSolverStep()
        delegate = TestSolverStepDelegate()
    }

    @Test
    func isEphemeral() {
        #expect(!sut.isEphemeral)
    }

    @Test
    func applyOnTrivial() {
        // On a 2x2 square grid, mark the two center vertical edges as part of
        // the solution.
        // The remaining edges connected to that center vertex should both be
        // disabled.
        let gridGen = LoopySquareGridGen(width: 2, height: 2)
        let controller = LoopyGridController(grid: gridGen.generate())
        controller.setEdge(state: .marked, forFace: 0, edgeIndex: 1)
        controller.setEdge(state: .marked, forFace: 2, edgeIndex: 1)

        let result = sut.apply(to: controller.grid, delegate)

        let edgeStatesForFace: (Int) -> [Edge.State] = {
            result.edges(forFace: $0).map(result.edgeState(forEdge:))
        }
        // Top-left
        #expect(edgeStatesForFace(0)[0] == .normal)
        #expect(edgeStatesForFace(0)[1] == .marked)
        #expect(edgeStatesForFace(0)[2] == .disabled)
        #expect(edgeStatesForFace(0)[3] == .normal)
        // Top-right
        #expect(edgeStatesForFace(1)[0] == .normal)
        #expect(edgeStatesForFace(1)[1] == .normal)
        #expect(edgeStatesForFace(1)[2] == .disabled)
        #expect(edgeStatesForFace(1)[3] == .marked)
        // Bottom-left
        #expect(edgeStatesForFace(2)[0] == .disabled)
        #expect(edgeStatesForFace(2)[1] == .marked)
        #expect(edgeStatesForFace(2)[2] == .normal)
        #expect(edgeStatesForFace(2)[3] == .normal)
        // Bottom-right
        #expect(edgeStatesForFace(3)[0] == .disabled)
        #expect(edgeStatesForFace(3)[1] == .normal)
        #expect(edgeStatesForFace(3)[2] == .normal)
        #expect(edgeStatesForFace(3)[3] == .marked)
    }
}
