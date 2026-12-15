import Testing

@testable import LoopySolver

struct CommonEdgesBetweenGuessesSolverStepTests {
    var sut: CommonEdgesBetweenGuessesSolverStep
    var delegate: SolverStepDelegate

    init() {
        sut = CommonEdgesBetweenGuessesSolverStep()
        delegate = TestSolverStepDelegate()
    }

    @Test
    func isEphemeral() {
        #expect(!sut.isEphemeral)
    }

    @Test
    func apply() {
        // Create a grid as follows:
        // .___.___.___.___.
        // !___!___!___!___!
        // !___!___!___!___!
        // . 1 !_1_.___!___!
        // .___║___!___!___!
        // !___!___!___!___!
        //
        // Expect a grid result as follows:
        // .___.___.___.___.
        // !___!___!___!___!
        // !___║   !___!___!
        // . 1 !_1_.___!___!
        // .___║___!___!___!
        // !___!___!___!___!
        //
        let gridGen = LoopySquareGridGen(width: 4, height: 5)
        gridGen.setHint(x: 0, y: 2, hint: 1)
        gridGen.setHint(x: 1, y: 2, hint: 1)
        let controller = LoopyGridController(grid: gridGen.generate())
        controller.setEdges(state: .disabled, forFace: 8, edgeIndices: [2, 3])
        controller.setEdge(state: .disabled, forFace: 9, edgeIndex: 1)
        controller.setEdge(state: .disabled, forFace: 10, edgeIndex: 3)
        controller.setEdge(state: .marked, forFace: 12, edgeIndex: 1)

        let result = sut.apply(to: controller.grid, delegate)

        let edgeStatesForFace: (Int) -> [Edge.State] = {
            result.edges(forFace: $0).map(result.edgeState(forEdge:))
        }
        // Row 1
        #expect(edgeStatesForFace(0) == [.normal, .normal, .normal, .normal])
        #expect(edgeStatesForFace(1) == [.normal, .normal, .normal, .normal])
        #expect(edgeStatesForFace(2) == [.normal, .normal, .normal, .normal])
        #expect(edgeStatesForFace(3) == [.normal, .normal, .normal, .normal])
        // Row 2
        #expect(edgeStatesForFace(4) == [.normal, .marked, .normal, .normal])
        #expect(edgeStatesForFace(5) == [.normal, .normal, .disabled, .marked])
        #expect(edgeStatesForFace(6) == [.normal, .normal, .normal, .normal])
        #expect(edgeStatesForFace(7) == [.normal, .normal, .normal, .normal])
        // Row 3
        #expect(edgeStatesForFace(8) == [.normal, .normal, .disabled, .disabled])
        #expect(edgeStatesForFace(9) == [.disabled, .disabled, .normal, .normal])
        #expect(edgeStatesForFace(10) == [.normal, .normal, .normal, .disabled])
        #expect(edgeStatesForFace(11) == [.normal, .normal, .normal, .normal])
        // Row 4
        #expect(edgeStatesForFace(12) == [.disabled, .marked, .normal, .disabled])
        #expect(edgeStatesForFace(13) == [.normal, .normal, .normal, .marked])
        #expect(edgeStatesForFace(14) == [.normal, .normal, .normal, .normal])
        #expect(edgeStatesForFace(15) == [.normal, .normal, .normal, .normal])
        let printer = LoopyGridPrinter(bufferWidth: 18, bufferHeight: 11)
        printer.printGrid(grid: result)
    }
}
