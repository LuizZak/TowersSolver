import XCTest

@testable import NetSolver

class NetGridGeneratorTests: XCTestCase {
    func testLoadFromGameID() {
        let sut = NetGridGenerator(columns: 5, rows: 5)
        sut.loadFromGameID("91424547aadcaec8ded14c8e3")
        let controller = NetGridController(grid: sut.grid)

        // Row 0
        XCTAssertEqual(
            controller.tileOrientations(forRow: 0),
            [.east, .east, .west, .north, .west]
        )
        XCTAssertEqual(
            controller.tileKinds(forRow: 0),
            [.L, .endPoint, .endPoint, .endPoint, .endPoint]
        )
        // Row 1
        XCTAssertEqual(
            controller.tileOrientations(forRow: 1),
            [.east, .west, .north, .north, .north]
        )
        XCTAssertEqual(
            controller.tileKinds(forRow: 1),
            [.I, .endPoint, .T, .I, .I]
        )
        // Row 2
        XCTAssertEqual(
            controller.tileOrientations(forRow: 2),
            [.south, .south, .north, .west, .south]
        )
        XCTAssertEqual(
            controller.tileKinds(forRow: 2),
            [.T, .L, .I, .T, .L]
        )
        // Row 3
        XCTAssertEqual(
            controller.tileOrientations(forRow: 3),
            [.south, .south, .west, .south, .east]
        )
        XCTAssertEqual(
            controller.tileKinds(forRow: 3),
            [.endPoint, .T, .T, .T, .endPoint]
        )
        // Row 4
        XCTAssertEqual(
            controller.tileOrientations(forRow: 4),
            [.west, .south, .south, .west, .north]
        )
        XCTAssertEqual(
            controller.tileKinds(forRow: 4),
            [.endPoint, .L, .endPoint, .T, .L]
        )
    }

    // TODO: Add support for barriers
    func testLoadFromGameID_skipsBarriers() {
        let sut = NetGridGenerator(columns: 5, rows: 5)
        sut.loadFromGameID("91424h547aavdcahevc8ded1h4c8e3")
        let controller = NetGridController(grid: sut.grid)

        // Row 0
        XCTAssertEqual(
            controller.tileOrientations(forRow: 0),
            [.east, .east, .west, .north, .west]
        )
        XCTAssertEqual(
            controller.tileKinds(forRow: 0),
            [.L, .endPoint, .endPoint, .endPoint, .endPoint]
        )
        // Row 1
        XCTAssertEqual(
            controller.tileOrientations(forRow: 1),
            [.east, .west, .north, .north, .north]
        )
        XCTAssertEqual(
            controller.tileKinds(forRow: 1),
            [.I, .endPoint, .T, .I, .I]
        )
        // Row 2
        XCTAssertEqual(
            controller.tileOrientations(forRow: 2),
            [.south, .south, .north, .west, .south]
        )
        XCTAssertEqual(
            controller.tileKinds(forRow: 2),
            [.T, .L, .I, .T, .L]
        )
        // Row 3
        XCTAssertEqual(
            controller.tileOrientations(forRow: 3),
            [.south, .south, .west, .south, .east]
        )
        XCTAssertEqual(
            controller.tileKinds(forRow: 3),
            [.endPoint, .T, .T, .T, .endPoint]
        )
        // Row 4
        XCTAssertEqual(
            controller.tileOrientations(forRow: 4),
            [.west, .south, .south, .west, .north]
        )
        XCTAssertEqual(
            controller.tileKinds(forRow: 4),
            [.endPoint, .L, .endPoint, .T, .L]
        )
    }

    func testEdgePortsFromEncoded_zero() {
        assertEdgePortsFromEncoded(0, expected: [])
    }

    func testEdgePortsFromEncoded_singular() {
        assertEdgePortsFromEncoded(
            EncodedTileConstants.upBitCode,
            expected: [.top]
        )
        assertEdgePortsFromEncoded(
            EncodedTileConstants.leftBitCode,
            expected: [.left]
        )
        assertEdgePortsFromEncoded(
            EncodedTileConstants.rightBitCode,
            expected: [.right]
        )
        assertEdgePortsFromEncoded(
            EncodedTileConstants.downBitCode,
            expected: [.bottom]
        )
    }

    func testEdgePortsFromEncoded_composedTwo() {
        assertEdgePortsFromEncoded(
            EncodedTileConstants.upBitCode | EncodedTileConstants.rightBitCode,
            expected: [.top, .right]
        )
        assertEdgePortsFromEncoded(
            EncodedTileConstants.rightBitCode | EncodedTileConstants.downBitCode,
            expected: [.right, .bottom]
        )
        assertEdgePortsFromEncoded(
            EncodedTileConstants.downBitCode | EncodedTileConstants.leftBitCode,
            expected: [.bottom, .left]
        )
        assertEdgePortsFromEncoded(
            EncodedTileConstants.leftBitCode | EncodedTileConstants.upBitCode,
            expected: [.left, .top]
        )
    }

