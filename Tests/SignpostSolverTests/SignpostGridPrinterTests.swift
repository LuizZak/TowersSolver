import Testing
import Console
import TestCommons

@testable import SignpostSolver

struct SignpostGridPrinterTests {
    private var target: StringBufferConsolePrintTarget

    init() {
        target = StringBufferConsolePrintTarget()
    }

    @Test
    func printGrid_3x3_unsolved() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/signpost.html#3x3:1deecaaag9a
        let gen = SignpostGridGenerator(rows: 3, columns: 3)
        try gen.loadFromGameID("1deecaaag9a")
        let sut = SignpostGridPrinter(bufferWidth: 20, bufferHeight: 11)
        sut.target = target
        sut.printGrid(grid: gen.grid)

        assertStringsMatch(
            target.buffer,
            """
            ╭─────┬─────┬─────╮
            │ 1   │     │     │
            │   ↘ │ • ↓ │ • ↓ │
            ├─────┼─────┼─────┤
            │     │     │     │
            │ • → │ • ↑ │ • ↑ │
            ├─────┼─────┼─────┤
            │     │     │ 9   │
            │ • ↑ │ • ← │ • * │
            ╰─────┴─────┴─────╯


            """
        )
    }

    @Test
    func printGrid_3x3_unsolved_connections() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/signpost.html#3x3:1deecaaag9a
        let gen = SignpostGridGenerator(rows: 3, columns: 3)
        try gen.loadFromGameID("1deecaaag9a")
        gen.grid.connectTiles(start: .init(column: 1, row: 0), end: .init(column: 1, row: 2))
        gen.grid.connectTiles(start: .init(column: 0, row: 2), end: .init(column: 0, row: 1))
        let sut = SignpostGridPrinter(bufferWidth: 20, bufferHeight: 11)
        sut.target = target
        sut.printGrid(grid: gen.grid)

        assertStringsMatch(
            target.buffer,
            """
            ╭─────┬─────┬─────╮
            │ 1   │ a   │     │
            │   ↘ │ • ↓ │ • ↓ │
            ├─────┼─────┼─────┤
            │ b+1 │     │     │
            │   → │ • ↑ │ • ↑ │
            ├─────┼─────┼─────┤
            │ b   │ a+1 │ 9   │
            │ • ↑ │   ← │ • * │
            ╰─────┴─────┴─────╯


            """
        )
    }

    @Test
    func printGrid_3x3_unsolved_connections_skipsNumberedSequences() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/signpost.html#3x3:1deecaaag9a
        let gen = SignpostGridGenerator(rows: 3, columns: 3)
        try gen.loadFromGameID("1deecaaag9a")
        gen.grid.connectTiles(start: .init(column: 0, row: 0), end: .init(column: 1, row: 1))
        gen.grid.connectTiles(start: .init(column: 0, row: 2), end: .init(column: 0, row: 1))
        let sut = SignpostGridPrinter(bufferWidth: 20, bufferHeight: 11)
        sut.target = target
        sut.printGrid(grid: gen.grid)

        assertStringsMatch(
            target.buffer,
            """
            ╭─────┬─────┬─────╮
            │ 1   │     │     │
            │   ↘ │ • ↓ │ • ↓ │
            ├─────┼─────┼─────┤
            │ a+1 │ 2   │     │
            │   → │   ↑ │ • ↑ │
            ├─────┼─────┼─────┤
            │ a   │     │ 9   │
            │ • ↑ │ • ← │ • * │
            ╰─────┴─────┴─────╯


            """
        )
    }

    @Test
    func printGrid_3x3_unsolved_connectionsWithNumbers_forwards() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/signpost.html#3x3:1deecaaag9a
        let gen = SignpostGridGenerator(rows: 3, columns: 3)
        try gen.loadFromGameID("1deecaaag9a")
        gen.grid.connectTiles(start: .init(column: 0, row: 0), end: .init(column: 1, row: 1))
        gen.grid.connectTiles(start: .init(column: 1, row: 1), end: .init(column: 1, row: 0))
        let sut = SignpostGridPrinter(bufferWidth: 20, bufferHeight: 11)
        sut.target = target
        sut.printGrid(grid: gen.grid)

        assertStringsMatch(
            target.buffer,
            """
            ╭─────┬─────┬─────╮
            │ 1   │ 3   │     │
            │   ↘ │   ↓ │ • ↓ │
            ├─────┼─────┼─────┤
            │     │ 2   │     │
            │ • → │   ↑ │ • ↑ │
            ├─────┼─────┼─────┤
            │     │     │ 9   │
            │ • ↑ │ • ← │ • * │
            ╰─────┴─────┴─────╯


            """
        )
    }

    @Test
    func printGrid_3x3_unsolved_connectionsWithNumbers_backwards() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/signpost.html#3x3:1deecaaag9a
        let gen = SignpostGridGenerator(rows: 3, columns: 3)
        try gen.loadFromGameID("1deecaaag9a")
        gen.grid.connectTiles(start: .init(column: 2, row: 0), end: .init(column: 2, row: 2))
        gen.grid.connectTiles(start: .init(column: 2, row: 1), end: .init(column: 2, row: 0))
        let sut = SignpostGridPrinter(bufferWidth: 20, bufferHeight: 11)
        sut.target = target
        sut.printGrid(grid: gen.grid)

        assertStringsMatch(
            target.buffer,
            """
            ╭─────┬─────┬─────╮
            │ 1   │     │ 8   │
            │   ↘ │ • ↓ │   ↓ │
            ├─────┼─────┼─────┤
            │     │     │ 7   │
            │ • → │ • ↑ │ • ↑ │
            ├─────┼─────┼─────┤
            │     │     │ 9   │
            │ • ↑ │ • ← │   * │
            ╰─────┴─────┴─────╯


            """
        )
    }

    @Test
    func printGrid_3x3_solved() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/signpost.html#3x3:1d3e8e6c2a7a5a4g9a
        let gen = SignpostGridGenerator(rows: 3, columns: 3)
        try gen.loadFromGameID("1d3e8e6c2a7a5a4g9a")
        let sut = SignpostGridPrinter(bufferWidth: 20, bufferHeight: 11)
        sut.target = target
        sut.printGrid(grid: gen.grid)

        assertStringsMatch(
            target.buffer,
            """
            ╭─────┬─────┬─────╮
            │ 1   │ 3   │ 8   │
            │   ↘ │   ↓ │   ↓ │
            ├─────┼─────┼─────┤
            │ 6   │ 2   │ 7   │
            │   → │   ↑ │   ↑ │
            ├─────┼─────┼─────┤
            │ 5   │ 4   │ 9   │
            │   ↑ │   ← │   * │
            ╰─────┴─────┴─────╯


            """
        )
    }
}
