import Testing

@testable import NetSolver

struct SolverInvocationTests {
    @Test
    func lockedTileNetworks() {
        let grid = TestGridBuilder(columns: 3, rows: 3)
            .setTile(0, 0, kind: .L, orientation: .west, locked: true)
            .setTile(1, 0, kind: .I, orientation: .north, locked: true)
            .setTile(1, 1, kind: .T, orientation: .north, locked: true)
            .build()
        let sut = SolverInvocation(grid: grid)

        let result = sut.lockedTileNetworks()

        #expect(2 == result.count)
        #expect(
            1 ==
            result.count(where: {
                $0
                    == .init(tiles: [
                        .init(column: 0, row: 0, ports: [.left, .top])
                    ])
            })
        )
        #expect(
            1 ==
            result.count(where: {
                $0
                    == .init(tiles: [
                        .init(column: 1, row: 0, ports: [.top, .bottom]),
                        .init(column: 1, row: 1, ports: [.left, .top, .right]),
                    ])
            })
        )
    }

    @Test
    func possibleOrientationsForTile() {
        let grid = Grid(columns: 1, rows: 1)
        let sut = SolverInvocation(grid: grid)

        sut.metadata.setPossibleOrientations(column: 0, row: 0, [.east, .south])

        #expect(sut.possibleOrientationsForTile(atColumn: 0, row: 0) == [.east, .south])
    }

    @Test
    func possibleOrientationsForTile_startWithAllOrientations() {
        let grid = Grid(columns: 1, rows: 1)
        let sut = SolverInvocation(grid: grid)

        #expect(
            sut.possibleOrientationsForTile(atColumn: 0, row: 0) ==
            Set(Tile.Orientation.allCases)
        )
    }

    @Test
    func unavailableIncomingPortsForTile_nonWrappingGrid() {
        let grid = TestGridBuilder(columns: 3, rows: 3)
            .build()
        let sut = SolverInvocation(grid: grid)

        #expect(sut.unavailableIncomingPortsForTile(atColumn: 0, row: 0) == [.top, .left])
        #expect(sut.unavailableIncomingPortsForTile(atColumn: 1, row: 0) == [.top])
        #expect(sut.unavailableIncomingPortsForTile(atColumn: 2, row: 0) == [.top, .right])
        #expect(sut.unavailableIncomingPortsForTile(atColumn: 0, row: 1) == [.left])
        #expect(sut.unavailableIncomingPortsForTile(atColumn: 1, row: 1) == [])
        #expect(sut.unavailableIncomingPortsForTile(atColumn: 2, row: 1) == [.right])
        #expect(sut.unavailableIncomingPortsForTile(atColumn: 0, row: 2) == [.bottom, .left])
        #expect(sut.unavailableIncomingPortsForTile(atColumn: 1, row: 2) == [.bottom])
        #expect(sut.unavailableIncomingPortsForTile(atColumn: 2, row: 2) == [.bottom, .right])
    }

    @Test
    func unavailableIncomingPortsForTile_neighborLockedTile() {
        // Create a grid with a locked T tile that is pointing south (all ports
        // except top are available as connections), and check the four surrounding
        // tiles for connection unavailability.
        let grid = TestGridBuilder(columns: 6, rows: 6)
            .setTile(2, 2, kind: .T, orientation: .south)
            .lockTile(atColumn: 2, row: 2)
            .build()
        let sut = SolverInvocation(grid: grid)

        // Top
        #expect(sut.unavailableIncomingPortsForTile(atColumn: 2, row: 1) == [.bottom])
        // Left
        #expect(sut.unavailableIncomingPortsForTile(atColumn: 1, row: 2) == [])
        // Right
        #expect(sut.unavailableIncomingPortsForTile(atColumn: 3, row: 2) == [])
        // Bottom
        #expect(sut.unavailableIncomingPortsForTile(atColumn: 2, row: 3) == [])
    }

    @Test
    func unavailableIncomingPortsForTile_neighborRestrictedTile() {
        let grid = TestGridBuilder(columns: 3, rows: 3)
            .setTile(1, 0, kind: .L, orientation: .north)
            .lockTile(atColumn: 2, row: 2)
            .build()
        let sut = SolverInvocation(grid: grid)
        sut.metadata.setPossibleOrientations(column: 1, row: 0, [.west, .north])

        #expect(sut.unavailableIncomingPortsForTile(atColumn: 1, row: 1) == [.top])
    }

    @Test
    func requiredPortsForTile() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .build()
        let sut = SolverInvocation(grid: grid)

        #expect(sut.requiredPortsForTile(atColumn: 1, row: 0) == [])
    }

    @Test
    func requiredPortsForTile_neighborLockedTile() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(0, 0, kind: .I, orientation: .east)
            .lockTile(atColumn: 0, row: 0)
            .build()
        let sut = SolverInvocation(grid: grid)

        #expect(sut.requiredPortsForTile(atColumn: 1, row: 0) == [.left])
    }

    @Test
    func requiredPortsForTile_neighborRestrictedTile() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(0, 0, kind: .L, orientation: .east)
            .build()
        let sut = SolverInvocation(grid: grid)
        sut.metadata.setPossibleOrientations(column: 0, row: 0, [.north, .east])

        #expect(sut.requiredPortsForTile(atColumn: 1, row: 0) == [.left])
    }

    @Test
    func guaranteedOutgoingAvailablePorts_lockedTile() {
        // Create a grid with a locked T tile, and test the outgoing ports match
        // the ports for the tile itself.
        let grid = TestGridBuilder(columns: 1, rows: 1)
            .setTile(0, 0, kind: .T, orientation: .south)
            .lockTile(atColumn: 0, row: 0)
            .build()
        let sut = SolverInvocation(grid: grid)

        #expect(
            sut.guaranteedOutgoingAvailablePortsForTile(atColumn: 0, row: 0) ==
            [.left, .bottom, .right]
        )
    }

    @Test
    func guaranteedOutgoingUnavailablePorts_lockedTile() {
        // Create a grid with a locked T tile, and test the outgoing ports match
        // the missing ports for the tile itself.
        let grid = TestGridBuilder(columns: 1, rows: 1)
            .setTile(0, 0, kind: .T, orientation: .south)
            .lockTile(atColumn: 0, row: 0)
            .build()
        let sut = SolverInvocation(grid: grid)

        #expect(sut.guaranteedOutgoingUnavailablePortsForTile(atColumn: 0, row: 0) == [.top])
    }

    @Test
    func guaranteedOutgoingAvailablePorts_restrictedTile() {
        // Create a grid with a tile that has orientation restrictions, and check
        // the resulting guaranteed outgoing ports match the restrictions
        let grid = TestGridBuilder(columns: 1, rows: 1)
            .setTileKind(0, 0, kind: .L)
            .build()
        let sut = SolverInvocation(grid: grid)
        sut.metadata.setPossibleOrientations(column: 0, row: 0, [.west, .north])

        #expect(sut.guaranteedOutgoingAvailablePortsForTile(atColumn: 0, row: 0) == [.top])
    }

    @Test
    func guaranteedOutgoingUnavailablePorts_restrictedTile() {
        // Create a grid with a tile that has orientation restrictions, and check
        // the resulting guaranteed outgoing ports match the restrictions
        let grid = TestGridBuilder(columns: 1, rows: 1)
            .setTileKind(0, 0, kind: .L)
            .build()
        let sut = SolverInvocation(grid: grid)
        sut.metadata.setPossibleOrientations(column: 0, row: 0, [.west, .north])

        #expect(
            sut.guaranteedOutgoingUnavailablePortsForTile(atColumn: 0, row: 0) ==
            [.bottom]
        )
    }

    @Test
    func performGridAction_markUnavailableIngoing() {
        // Create a single tile grid with a corner tile, and mark the top port
        // as unavailable in-going, and check that the allowed orientations include
        // only east and south
        let grid = TestGridBuilder(columns: 1, rows: 1)
            .setTile(0, 0, kind: .L, orientation: .north)
            .build()
        let sut = SolverInvocation(grid: grid)

        _=sut.performGridAction(.markUnavailableIngoing(column: 0, row: 0, [.top]))

        #expect(sut.metadata.possibleOrientations(column: 0, row: 0) == [.east, .south])
    }
}
