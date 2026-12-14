import XCTest

@testable import LoopySolver

class LoopyGreatHexagonGridGeneratorTests: XCTestCase {
    func testGenerate() {
        let sut = LoopyGreatHexagonGridGenerator(width: 4, height: 4)
        sut.setHint(faceIndex: 0, hint: 2)
        sut.setHint(faceIndex: 7, hint: 3)
        sut.setHint(faceIndex: 9, hint: 2)

        let grid = sut.generate()

        LoopyGridPrinter(bufferWidth: 90, bufferHeight: 60).printGrid(grid: grid)
    }

    func testFaceCount() {
        let expectedCountIterations = [
            67, 87, 107, 127, 147, 167, 87, 113, 139, 165, 191, 217, 107, 139,
            171, 203, 235, 267, 127, 165, 203, 241, 279, 317, 147, 191, 235, 279,
            323, 367, 167, 217, 267, 317, 367, 417,
        ]
        let makeCount = LoopyGreatHexagonGridGenerator.faceCountForGrid

        // Basic tests
        XCTAssertEqual(makeCount(0, 0), 0)
        XCTAssertEqual(makeCount(1, 0), 0)
        XCTAssertEqual(makeCount(1, 1), 1)
        XCTAssertEqual(makeCount(2, 1), 3)
        XCTAssertEqual(makeCount(2, 2), 11)
        XCTAssertEqual(makeCount(3, 2), 19)
        XCTAssertEqual(makeCount(3, 3), 33)
        XCTAssertEqual(makeCount(2, 3), 19)
        XCTAssertEqual(makeCount(4, 3), 47)
        XCTAssertEqual(makeCount(4, 5), 87)

        // Wide-range tests
        var sizeIterator = expectedCountIterations.makeIterator()
        outerLoop: for h in 4..<10 {
            for w in 4..<10 {
                guard let expected = sizeIterator.next() else {
                    XCTFail("Ran out of sizes to compare before end of iterations")
                    break outerLoop
                }
                let size = makeCount(w, h)

                if size != expected {
                    XCTFail(
                        "Expected \(w)x\(h) to be \(expected), but found \(size): \(size - expected) difference"
                    )
                }
            }
        }
    }

    func testLoadHints3x3() throws {
        let gen = LoopyGreatHexagonGridGenerator(width: 3, height: 3)
        try gen.loadHints(from: "51b2a21b5b2a1a13c2b2a2133a3")

        XCTAssertEqual(gen.hints, [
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

    func testGenerateGameId3x3() {
        let gen = LoopyGreatHexagonGridGenerator(width: 3, height: 3)
        gen.hints = [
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
        let result = gen.generateGameId()

        XCTAssertEqual(result, "3x3t5:51b2a21b5b2a1a13c2b2a2133a3")
    }
}
