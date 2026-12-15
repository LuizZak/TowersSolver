import Testing

@testable import LoopySolver

struct BaseLoopyGridGeneratorTests {
    @Test
    func generateHintsString() {
        let faceCount = LoopyGreatHexagonGridGenerator.faceCountForGrid(width: 3, height: 3)
        let sut = BaseLoopyGridGenerator(facesCount: faceCount)
        sut.hints = [
            0: 5,
            1: 1,
            4: 2,
            6: 2,
            7: 1,
            10: 5,
            13: 2,
            15: 1,
            17: 1,
            18: 3,
            22: 2,
            25: 2,
            27: 2,
            28: 1,
            29: 3,
            30: 3,
            32: 3,
        ]

        #expect(sut.generateHintsString() == "51b2a21b5b2a1a13c2b2a2133a3")
    }

    @Test
    func generateHintsString_longGaps() {
        let sut = BaseLoopyGridGenerator(facesCount: 50)
        sut.hints = [
            0: 1,
            2: 5,
            12: 20,
            40: 1,
        ]

        #expect(sut.generateHintsString() == "1a5iKza1i")
    }

    @Test
    func loadHints() throws {
        let faceCount = LoopyGreatHexagonGridGenerator.faceCountForGrid(width: 3, height: 3)
        let sut = BaseLoopyGridGenerator(facesCount: faceCount)
        try sut.loadHints(from: "51b2a21b5b2a1a13c2b2a2133a3")

        #expect(sut.hints == [
            0: 5,
            1: 1,
            4: 2,
            6: 2,
            7: 1,
            10: 5,
            13: 2,
            15: 1,
            17: 1,
            18: 3,
            22: 2,
            25: 2,
            27: 2,
            28: 1,
            29: 3,
            30: 3,
            32: 3,
        ])
    }

    @Test
    func loadHints_longGaps() throws {
        let sut = BaseLoopyGridGenerator(facesCount: 50)
        try sut.loadHints(from: "1a5iKza1i")

        #expect(sut.hints == [
            0: 1,
            2: 5,
            12: 20,
            40: 1,
        ])
    }
}
