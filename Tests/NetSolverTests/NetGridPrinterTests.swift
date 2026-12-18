import Console
import NetSolver
import Testing

struct NetGridPrinterTests {
    private var target: StringBufferConsolePrintTarget

    init() {
        target = StringBufferConsolePrintTarget()
    }

    @Test
    func printGrid5x5() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/net.html#5x5:4d63229e74cebbc553e521822
        let gen = NetGridGenerator(columns: 5, rows: 5)
        try gen.loadFromGameID("4d63229e74cebbc553e521822")
        let sut = NetGridPrinter(bufferWidth: 42, bufferHeight: 22)
        sut.target = target
        sut.printGrid(grid: gen.grid)

        #expect(
            target.buffer ==
            """
            ╭───────┬───────┬───┬───┬───┬───┬───┬───╮
            │       │       │   │   │   │   │   │   │
            ├───■   ├───┬───┼───╯   │   ╰───┤   ■   │
            │       │   │   │       │       │       │
            ├───┬───┼───┴───┼───┬───┼───┬───┼───────┤
            │   │   │       │   │   │   │   │       │
            │   ■   │   ╭───┼───┤   ├───┴───┼───■   │
            │       │   │   │   │   │       │       │
            ├───────┼───┼───┼───┼───┼───┬───┼───────┤
            │       │   │   │   │   │   │   │       │
            ├───╮   ├───┤   │   ■───┤   ├───┼───╮   │
            │   │   │   │   │   │   │   │   │   │   │
            ├───┴───┼───┴───┼───┼───┼───┼───┼───┴───┤
            │       │       │   │   │   │   │       │
            ├───────┼───────┤   ╰───┼───┤   ├───────┤
            │       │       │       │   │   │       │
            ├───┬───┼───────┼───────┼───┼───┼───┬───┤
            │   │   │       │       │   │   │   │   │
            │   ■   │   ■───┤   ■   │   ■   │   ■   │
            │       │       │   │   │       │       │
            ╰───────┴───────┴───┴───┴───────┴───────╯


            """
        )
    }
}