    func testEdgePortsFromEncoded_composedThree() {
        assertEdgePortsFromEncoded(
            EncodedTileConstants.leftBitCode | EncodedTileConstants.upBitCode
                | EncodedTileConstants.rightBitCode,
            expected: [.left, .top, .right]
        )
        assertEdgePortsFromEncoded(
            EncodedTileConstants.upBitCode | EncodedTileConstants.rightBitCode
                | EncodedTileConstants.downBitCode,
            expected: [.top, .right, .bottom]
        )
        assertEdgePortsFromEncoded(
            EncodedTileConstants.rightBitCode | EncodedTileConstants.downBitCode
                | EncodedTileConstants.leftBitCode,
            expected: [.right, .bottom, .left]
        )
        assertEdgePortsFromEncoded(
            EncodedTileConstants.downBitCode | EncodedTileConstants.leftBitCode
                | EncodedTileConstants.upBitCode,
            expected: [.bottom, .left, .top]
        )
    }

    func testEdgePortsFromEncoded_composedFour() {
        assertEdgePortsFromEncoded(
            EncodedTileConstants.leftBitCode
                | EncodedTileConstants.upBitCode
                | EncodedTileConstants.rightBitCode
                | EncodedTileConstants.downBitCode,
            expected: [.left, .top, .right, .bottom]
        )
    }

    func testTileFromEncoded_endPoint() throws {
        try assertTileFromEncoded(
            EncodedTileConstants.upBitCode,
            matchesKind: .endPoint,
            orientation: .north
        )
        try assertTileFromEncoded(
            EncodedTileConstants.rightBitCode,
            matchesKind: .endPoint,
            orientation: .east
        )
        try assertTileFromEncoded(
            EncodedTileConstants.downBitCode,
            matchesKind: .endPoint,
            orientation: .south
        )
        try assertTileFromEncoded(
            EncodedTileConstants.leftBitCode,
            matchesKind: .endPoint,
            orientation: .west
        )
    }

    func testTileFromEncoded_lineTile() throws {
        try assertTileFromEncoded(
            EncodedTileConstants.upBitCode | EncodedTileConstants.downBitCode,
            matchesKind: .I,
            orientation: .north
        )
        try assertTileFromEncoded(
            EncodedTileConstants.leftBitCode | EncodedTileConstants.rightBitCode,
            matchesKind: .I,
            orientation: .east
        )
    }

    func testTileFromEncoded_cornerTile() throws {
        try assertTileFromEncoded(
            EncodedTileConstants.upBitCode | EncodedTileConstants.rightBitCode,
            matchesKind: .L,
            orientation: .north
        )
        try assertTileFromEncoded(
            EncodedTileConstants.rightBitCode | EncodedTileConstants.downBitCode,
            matchesKind: .L,
            orientation: .east
        )
        try assertTileFromEncoded(
            EncodedTileConstants.downBitCode | EncodedTileConstants.leftBitCode,
            matchesKind: .L,
            orientation: .south
        )
        try assertTileFromEncoded(
            EncodedTileConstants.leftBitCode | EncodedTileConstants.upBitCode,
            matchesKind: .L,
            orientation: .west
        )
    }

    func testTileFromEncoded_tripleTile() throws {
        try assertTileFromEncoded(
            EncodedTileConstants.leftBitCode | EncodedTileConstants.upBitCode
                | EncodedTileConstants.rightBitCode,
            matchesKind: .T,
            orientation: .north
        )
        try assertTileFromEncoded(
            EncodedTileConstants.upBitCode | EncodedTileConstants.rightBitCode
                | EncodedTileConstants.downBitCode,
            matchesKind: .T,
            orientation: .east
        )
        try assertTileFromEncoded(
            EncodedTileConstants.rightBitCode | EncodedTileConstants.downBitCode
                | EncodedTileConstants.leftBitCode,
            matchesKind: .T,
            orientation: .south
        )
        try assertTileFromEncoded(
            EncodedTileConstants.downBitCode | EncodedTileConstants.leftBitCode
                | EncodedTileConstants.upBitCode,
            matchesKind: .T,
            orientation: .west
        )
    }
}

// MARK: - Assertion functions
extension NetGridGeneratorTests {
    fileprivate func assertTileFromEncoded(
        _ value: Int,
        matchesKind kind: Tile.Kind,
        orientation: Tile.Orientation,
        line: UInt = #line
    ) throws {

        let tile = try XCTUnwrap(NetGridGenerator.tileFromEncoded(value))

        XCTAssertEqual(tile.kind, kind, line: line)
        XCTAssertEqual(tile.orientation, orientation, line: line)
    }

    fileprivate func assertEdgePortsFromEncoded(
        _ value: Int,
        expected: Set<EdgePort>,
        line: UInt = #line
    ) {

        let ports = NetGridGenerator.edgePortsFromEncoded(value)

        XCTAssertEqual(Set(ports), expected, line: line)
    }
}

