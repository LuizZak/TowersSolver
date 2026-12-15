import Testing
import Console

@testable import LightUpSolver

struct LightUpGridPrinterTests {
    @Test
    func printGrid() throws {
        let target = StringBufferConsolePrintTarget()

        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/lightup.html#5x5:f4aBc3c3aBf
        var grid = try LightUpGridGenerator(gameId: "5x5:f4aBc3c3aBf").grid
        grid[column: 1, row: 0].state = .space(.marker)
        grid[column: 1, row: 0].state = .space(.light)
        grid[column: 2, row: 0].state = .space(.marker)
        grid[column: 0, row: 1].state = .space(.light)
        grid[column: 2, row: 1].state = .space(.light)
        grid[column: 1, row: 2].state = .space(.light)
        grid[column: 0, row: 2].state = .space(.marker)

        let sut = LightUpGridPrinter(bufferForGrid: grid)
        sut.target = target
        sut.printGrid(grid: grid)

        #expect(
            target.buffer ==
            """
            ╭───┬───┬───┬───┬───╮
            │   │ ◌ │ ▪ │   │   │
            ├───▗▄▄▄▖───▗▄▄▄▖───┤
            │ ◌ ▐█4█▌ ◌ ▐███▌   │
            ├───▝▀▀▀▚▄▄▄▞▀▀▀▘───┤
            │ ▪ │ ◌ ▐█3█▌   │   │
            ├───▗▄▄▄▞▀▀▀▚▄▄▄▖───┤
            │   ▐█3█▌   ▐███▌   │
            ├───▝▀▀▀▘───▝▀▀▀▘───┤
            │   │   │   │   │   │
            ╰───┴───┴───┴───┴───╯


            """
        )
    }
}
