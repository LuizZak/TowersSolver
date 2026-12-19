import Testing
import Geometry

@testable import NetSolver

struct NetGridGeneratorTests {
    @Test
    func loadFromGameID() throws {
        let sut = NetGridGenerator(columns: 5, rows: 5)
        try sut.loadFromGameID("91424547aadcaec8ded14c8e3")
        let controller = NetGridController(grid: sut.grid)

        // Row 0
        #expect(
            controller.tileOrientations(forRow: 0) ==
            [.east, .east, .west, .north, .west]
        )
        #expect(
            controller.tileKinds(forRow: 0) ==
            [.L, .endPoint, .endPoint, .endPoint, .endPoint]
        )
        // Row 1
        #expect(
            controller.tileOrientations(forRow: 1) ==
            [.east, .west, .north, .north, .north]
        )
        #expect(
            controller.tileKinds(forRow: 1) ==
            [.I, .endPoint, .T, .I, .I]
        )
        // Row 2
        #expect(
            controller.tileOrientations(forRow: 2) ==
            [.south, .south, .north, .west, .south]
        )
        #expect(
            controller.tileKinds(forRow: 2) ==
            [.T, .L, .I, .T, .L]
        )
        // Row 3
        #expect(
            controller.tileOrientations(forRow: 3) ==
            [.south, .south, .west, .south, .east]
        )
        #expect(
            controller.tileKinds(forRow: 3) ==
            [.endPoint, .T, .T, .T, .endPoint]
        )
        // Row 4
        #expect(
            controller.tileOrientations(forRow: 4) ==
            [.west, .south, .south, .west, .north]
        )
        #expect(
            controller.tileKinds(forRow: 4) ==
            [.endPoint, .L, .endPoint, .T, .L]
        )
    }

    // TODO: Add support for barriers
    @Test
    func loadFromGameID_skipsBarriers() throws {
        let sut = NetGridGenerator(columns: 5, rows: 5)
        try sut.loadFromGameID("91424h547aavdcahevc8ded1h4c8e3")
        let controller = NetGridController(grid: sut.grid)

        // Row 0
        #expect(
            controller.tileOrientations(forRow: 0) ==
            [.east, .east, .west, .north, .west]
        )
        #expect(
            controller.tileKinds(forRow: 0) ==
            [.L, .endPoint, .endPoint, .endPoint, .endPoint]
        )
        // Row 1
        #expect(
            controller.tileOrientations(forRow: 1) ==
            [.east, .west, .north, .north, .north]
        )
        #expect(
            controller.tileKinds(forRow: 1) ==
            [.I, .endPoint, .T, .I, .I]
        )
        // Row 2
        #expect(
            controller.tileOrientations(forRow: 2) ==
            [.south, .south, .north, .west, .south]
        )
        #expect(
            controller.tileKinds(forRow: 2) ==
            [.T, .L, .I, .T, .L]
        )
        // Row 3
        #expect(
            controller.tileOrientations(forRow: 3) ==
            [.south, .south, .west, .south, .east]
        )
        #expect(
            controller.tileKinds(forRow: 3) ==
            [.endPoint, .T, .T, .T, .endPoint]
        )
        // Row 4
        #expect(
            controller.tileOrientations(forRow: 4) ==
            [.west, .south, .south, .west, .north]
        )
        #expect(
            controller.tileKinds(forRow: 4) ==
            [.endPoint, .L, .endPoint, .T, .L]
        )
    }

    @Test
    func edgePortsFromEncoded_zero() {
        assertEdgePortsFromEncoded(0, expected: [])
    }

    @Test
    func edgePortsFromEncoded_singular() {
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

    @Test
    func edgePortsFromEncoded_composedTwo() {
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

    @Test
    func edgePortsFromEncoded_composedThree() {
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

    @Test
    func edgePortsFromEncoded_composedFour() {
        assertEdgePortsFromEncoded(
            EncodedTileConstants.leftBitCode
                | EncodedTileConstants.upBitCode
                | EncodedTileConstants.rightBitCode
                | EncodedTileConstants.downBitCode,
            expected: [.left, .top, .right, .bottom]
        )
    }

    @Test
    func tileFromEncoded_endPoint() throws {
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

    @Test
    func tileFromEncoded_lineTile() throws {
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

    @Test
    func tileFromEncoded_cornerTile() throws {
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

    @Test
    func tileFromEncoded_tripleTile() throws {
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
        sourceLocation: SourceLocation = #_sourceLocation
    ) throws {

        let tile = try #require(NetGridGenerator.tileFromEncoded(value), sourceLocation: sourceLocation)

        #expect(tile.kind == kind, sourceLocation: sourceLocation)
        #expect(tile.orientation == orientation, sourceLocation: sourceLocation)
    }

    fileprivate func assertEdgePortsFromEncoded(
        _ value: Int,
        expected: Set<EdgePort>,
        sourceLocation: SourceLocation = #_sourceLocation
    ) {

        let ports = NetGridGenerator.edgePortsFromEncoded(value)

        #expect(Set(ports) == expected, sourceLocation: sourceLocation)
    }
}

// Game ID loading tests
extension NetGridGeneratorTests {
    @Test
    func initWithGameId() throws {
        let sut = try NetGridGenerator(gameId: "5x5:91424547aadcaec8ded14c8e3")

        let result = sut.grid

        let controller = NetGridController(grid: result)
        #expect(!result.wrapping)
        // Row 0
        #expect(
            controller.tileOrientations(forRow: 0) ==
            [.east, .east, .west, .north, .west]
        )
        #expect(
            controller.tileKinds(forRow: 0) ==
            [.L, .endPoint, .endPoint, .endPoint, .endPoint]
        )
        // Row 1
        #expect(
            controller.tileOrientations(forRow: 1) ==
            [.east, .west, .north, .north, .north]
        )
        #expect(
            controller.tileKinds(forRow: 1) ==
            [.I, .endPoint, .T, .I, .I]
        )
        // Row 2
        #expect(
            controller.tileOrientations(forRow: 2) ==
            [.south, .south, .north, .west, .south]
        )
        #expect(
            controller.tileKinds(forRow: 2) ==
            [.T, .L, .I, .T, .L]
        )
        // Row 3
        #expect(
            controller.tileOrientations(forRow: 3) ==
            [.south, .south, .west, .south, .east]
        )
        #expect(
            controller.tileKinds(forRow: 3) ==
            [.endPoint, .T, .T, .T, .endPoint]
        )
        // Row 4
        #expect(
            controller.tileOrientations(forRow: 4) ==
            [.west, .south, .south, .west, .north]
        )
        #expect(
            controller.tileKinds(forRow: 4) ==
            [.endPoint, .L, .endPoint, .T, .L]
        )
    }

    @Test
    func initWithGameId_wrapping() throws {
        let sut = try NetGridGenerator(gameId: "3x5w:8688aaab6d7c688")

        let result = sut.grid

        let controller = NetGridController(grid: result)
        #expect(result.wrapping)
        // Row 0
        #expect(
            controller.tileOrientations(forRow: 0) ==
            [.south, .west, .south]
        )
        #expect(
            controller.tileKinds(forRow: 0) ==
            [.endPoint, .L, .endPoint]
        )
        // Row 1
        #expect(
            controller.tileOrientations(forRow: 1) ==
            [.south, .north, .north]
        )
        #expect(
            controller.tileKinds(forRow: 1) ==
            [.endPoint, .I, .I]
        )
        // Row 2
        #expect(
            controller.tileOrientations(forRow: 2) ==
            [.north, .east, .west]
        )
        #expect(
            controller.tileKinds(forRow: 2) ==
            [.I, .T, .L]
        )
        // Row 3
        #expect(
            controller.tileOrientations(forRow: 3) ==
            [.south, .north, .south]
        )
        #expect(
            controller.tileKinds(forRow: 3) ==
            [.T, .T, .L]
        )
        // Row 4
        #expect(
            controller.tileOrientations(forRow: 4) ==
            [.west, .south, .south]
        )
        #expect(
            controller.tileKinds(forRow: 4) ==
            [.L, .endPoint, .endPoint]
        )
    }

    @Test
    func initWithGameId_wrapping_barriers() throws {
        let sut = try NetGridGenerator(gameId: "5x5w:28e165h8v9bd12dbv9e85v77ch2131")
        let expectedBarriers: [Coordinates: Grid.Barriers] = [
            Coordinates(column: 0, row: 1): .bottom,
            Coordinates(column: 1, row: 1): .right,
            Coordinates(column: 3, row: 2): .right,
            Coordinates(column: 2, row: 3): .right,
            Coordinates(column: 0, row: 4): .bottom,
        ]

        let result = sut.grid

        let controller = NetGridController(grid: sut.grid)
        #expect(
            result.barriers == expectedBarriers,
            """
            \(result.barriers.formatted())
            !=
            \(expectedBarriers.formatted())
            """
        )
        #expect(result.wrapping)
        // Row 0
        #expect(
            controller.tileOrientations(forRow: 0) ==
            [.north, .south, .west, .east, .west]
        )
        #expect(
            controller.tileKinds(forRow: 0) ==
            [.endPoint, .endPoint, .T, .endPoint, .L]
        )
        // Row 1
        #expect(
            controller.tileOrientations(forRow: 1) ==
            [.east, .south, .east, .east, .south]
        )
        #expect(
            controller.tileKinds(forRow: 1) ==
            [.I, .endPoint, .L, .T, .T]
        )
        // Row 2
        #expect(
            controller.tileOrientations(forRow: 2) ==
            [.east, .north, .south, .east, .east]
        )
        #expect(
            controller.tileKinds(forRow: 2) ==
            [.endPoint, .endPoint, .T, .T, .L]
        )
        // Row 3
        #expect(
            controller.tileOrientations(forRow: 3) ==
            [.west, .south, .east, .north, .north]
        )
        #expect(
            controller.tileKinds(forRow: 3) ==
            [.T, .endPoint, .I, .T, .T]
        )
        // Row 4
        #expect(
            controller.tileOrientations(forRow: 4) ==
            [.south, .north, .east, .north, .east]
        )
        #expect(
            controller.tileKinds(forRow: 4) ==
            [.L, .endPoint, .endPoint, .L, .endPoint]
        )
    }

    // TODO: Add support for barriers
    @Test
    func initWithGameId_skipsBarriers() throws {
        let sut = try NetGridGenerator(gameId: "5x5:91424h547aavdcahevc8ded1h4c8e3")

        let result = sut.grid

        let controller = NetGridController(grid: sut.grid)
        #expect(!result.wrapping)
        // Row 0
        #expect(
            controller.tileOrientations(forRow: 0) ==
            [.east, .east, .west, .north, .west]
        )
        #expect(
            controller.tileKinds(forRow: 0) ==
            [.L, .endPoint, .endPoint, .endPoint, .endPoint]
        )
        // Row 1
        #expect(
            controller.tileOrientations(forRow: 1) ==
            [.east, .west, .north, .north, .north]
        )
        #expect(
            controller.tileKinds(forRow: 1) ==
            [.I, .endPoint, .T, .I, .I]
        )
        // Row 2
        #expect(
            controller.tileOrientations(forRow: 2) ==
            [.south, .south, .north, .west, .south]
        )
        #expect(
            controller.tileKinds(forRow: 2) ==
            [.T, .L, .I, .T, .L]
        )
        // Row 3
        #expect(
            controller.tileOrientations(forRow: 3) ==
            [.south, .south, .west, .south, .east]
        )
        #expect(
            controller.tileKinds(forRow: 3) ==
            [.endPoint, .T, .T, .T, .endPoint]
        )
        // Row 4
        #expect(
            controller.tileOrientations(forRow: 4) ==
            [.west, .south, .south, .west, .north]
        )
        #expect(
            controller.tileKinds(forRow: 4) ==
            [.endPoint, .L, .endPoint, .T, .L]
        )
    }
}

// MARK: - Test internals

private extension Dictionary where Key == Coordinates, Value == Grid.Barriers {
    func formatted() -> String {
        let keyPairs = sorted(by: {
            if $0.key.row < $1.key.row {
                return true
            }

            if $0.key.row == $1.key.row {
                return $0.key.column < $1.key.column
            }

            return false
        })

        var result = ""

        result += "[\n"

        for keyPair in keyPairs {
            result += "  \(keyPair.key.description): \(keyPair.value.description)\n"
        }

        result += "]"

        return result
    }
}

extension Coordinates {
    var description: String {
        "Coordinates(column: \(column), row: \(row))"
    }
}

extension Grid.Barriers {
    var description: String {
        switch (contains(.right), contains(.bottom)) {
        case (true, true):
            return "[.right, .bottom]"

        case (false, true):
            return ".bottom"

        case (true, false):
            return ".right"

        case (false, false):
            return ".none"
        }
    }
}
