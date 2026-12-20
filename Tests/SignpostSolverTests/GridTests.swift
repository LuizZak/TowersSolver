import Testing

@testable import SignpostSolver

struct GridTests {
    @Test
    func effectiveNumberForTile_connectedToStart() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/signpost.html#3x3:1deecaaag9a
        let gen = SignpostGridGenerator(rows: 3, columns: 3)
        try gen.loadFromGameID("1deecaaag9a")
        gen.grid.connectTiles(start: .init(column: 0, row: 0), end: .init(column: 1, row: 1))
        gen.grid.connectTiles(start: .init(column: 1, row: 1), end: .init(column: 1, row: 0))
        let sut = gen.grid

        let result = sut.effectiveNumberForTile(column: 1, row: 0)

        #expect(result == 3)
    }

    @Test
    func effectiveNumberForTile_connectedToEnd() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/signpost.html#3x3:1deecaaag9a
        let gen = SignpostGridGenerator(rows: 3, columns: 3)
        try gen.loadFromGameID("1deecaaag9a")
        gen.grid.connectTiles(start: .init(column: 2, row: 0), end: .init(column: 2, row: 2))
        gen.grid.connectTiles(start: .init(column: 2, row: 1), end: .init(column: 2, row: 0))
        let sut = gen.grid

        let result = sut.effectiveNumberForTile(column: 2, row: 1)

        #expect(result == 7)
    }
}