// Game ID loading tests
extension NetGridGeneratorTests {
    func testInitWithGameId() throws {
        let sut = try NetGridGenerator(gameId: "5x5:91424547aadcaec8ded14c8e3")

        let result = sut.grid

        let controller = NetGridController(grid: result)
        XCTAssertFalse(result.wrapping)
        // Row 0
        XCTAssertEqual(
            controller.tileOrientations(forRow: 0),
            [.east, .east, .west, .north, .west]
        )
        XCTAssertEqual(
            controller.tileKinds(forRow: 0),
            [.L, .endPoint, .endPoint, .endPoint, .endPoint]
        )
        // Row 1
        XCTAssertEqual(
            controller.tileOrientations(forRow: 1),
            [.east, .west, .north, .north, .north]
        )
        XCTAssertEqual(
            controller.tileKinds(forRow: 1),
            [.I, .endPoint, .T, .I, .I]
        )
        // Row 2
        XCTAssertEqual(
            controller.tileOrientations(forRow: 2),
            [.south, .south, .north, .west, .south]
        )
        XCTAssertEqual(
            controller.tileKinds(forRow: 2),
            [.T, .L, .I, .T, .L]
        )
        // Row 3
        XCTAssertEqual(
            controller.tileOrientations(forRow: 3),
            [.south, .south, .west, .south, .east]
        )
        XCTAssertEqual(
            controller.tileKinds(forRow: 3),
            [.endPoint, .T, .T, .T, .endPoint]
        )
        // Row 4
        XCTAssertEqual(
            controller.tileOrientations(forRow: 4),
            [.west, .south, .south, .west, .north]
        )
        XCTAssertEqual(
            controller.tileKinds(forRow: 4),
            [.endPoint, .L, .endPoint, .T, .L]
        )
    }

    func testInitWithGameId_wrapping() throws {
        let sut = try NetGridGenerator(gameId: "3x5w:8688aaab6d7c688")

        let result = sut.grid

        let controller = NetGridController(grid: result)
        XCTAssertTrue(result.wrapping)
        // Row 0
        XCTAssertEqual(
            controller.tileOrientations(forRow: 0),
            [.south, .west, .south]
        )
        XCTAssertEqual(
            controller.tileKinds(forRow: 0),
            [.endPoint, .L, .endPoint]
        )
        // Row 1
        XCTAssertEqual(
            controller.tileOrientations(forRow: 1),
            [.south, .north, .north]
        )
        XCTAssertEqual(
            controller.tileKinds(forRow: 1),
            [.endPoint, .I, .I]
        )
        // Row 2
        XCTAssertEqual(
            controller.tileOrientations(forRow: 2),
            [.north, .east, .west]
        )
        XCTAssertEqual(
            controller.tileKinds(forRow: 2),
            [.I, .T, .L]
        )
        // Row 3
        XCTAssertEqual(
            controller.tileOrientations(forRow: 3),
            [.south, .north, .south]
        )
        XCTAssertEqual(
            controller.tileKinds(forRow: 3),
            [.T, .T, .L]
        )
        // Row 4
        XCTAssertEqual(
            controller.tileOrientations(forRow: 4),
            [.west, .south, .south]
        )
        XCTAssertEqual(
            controller.tileKinds(forRow: 4),
            [.L, .endPoint, .endPoint]
        )
    }

    // TODO: Add support for barriers
    func testInitWithGameId_skipsBarriers() throws {
        let sut = try NetGridGenerator(gameId: "5x5:91424h547aavdcahevc8ded1h4c8e3")

        let result = sut.grid

        let controller = NetGridController(grid: sut.grid)
        XCTAssertFalse(result.wrapping)
        // Row 0
        XCTAssertEqual(
            controller.tileOrientations(forRow: 0),
            [.east, .east, .west, .north, .west]
        )
        XCTAssertEqual(
            controller.tileKinds(forRow: 0),
            [.L, .endPoint, .endPoint, .endPoint, .endPoint]
        )
        // Row 1
        XCTAssertEqual(
            controller.tileOrientations(forRow: 1),
            [.east, .west, .north, .north, .north]
        )
        XCTAssertEqual(
            controller.tileKinds(forRow: 1),
            [.I, .endPoint, .T, .I, .I]
        )
        // Row 2
        XCTAssertEqual(
            controller.tileOrientations(forRow: 2),
            [.south, .south, .north, .west, .south]
        )
        XCTAssertEqual(
            controller.tileKinds(forRow: 2),
            [.T, .L, .I, .T, .L]
        )
        // Row 3
        XCTAssertEqual(
            controller.tileOrientations(forRow: 3),
            [.south, .south, .west, .south, .east]
        )
        XCTAssertEqual(
            controller.tileKinds(forRow: 3),
            [.endPoint, .T, .T, .T, .endPoint]
        )
        // Row 4
        XCTAssertEqual(
            controller.tileOrientations(forRow: 4),
            [.west, .south, .south, .west, .north]
        )
        XCTAssertEqual(
            controller.tileKinds(forRow: 4),
            [.endPoint, .L, .endPoint, .T, .L]
        )
    }
}
