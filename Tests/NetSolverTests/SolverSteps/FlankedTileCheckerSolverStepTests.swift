import Testing

@testable import NetSolver

class FlankedTileCheckerSolverStepTests: BaseSolverStepTestClass {
    @Test
    func apply_flankedTTile() {
        let grid = TestGridBuilder(columns: 3, rows: 3)
            .setTileKind(1, 1, kind: .T)
            .setTileKind(0, 1, kind: .endPoint)
            .setTileKind(2, 1, kind: .endPoint)
            .setTileKind(1, 2, kind: .endPoint)
            .build()
        let sut = FlankedTileCheckerSolverStep()
        mockDelegate.mock_prepare(forGrid: grid)

        let result = sut.apply(on: grid, delegate: mockDelegate)

        #expect(result == [
            .markImpossibleOrientations(
                column: 1,
                row: 1,
                [.south]
            ),
        ])
    }

    @Test
    func apply_flankedLTile() {
        let grid = TestGridBuilder(columns: 3, rows: 3)
            .setTileKind(1, 1, kind: .L)
            .setTileKind(0, 1, kind: .endPoint)
            .setTileKind(2, 1, kind: .endPoint)
            .setTileKind(1, 2, kind: .endPoint)
            .build()
        let sut = FlankedTileCheckerSolverStep()
        mockDelegate.mock_prepare(forGrid: grid)

        let result = sut.apply(on: grid, delegate: mockDelegate)

        #expect(result == [
            .markImpossibleOrientations(
                column: 1,
                row: 1,
                [.east, .south]
            ),
        ])
    }

    @Test
    func apply_flankedITile() {
        let grid = TestGridBuilder(columns: 3, rows: 3)
            .setTileKind(1, 1, kind: .I)
            .setTileKind(0, 1, kind: .endPoint)
            .setTileKind(2, 1, kind: .endPoint)
            .setTileKind(1, 2, kind: .endPoint)
            .build()
        let sut = FlankedTileCheckerSolverStep()
        mockDelegate.mock_prepare(forGrid: grid)

        let result = sut.apply(on: grid, delegate: mockDelegate)

        #expect(result == [
            .lockOrientation(
                column: 1,
                row: 1,
                orientation: .north
            ),
        ])
    }

    @Test
    func apply_flankedEndpointTile() {
        let grid = TestGridBuilder(columns: 3, rows: 3)
            .setTileKind(1, 1, kind: .endPoint)
            .setTileKind(0, 1, kind: .endPoint)
            .setTileKind(2, 1, kind: .endPoint)
            .setTileKind(1, 2, kind: .endPoint)
            .build()
        let sut = FlankedTileCheckerSolverStep()
        mockDelegate.mock_prepare(forGrid: grid)

        let result = sut.apply(on: grid, delegate: mockDelegate)

        #expect(result == [
            .lockOrientation(
                column: 1,
                row: 1,
                orientation: .north
            ),
        ])
    }

    @Test
    func apply_flankedLTile_twoEndpoints() {
        let grid = TestGridBuilder(columns: 3, rows: 3)
            .setTileKind(1, 1, kind: .L)
            .setTileKind(0, 1, kind: .endPoint)
            .setTileKind(1, 2, kind: .endPoint)
            .build()
        let sut = FlankedTileCheckerSolverStep()
        mockDelegate.mock_prepare(forGrid: grid)

        let result = sut.apply(on: grid, delegate: mockDelegate)

        #expect(result == [
            .markImpossibleOrientations(
                column: 1,
                row: 1,
                [.south]
            ),
        ])
    }

    @Test
    func apply_flankedLTile_twoEndpoints_ignoreIfEndpointsOnOppositeEdges() {
        let grid = TestGridBuilder(columns: 3, rows: 3)
            .setTileKind(1, 1, kind: .L)
            .setTileKind(0, 1, kind: .endPoint)
            .setTileKind(2, 2, kind: .endPoint)
            .build()
        let sut = FlankedTileCheckerSolverStep()
        mockDelegate.mock_prepare(forGrid: grid)

        let result = sut.apply(on: grid, delegate: mockDelegate)

        #expect(result == [])
    }
}
