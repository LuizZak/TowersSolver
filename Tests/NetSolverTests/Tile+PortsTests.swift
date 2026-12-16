import Testing

@testable import NetSolver

struct Tile_PortsTests {
    @Test
    func ports_lineTile() {
        assertPortsForTile(
            Tile(kind: .I, orientation: .north),
            match: [.top, .bottom]
        )
        assertPortsForTile(
            Tile(kind: .I, orientation: .east),
            match: [.left, .right]
        )
        assertPortsForTile(
            Tile(kind: .I, orientation: .south),
            match: [.top, .bottom]
        )
        assertPortsForTile(
            Tile(kind: .I, orientation: .west),
            match: [.left, .right]
        )
    }

    @Test
    func ports_cornerTile() {
        assertPortsForTile(
            Tile(kind: .L, orientation: .north),
            match: [.top, .right]
        )
        assertPortsForTile(
            Tile(kind: .L, orientation: .east),
            match: [.right, .bottom]
        )
        assertPortsForTile(
            Tile(kind: .L, orientation: .south),
            match: [.bottom, .left]
        )
        assertPortsForTile(
            Tile(kind: .L, orientation: .west),
            match: [.left, .top]
        )
    }

    @Test
    func ports_tripleTile() {
        assertPortsForTile(
            Tile(kind: .T, orientation: .north),
            match: [.left, .top, .right]
        )
        assertPortsForTile(
            Tile(kind: .T, orientation: .east),
            match: [.top, .right, .bottom]
        )
        assertPortsForTile(
            Tile(kind: .T, orientation: .south),
            match: [.right, .bottom, .left]
        )
        assertPortsForTile(
            Tile(kind: .T, orientation: .west),
            match: [.bottom, .left, .top]
        )
    }

    @Test
    func ports_endPoint() {
        assertPortsForTile(
            Tile(kind: .endPoint, orientation: .north),
            match: [.top]
        )
        assertPortsForTile(
            Tile(kind: .endPoint, orientation: .east),
            match: [.right]
        )
        assertPortsForTile(
            Tile(kind: .endPoint, orientation: .south),
            match: [.bottom]
        )
        assertPortsForTile(
            Tile(kind: .endPoint, orientation: .west),
            match: [.left]
        )
    }

    @Test
    func portsForTile_lineTile() {
        assertPortsForTile(
            kind: .I,
            orientation: .north,
            match: [.top, .bottom]
        )
        assertPortsForTile(
            kind: .I,
            orientation: .east,
            match: [.left, .right]
        )
        assertPortsForTile(
            kind: .I,
            orientation: .south,
            match: [.top, .bottom]
        )
        assertPortsForTile(
            kind: .I,
            orientation: .west,
            match: [.left, .right]
        )
    }

    @Test
    func portsForTile_cornerTile() {
        assertPortsForTile(
            kind: .L,
            orientation: .north,
            match: [.top, .right]
        )
        assertPortsForTile(
            kind: .L,
            orientation: .east,
            match: [.right, .bottom]
        )
        assertPortsForTile(
            kind: .L,
            orientation: .south,
            match: [.bottom, .left]
        )
        assertPortsForTile(
            kind: .L,
            orientation: .west,
            match: [.left, .top]
        )
    }

    @Test
    func portsForTile_tripleTile() {
        assertPortsForTile(
            kind: .T,
            orientation: .north,
            match: [.left, .top, .right]
        )
        assertPortsForTile(
            kind: .T,
            orientation: .east,
            match: [.top, .right, .bottom]
        )
        assertPortsForTile(
            kind: .T,
            orientation: .south,
            match: [.right, .bottom, .left]
        )
        assertPortsForTile(
            kind: .T,
            orientation: .west,
            match: [.bottom, .left, .top]
        )
    }

    @Test
    func portsForTile_endPoint() {
        assertPortsForTile(
            kind: .endPoint,
            orientation: .north,
            match: [.top]
        )
        assertPortsForTile(
            kind: .endPoint,
            orientation: .east,
            match: [.right]
        )
        assertPortsForTile(
            kind: .endPoint,
            orientation: .south,
            match: [.bottom]
        )
        assertPortsForTile(
            kind: .endPoint,
            orientation: .west,
            match: [.left]
        )
    }

    @Test
    func fromPorts_endPoint() throws {
        try assertTileFromPorts([.top], matchesKind: .endPoint, orientation: .north)
        try assertTileFromPorts([.right], matchesKind: .endPoint, orientation: .east)
        try assertTileFromPorts([.bottom], matchesKind: .endPoint, orientation: .south)
        try assertTileFromPorts([.left], matchesKind: .endPoint, orientation: .west)
    }

