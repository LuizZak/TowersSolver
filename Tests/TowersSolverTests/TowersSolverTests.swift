//
//  TowersSolverTests.swift
//  TowersSolver
//
//  Created by Luiz Fernando Silva on 14/10/17.
//

import TowersSolver
import Testing

struct TowersSolverTests {
    @Test
    func resetToAllPossible() {
        var grid = Grid(size: 5)
        grid.resetHints(toAllPossible: true)

        assertTrue(grid.cells.reduce(true, { $0 && ($1.hints == [1, 2, 3, 4, 5]) }))
    }

    @Test
    func isConsistent() {
        var grid = Grid(size: 3)

        grid.visibilities.top = [2, 2, 1]
        grid.visibilities.left = [2, 2, 1]
        grid.visibilities.right = [1, 2, 3]
        grid.visibilities.bottom = [1, 2, 3]

        grid.markSolved(x: 0, y: 0, height: 2)
        grid.markSolved(x: 1, y: 0, height: 1)
        grid.markSolved(x: 2, y: 0, height: 3)
        grid.markSolved(x: 0, y: 1, height: 1)
        grid.markSolved(x: 1, y: 1, height: 3)
        grid.markSolved(x: 2, y: 1, height: 2)
        grid.markSolved(x: 0, y: 2, height: 3)
        grid.markSolved(x: 1, y: 2, height: 2)
        grid.markSolved(x: 2, y: 2, height: 1)

        let solver = Solver(grid: grid)

        assertTrue(solver.isConsistent(), "solver.isConsistent()")
        assertTrue(!solver.hasEmptySolutionCells(), "!solver.hasEmptySolutionCells()")

        // Flip all visibilities over.
        // Grid should still be valid, but now since tower visibilities do not
        // match the grid heights, the board should be considered inconsistent.
        (solver.grid.visibilities.top, solver.grid.visibilities.bottom) =
            (solver.grid.visibilities.bottom, solver.grid.visibilities.top)

        assertTrue(!solver.isConsistent(), "!solver.isConsistent()")
    }

    @Test
    func isConsistentWithNonSolvedGrid() {
        var grid = Grid(size: 3)

        grid.visibilities.top = [2, 2, 1]
        grid.visibilities.left = [2, 2, 1]
        grid.visibilities.right = [1, 2, 3]
        grid.visibilities.bottom = [1, 2, 3]

        // Missing this cell to make board unsolved
        // grid.markSolved(x: 0, y: 0, height: 2)
        grid.markSolved(x: 1, y: 0, height: 1)
        grid.markSolved(x: 2, y: 0, height: 3)
        grid.markSolved(x: 0, y: 1, height: 1)
        grid.markSolved(x: 1, y: 1, height: 3)
        grid.markSolved(x: 2, y: 1, height: 2)
        grid.markSolved(x: 0, y: 2, height: 3)
        grid.markSolved(x: 1, y: 2, height: 2)
        grid.markSolved(x: 2, y: 2, height: 1)

        let solver = Solver(grid: grid)

        assertTrue(solver.isConsistent(), "solver.isConsistent()")
        assertTrue(solver.hasEmptySolutionCells(), "solver.hasEmptySolutionCells()")

        // Create a duplicated number in the unsolved columns
        solver.grid.markSolved(x: 0, y: 1, height: 3)

        assertTrue(!solver.isConsistent(), "!solver.isConsistent()")
    }

    /// Tests a rather trivial solve that works with no need for complex steps.
    @Test
    func trivialSolve() {
        var grid = Grid(size: 3)

        grid.visibilities.top = [2, 2, 1]
        grid.visibilities.left = [2, 2, 1]
        grid.visibilities.right = [1, 2, 3]
        grid.visibilities.bottom = [1, 2, 3]

        let solver = Solver(grid: grid)
        solver.fillHints()
        solver.runTrivialStep()

        GridPrinter.printGrid(grid: solver.grid)

        assertTrue(solver.grid.isSolved, "solver.grid.isSolved")
        assertTrue(solver.isConsistent(), "solver.isConsistent()")
        assertTrue(!solver.hasEmptySolutionCells(), "!solver.hasEmptySolutionCells()")

        assertEqual(
            solver.grid.cells.solutionHeights(),
            [
                2, 1, 3,
                1, 3, 2,
                3, 2, 1,
            ]
        )
    }

