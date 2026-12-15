import Testing
import TestCommons

@testable import PatternSolver

struct PatternGridGeneratorTests {
    @Test
    func parseGameId_10x10() throws {
        let sut = try makeSut("10x10:4.3/4.3/1.1.1/3/1.2/6/3.2/2.3.1/5/5/2.4/2.3/2.2/3.1/3/8/1.3/4.3/2.2/2.3")

        let grid = sut.grid

        #expect(sut.columns == 10)
        #expect(sut.rows == 10)
        #expect(grid.columns == 10)
        #expect(grid.rows == 10)
        #expect(grid.hints == [
            // Columns
            .init(runs: [4, 3]),
            .init(runs: [4, 3]),
            .init(runs: [1, 1, 1]),
            .init(runs: [3]),
            .init(runs: [1, 2]),
            .init(runs: [6]),
            .init(runs: [3, 2]),
            .init(runs: [2, 3, 1]),
            .init(runs: [5]),
            .init(runs: [5]),
            // Rows
            .init(runs: [2, 4]),
            .init(runs: [2, 3]),
            .init(runs: [2, 2]),
            .init(runs: [3, 1]),
            .init(runs: [3]),
            .init(runs: [8]),
            .init(runs: [1, 3]),
            .init(runs: [4, 3]),
            .init(runs: [2, 2]),
            .init(runs: [2, 3]),
        ])
    }

    @Test
    func parseGameId_gridSquareSyntax_2x2() throws {
        let sut = try makeSut("2:1/1/1/1")

        let grid = sut.grid

        #expect(sut.columns == 2)
        #expect(sut.rows == 2)
        #expect(grid.columns == 2)
        #expect(grid.rows == 2)
        #expect(grid.hints == [
            // Columns
            .init(runs: [1]),
            .init(runs: [1]),
            // Rows
            .init(runs: [1]),
            .init(runs: [1]),
        ])
    }

    @Test
    func parseGameId_hintMatchesGridSize_doesNotThrowError() throws {
        expectNoThrow(try makeSut("2:2/1/1/1"))
    }

    @Test
    func parseGameId_hintsExceedGridSize_throwsError() {
        expectThrows(try makeSut("2:3/1/1/1"))   // Run too large
        expectThrows(try makeSut("2:1.1/1/1/1")) // Not enough space between hints
    }

    @Test
    func parseGameId_notEnoughHints_throwsError() {
        expectThrows(try makeSut("2:1/1"))
    }

    @Test
    func parseGameId_tooManyHints_throwsError() {
        expectThrows(try makeSut("2:1/1/1/1/1/1"))
    }

    @Test
    func parseGameId_missingNumberAfterPeriod_throwsError() {
        expectThrows(try makeSut("2:1/1/1/1/1/1."))
    }

    // MARK: Test internals

    private func makeSut(_ gameId: String) throws -> PatternGridGenerator {
        try PatternGridGenerator(gameId: gameId)
    }
}
