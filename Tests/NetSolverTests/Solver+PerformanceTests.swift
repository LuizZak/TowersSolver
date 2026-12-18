import Testing
import TestCommons

import NetSolver

@Suite(.serialized)
struct Solver_PerformanceTests {
    @Test
    func solve_4x4_performance() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/net.html#4x4:48225b3556d73a64
        let gridGen = NetGridGenerator(columns: 4, rows: 4)
        try gridGen.loadFromGameID("48225b3556d73a64")

        measure(releaseOnly: true) {
            let sut = Solver(grid: gridGen.grid)
            sut.maxGuesses = 0

            _ = sut.solve()
        }
    }

    @Test
    func solve_5x5_performance() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/net.html#5x5:85b2225e8bc17be6be5546284
        let gridGen = NetGridGenerator(columns: 5, rows: 5)
        try gridGen.loadFromGameID("85b2225e8bc17be6be5546284")

        measure(releaseOnly: true) {
            let sut = Solver(grid: gridGen.grid)
            sut.maxGuesses = 0

            _ = sut.solve()
        }
    }

    @Test
    func solve_7x7_performance() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/net.html#7x7:84387c8c5e8b859ade369c88dab9c5bb18b86be4878647b41
        let gridGen = NetGridGenerator(columns: 7, rows: 7)
        try gridGen.loadFromGameID("84387c8c5e8b859ade369c88dab9c5bb18b86be4878647b41")

        measure(releaseOnly: true) {
            let sut = Solver(grid: gridGen.grid)
            sut.maxGuesses = 0

            _ = sut.solve()
        }
    }

    @Test
    func solve_13x11_performance() throws {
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

        measure(releaseOnly: true) {
            let sut = Solver(grid: gridGen.grid)
            sut.maxGuesses = 10

            _ = sut.solve()
        }
    }

    @Test
    func solve_20x20_performance() throws {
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

        measure(releaseOnly: true) {
            let sut = Solver(grid: gridGen.grid)
            sut.maxGuesses = 49

            _ = sut.solve()
        }
    }
}