    /// Tests the same trivial board as above, but with just enough hints to make
    /// the puzzle unambiguous, then test how smart the trivial steps can be.
    @Test
    func trivialSolveIncompleteHints() {
        var grid = Grid(size: 3)

        grid.visibilities.top = [0, 2, 0]
        grid.visibilities.left = [2, 0, 0]
        grid.visibilities.right = [1, 0, 0]
        grid.visibilities.bottom = [0, 2, 0]

        let solver = Solver(grid: grid)
        solver.fillHints()
        solver.runTrivialStep()

        GridPrinter.printGrid(grid: solver.grid)

        assertTrue(solver.grid.isSolved, "solver.grid.isSolved")
        assertTrue(solver.isConsistent(), "solver.isConsistent()")
        assertTrue(!solver.hasEmptySolutionCells(), "!solver.hasEmptySolutionCells()")

        assertEqual(
            solver.grid.cells.solutionHeights(),
            [
                2, 1, 3,
                1, 3, 2,
                3, 2, 1,
            ]
        )
    }

    /// Tests a simple solve attempt with no backtracking required
    @Test
    func simpleSolve() {
        var grid = Grid(size: 5)

        grid.visibilities.top = [0, 4, 1, 0, 0]
        grid.visibilities.left = [0, 0, 0, 0, 4]
        grid.visibilities.right = [0, 0, 0, 0, 1]
        grid.visibilities.bottom = [4, 0, 3, 0, 0]

        let solver = Solver(grid: grid)
        solver.maxGuessAttempts = 0
        solver.solve()

        let printer = GridPrinter(bufferWidth: 80, bufferHeight: 30)
        printer.printGrid(grid: solver.grid)

        assertTrue(solver.grid.isSolved, "solver.grid.isSolved")
        assertTrue(solver.isConsistent(), "solver.isConsistent()")
        assertTrue(!solver.hasEmptySolutionCells(), "!solver.hasEmptySolutionCells()")

        assertEqual(
            solver.grid.cells.solutionHeights(),
            [
                4, 1, 5, 2, 3,
                5, 2, 3, 1, 4,
                3, 4, 1, 5, 2,
                2, 5, 4, 3, 1,
                1, 3, 2, 4, 5,
            ]
        )
    }

    /// Tests a more complicated solve attempt with backtracking/guessing required
    @Test
    func complexSolve() {
        var grid = Grid(size: 6)

        grid.visibilities.top = [3, 4, 3, 0, 0, 1]
        grid.visibilities.left = [3, 0, 1, 2, 0, 0]
        grid.visibilities.right = [0, 2, 3, 0, 0, 0]
        grid.visibilities.bottom = [2, 0, 0, 4, 0, 0]

        grid.markSolved(x: 2, y: 5, height: 2)

        let solver = Solver(grid: grid)
        solver.solve()

        GridPrinter.printGrid(grid: solver.grid)

        assertTrue(solver.grid.isSolved, "solver.grid.isSolved")
        assertTrue(solver.isConsistent(), "solver.isConsistent()")
        assertTrue(!solver.hasEmptySolutionCells(), "!solver.hasEmptySolutionCells()")

        assertEqual(
            solver.grid.cells.solutionHeights(),
            [
                3, 2, 1, 5, 4, 6,
                5, 3, 4, 6, 1, 2,
                6, 4, 3, 2, 5, 1,
                2, 1, 6, 4, 3, 5,
                1, 6, 5, 3, 2, 4,
                4, 5, 2, 1, 6, 3,
            ]
        )
    }

