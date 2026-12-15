import Testing

@testable import LightUpSolver

struct LightUpGridGeneratorTests {
    @Test
    func initFromGameId() throws {
        let s = LightUpTile(state: .space(.empty))
        let b = LightUpTile(state: .wall())

        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/lightup.html#5x5:f4aBc3c3aBf
        let sut = try LightUpGridGenerator(gameId: "5x5:f4aBc3c3aBf")

        let result = sut.grid

        #expect(result.columns == 5)
        #expect(result.rows == 5)
        #expect(result.tiles == [
            [s, s, s, s, s],
            [s, 4, s, 3, s],
            [s, s, 3, s, s],
            [s, b, s, b, s],
            [s, s, s, s, s],
        ])
    }
}
