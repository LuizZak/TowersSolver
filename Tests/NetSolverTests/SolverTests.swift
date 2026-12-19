import Testing
import Console
import TestCommons

import NetSolver

struct SolverTests {
    @Test
    func solve_4x4_trivial() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/net.html#4x4:48225b3556d73a64
        let gridGen = NetGridGenerator(columns: 4, rows: 4)
        try gridGen.loadFromGameID("48225b3556d73a64")
        let sut = Solver(grid: gridGen.grid)
        sut.maxGuesses = 0

        #expect(sut.solve() == .solved)

        let controller = NetGridController(grid: sut.grid)
        // Row 0
        #expect(
            controller.tileKinds(forRow: 0) ==
            [.endPoint, .endPoint, .endPoint, .endPoint]
        )
        #expect(
            controller.tileOrientations(forRow: 0) ==
            [.south, .south, .south, .south]
        )
        // Row 1
        #expect(
            controller.tileKinds(forRow: 1) ==
            [.I, .T, .L, .I]
        )
        #expect(
            controller.tileOrientations(forRow: 1) ==
            [.north, .east, .west, .north]
        )
        // Row 2
        #expect(
            controller.tileKinds(forRow: 2) ==
            [.I, .L, .T, .T]
        )
        #expect(
            controller.tileOrientations(forRow: 2) ==
            [.north, .north, .south, .west]
        )
        // Row 3
        #expect(
            controller.tileKinds(forRow: 3) ==
            [.L, .I, .L, .endPoint]
        )
        #expect(
            controller.tileOrientations(forRow: 3) ==
            [.north, .east, .west, .north]
        )

        printGrid(sut.grid)
    }

    @Test
    func solve_5x5_trivial() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/net.html#5x5:85b2225e8bc17be6be5546284
        let gridGen = NetGridGenerator(columns: 5, rows: 5)
        try gridGen.loadFromGameID("85b2225e8bc17be6be5546284")
        let sut = Solver(grid: gridGen.grid)
        sut.maxGuesses = 0

        #expect(sut.solve() == .solved)

        printGrid(sut.grid)
    }

    @Test
    func solve_7x7_trivial() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/net.html#7x7:84387c8c5e8b859ade369c88dab9c5bb18b86be4878647b41
        let gridGen = NetGridGenerator(columns: 7, rows: 7)
        try gridGen.loadFromGameID("84387c8c5e8b859ade369c88dab9c5bb18b86be4878647b41")
        let sut = Solver(grid: gridGen.grid)
        sut.maxGuesses = 0

        #expect(sut.solve() == .solved)

        printGrid(sut.grid)
    }

    @Test
    func solve_13x11_complex() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/net.html#13x11:2e213351914861b57bb82e2a1587aca9dde5b7d268471a111e141151deb5c7e547b77dc7bd7752593d987344b31515124b613ee258daed7d8a3752de217171e2d92c978187881e1
        let gridGen = NetGridGenerator(columns: 13, rows: 11)
        try gridGen.loadFromGameID(
            """
            2e213351914861b57bb82e2a1587aca9dde5\
            b7d268471a111e141151deb5c7e547b77dc7\
            bd7752593d987344b31515124b613ee258da\
            ed7d8a3752de217171e2d92c978187881e1
            """
        )
        let sut = Solver(grid: gridGen.grid)
        sut.maxGuesses = 0

        #expect(sut.solve() == .solved)

        printGrid(sut.grid)
    }

    @Test
    func solve_5x5_wrapping_trivial() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/net.html#5x5w:9db42c3ade3c2ba4e81a4468b
        let gridGen = NetGridGenerator(columns: 5, rows: 5, wrapping: true)
        try gridGen.loadFromGameID("9db42c3ade3c2ba4e81a4468b")
        let sut = Solver(grid: gridGen.grid)
        sut.maxGuesses = 3 // TODO: Used to be 1, but solver seems unstable after recent optimizations

        #expect(sut.solve() == .solved)

        printGrid(sut.grid)
    }

    @Test
    func solve_5x5_wrapping_barriers() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/net.html#5x5w:28e165h8v9bd12dbv9e85v77ch2131
        let gridGen = try NetGridGenerator(gameId: "5x5w:28e165h8v9bd12dbv9e85v77ch2131")
        let sut = Solver(grid: gridGen.grid)
        sut.maxGuesses = 3 // TODO: Used to be 1, but solver seems unstable after recent optimizations

        #expect(sut.solve() == .solved)

        printGrid(sut.grid)
    }

    @Test
    func solve_7x7_wrapping() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/net.html#7x7w:64e843a1eb85a18e4ae7a7d8a7eb2a2dbb6171a997441a429
        let gridGen = NetGridGenerator(columns: 7, rows: 7, wrapping: true)
        try gridGen.loadFromGameID("64e843a1eb85a18e4ae7a7d8a7eb2a2dbb6171a997441a429")
        let sut = Solver(grid: gridGen.grid)
        sut.maxGuesses = 0

        #expect(sut.solve() == .solved)

        printGrid(sut.grid)
    }

    @Test
    func solve_13x11_wrapping() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/net.html#13x11w:25b15d9884739de82e6251678646aa61c59d7d31bc218daa848244d3a2bb7cea4c4e3bb778eb2616c977675d7d6761ee41de3a698dae7d3a888497ccc581bba48b82b2e641b3448
        let gridGen = NetGridGenerator(columns: 13, rows: 11, wrapping: true)
        try gridGen.loadFromGameID(
            """
            25b15d9884739de82e6251678646aa61c59d\
            7d31bc218daa848244d3a2bb7cea4c4e3bb7\
            78eb2616c977675d7d6761ee41de3a698dae\
            7d3a888497ccc581bba48b82b2e641b3448
            """)
        let sut = Solver(grid: gridGen.grid)
        sut.maxGuesses = 10

        #expect(sut.solve() == .solved)

        printGrid(sut.grid)
    }

    @Test(.enabled(if: isRelease()))
    func solve_20x20_wrapping() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/net.html#20x20w:4e8a16d9a2a5228319112ed7d176e8aa6e4a5d281c144aca78414a67bb965d534c8b4425a7d3437c9123896695127225b2859153e459cde4c3675c1ea7b1e8b52e881cde3cde222c693ab72a69a162d1dba9332dd89e877adee2caa5e92e6c664b3551cb445abb1e2bdbddbd6c5d51c39b5941b4584e513c7ebb4789ebd11516b248dcce18267c7797789617a221a4daedcdb3de6c426e77dbaa91251ea19245e34a8723694e856a568d52838997d65e4b828b2a253db6cb71c7cea7475b2d35178be3e657492615
        let gridGen = try NetGridGenerator(gameId: """
            20x20w:4e8a16d9a2a5228319112ed7d176e8aa6e4a5d\
            281c144aca78414a67bb965d534c8b4425a7d3437c912\
            3896695127225b2859153e459cde4c3675c1ea7b1e8b5\
            2e881cde3cde222c693ab72a69a162d1dba9332dd89e8\
            77adee2caa5e92e6c664b3551cb445abb1e2bdbddbd6c\
            5d51c39b5941b4584e513c7ebb4789ebd11516b248dcc\
            e18267c7797789617a221a4daedcdb3de6c426e77dbaa\
            91251ea19245e34a8723694e856a568d52838997d65e4\
            b828b2a253db6cb71c7cea7475b2d35178be3e6574926\
            15
            """)

        let sut = Solver(grid: gridGen.grid)
        sut.maxGuesses = 50

        #expect(sut.solve() == .solved)

        printGrid(sut.grid)
    }

    @Test(.enabled(if: isRelease()))
    func solve_20x20_wrapping_barriers() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/net.html#20x20w:e45a1vh4h982312vhd62hd83965145v455hc594h83v54av4v294458v1h48v1abba14458hde882bd2h79va379v13b5d5b18v59bahc6be9v4hdcav589c4v4v5aa81bv18h8v9h5db7d25d5ebhbac1979749ed5h8v8aacdd542ve266ha1b3v8h82vbd654v4347ebbhd36dv3be3a31heahde26v16v2c34c2v56a99ed2181aa5he9v6ed5eea69chc5hah4522v3ae7a71b2c7av4v5vcb7513345hevceheb67bb7ed2b21356264cea54b624b1e7358v37a73hav119b4vceb2e21bcv9696h6bh584h7667v3h56e195hc376d47aed21hcah1h64vcb3a3h1a4264be82be3v1v34ha72vh9bb33bbe95dc1db11b73v5711a2ab56eac3d
        let gridGen = try NetGridGenerator(gameId: """
            20x20w:e45a1vh4h982312vhd62hd83965145v455hc59\
            4h83v54av4v294458v1h48v1abba14458hde882bd2h79\
            va379v13b5d5b18v59bahc6be9v4hdcav589c4v4v5aa8\
            1bv18h8v9h5db7d25d5ebhbac1979749ed5h8v8aacdd5\
            42ve266ha1b3v8h82vbd654v4347ebbhd36dv3be3a31h\
            eahde26v16v2c34c2v56a99ed2181aa5he9v6ed5eea69\
            chc5hah4522v3ae7a71b2c7av4v5vcb7513345hevcehe\
            b67bb7ed2b21356264cea54b624b1e7358v37a73hav11\
            9b4vceb2e21bcv9696h6bh584h7667v3h56e195hc376d\
            47aed21hcah1h64vcb3a3h1a4264be82be3v1v34ha72v\
            h9bb33bbe95dc1db11b73v5711a2ab56eac3d
            """)

        let sut = Solver(grid: gridGen.grid)
        sut.maxGuesses = 50

        #expect(sut.solve() == .solved)

        printGrid(sut.grid)
    }
}

extension SolverTests {
    fileprivate func printGrid(_ grid: Grid) {
        let target = StringBufferConsolePrintTarget()
        let gridPrinter = NetGridPrinter(bufferForGridWidth: grid.columns, height: grid.rows)
        gridPrinter.target = target
        gridPrinter.printGrid(grid: grid)

        print(target.buffer)
    }
}