    @Test
    func veryComplexSolve() {
        // This one is a bit bonkers to solve. Takes the solver two guess moves
        // before properly solving the puzzle.

        var grid = Grid(size: 8)

        grid.visibilities.top = [0, 0, 3, 1, 5, 0, 0, 4]
        grid.visibilities.left = [3, 3, 2, 1, 0, 4, 0, 3]
        grid.visibilities.right = [0, 0, 0, 3, 3, 0, 4, 0]
        grid.visibilities.bottom = [0, 0, 1, 4, 0, 2, 0, 0]

        grid.markSolved(x: 5, y: 0, height: 3)
        grid.markSolved(x: 0, y: 2, height: 4)
        grid.markSolved(x: 6, y: 2, height: 3)
        grid.markSolved(x: 2, y: 3, height: 4)
        grid.markSolved(x: 1, y: 4, height: 1)
        grid.markSolved(x: 7, y: 4, height: 4)
        grid.markSolved(x: 2, y: 5, height: 6)
        grid.markSolved(x: 7, y: 6, height: 2)
        grid.markSolved(x: 1, y: 7, height: 5)
        grid.markSolved(x: 4, y: 7, height: 1)

        let solver = Solver(grid: grid)
        solver.solve()

        GridPrinter.printGrid(grid: solver.grid)

        assertTrue(solver.grid.isSolved, "solver.grid.isSolved")
        assertTrue(solver.isConsistent(), "solver.isConsistent()")
        assertTrue(!solver.hasEmptySolutionCells(), "!solver.hasEmptySolutionCells()")

        assertEqual(
            solver.grid.cells.solutionHeights(),
            [
                5, 6, 2, 8, 4, 3, 7, 1,
                6, 4, 7, 1, 3, 2, 8, 5,
                4, 8, 1, 6, 2, 5, 3, 7,
                8, 3, 4, 7, 5, 1, 2, 6,
                7, 1, 3, 2, 6, 8, 5, 4,
                3, 2, 6, 5, 7, 4, 1, 8,
                1, 7, 5, 3, 8, 6, 4, 2,
                2, 5, 8, 4, 1, 7, 6, 3,
            ]
        )
    }

    @Test
    func solve_9x9_extreme() throws {
        let gen = try GridGenerator(gameId: "9:3/4//1///3/5/5/3///2//2/4///3/2//2/4/1///5///3/4/3///2/,d3f1f2n7g2i6_8c3h8a7a5f1d")

        let solver = Solver(grid: gen.grid)
        solver.solve()

        GridPrinter.printGrid(grid: solver.grid)

        assertTrue(solver.grid.isSolved)
        assertTrue(solver.isConsistent())
        assertTrue(!solver.hasEmptySolutionCells())

        assertEqual(
            solver.grid.cells.solutionHeights(),
            [
                6, 2, 7, 9, 3, 8, 4, 1, 5,
                5, 3, 1, 4, 9, 7, 8, 2, 6,
                2, 8, 4, 7, 5, 9, 3, 6, 1,
                8, 1, 9, 5, 6, 4, 7, 3, 2,
                4, 7, 6, 1, 8, 2, 9, 5, 3,
                9, 5, 2, 3, 4, 1, 6, 8, 7,
                7, 9, 3, 6, 2, 5, 1, 4, 8,
                1, 6, 8, 2, 7, 3, 5, 9, 4,
                3, 4, 5, 8, 1, 6, 2, 7, 9,
            ]
        )
    }

    // MARK: - Test internals

    private func assertTrue(
        _ value: Bool,
        _ description: Comment? = nil,
        sourceLocation: SourceLocation = #_sourceLocation
    ) {
        #expect(value, description, sourceLocation: sourceLocation)
    }

    private func assertEqual<T: Equatable>(
        _ actual: T,
        _ expected: T,
        sourceLocation: SourceLocation = #_sourceLocation
    ) {
        #expect(actual == expected, sourceLocation: sourceLocation)
    }
}