    @Test
    func fromPorts_lineTile() throws {
        try assertTileFromPorts([.top, .bottom], matchesKind: .I, orientation: .north)
        try assertTileFromPorts([.left, .right], matchesKind: .I, orientation: .east)
        try assertTileFromPorts([.bottom, .top], matchesKind: .I, orientation: .north)
        try assertTileFromPorts([.right, .left], matchesKind: .I, orientation: .east)
    }

    @Test
    func fromPorts_cornerTile() throws {
        try assertTileFromPorts([.top, .right], matchesKind: .L, orientation: .north)
        try assertTileFromPorts([.right, .bottom], matchesKind: .L, orientation: .east)
        try assertTileFromPorts([.bottom, .left], matchesKind: .L, orientation: .south)
        try assertTileFromPorts([.left, .top], matchesKind: .L, orientation: .west)
    }

    @Test
    func fromPorts_cornerTile_inverted() throws {
        try assertTileFromPorts([.right, .top], matchesKind: .L, orientation: .north)
        try assertTileFromPorts([.bottom, .right], matchesKind: .L, orientation: .east)
        try assertTileFromPorts([.left, .bottom], matchesKind: .L, orientation: .south)
        try assertTileFromPorts([.top, .left], matchesKind: .L, orientation: .west)
    }

    @Test
    func fromPorts_tripleTile() throws {
        try assertTileFromPorts([.left, .top, .right], matchesKind: .T, orientation: .north)
        try assertTileFromPorts([.top, .right, .bottom], matchesKind: .T, orientation: .east)
        try assertTileFromPorts([.right, .bottom, .left], matchesKind: .T, orientation: .south)
        try assertTileFromPorts([.bottom, .left, .top], matchesKind: .T, orientation: .west)
    }

    @Test
    func fromPorts_tripleTile_inverted() throws {
        try assertTileFromPorts([.right, .top, .left], matchesKind: .T, orientation: .north)
        try assertTileFromPorts([.bottom, .right, .top], matchesKind: .T, orientation: .east)
        try assertTileFromPorts([.left, .bottom, .right], matchesKind: .T, orientation: .south)
        try assertTileFromPorts([.top, .left, .bottom], matchesKind: .T, orientation: .west)
    }

    @Test
    func fromPorts_failCases() {
        assertTileFromPortsIsNil([])
        assertTileFromPortsIsNil([.top, .left, .right, .bottom])
    }

    @Test
    func commonAvailablePorts_cornerTile_northWest() {
        let sut = Tile(kind: .L, orientation: .north)

        let common = sut.commonAvailablePorts(orientations: [.west, .north])

        #expect(common == [.top])
    }

    @Test
    func commonAvailablePorts_cornerTile_westEast() {
        let sut = Tile(kind: .L, orientation: .north)

        let common = sut.commonAvailablePorts(orientations: [.west, .east])

        #expect(common == [])
    }

    @Test
    func commonUnavailablePorts_cornerTile_northWest() {
        let sut = Tile(kind: .L, orientation: .north)

        let common = sut.commonUnavailablePorts(orientations: [.west, .north])

        #expect(common == [.bottom])
    }

    @Test
    func commonUnavailablePorts_cornerTile_westEast() {
        let sut = Tile(kind: .L, orientation: .north)

        let common = sut.commonUnavailablePorts(orientations: [.west, .east])

        #expect(common == [])
    }
}

// MARK: - Assertion functions
extension Tile_PortsTests {
    fileprivate func assertPortsForTile(
        _ tile: Tile,
        match expected: Set<EdgePort>,
        sourceLocation: SourceLocation = #_sourceLocation
    ) {
        let ports = tile.ports

        #expect(Set(ports) == expected, sourceLocation: sourceLocation)
    }

    fileprivate func assertPortsForTile(
        kind: Tile.Kind,
        orientation: Tile.Orientation,
        match expected: Set<EdgePort>,
        sourceLocation: SourceLocation = #_sourceLocation
    ) {
        let ports = Tile.portsForTile(kind: kind, orientation: orientation)

        #expect(Set(ports) == expected, sourceLocation: sourceLocation)
    }

    fileprivate func assertTileFromPorts(
        _ ports: Set<EdgePort>,
        matchesKind kind: Tile.Kind,
        orientation: Tile.Orientation,
        sourceLocation: SourceLocation = #_sourceLocation
    ) throws {
        let tile = try #require(Tile.fromPorts(ports))

        #expect(tile.kind == kind, sourceLocation: sourceLocation)
        #expect(tile.orientation == orientation, sourceLocation: sourceLocation)
    }

    fileprivate func assertTileFromPortsIsNil(
        _ ports: Set<EdgePort>,
        sourceLocation: SourceLocation = #_sourceLocation
    ) {
        #expect(Tile.fromPorts(ports) == nil, sourceLocation: sourceLocation)
    }
}
