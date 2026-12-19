import Commons
import Testing

@testable import NetSolver

struct NetworkTests {
    @Test
    func hasTile() {
        let sut = Network(tiles: [
            .init(column: 0, row: 0, ports: [])
        ])

        #expect(sut.hasTile(forColumn: 0, row: 0))
    }

    @Test
    func hasTile_noMatchingTile() {
        let sut = Network(tiles: [
            .init(column: 0, row: 0, ports: [])
        ])

        #expect(!sut.hasTile(forColumn: 1, row: 0))
    }

    @Test
    func hasConnection() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(1, 0, kind: .endPoint, orientation: .east)
            .build()
        let sut = Network(tiles: [
            .init(column: 0, row: 0, ports: [.right])
        ])

        #expect(sut.hasConnection(toColumn: 1, row: 0, port: .left, onGrid: grid))
    }

    @Test
    func hasConnection_nonMatchingPort_returnsFalse() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(1, 0, kind: .endPoint, orientation: .east)
            .build()
        let sut = Network(tiles: [
            .init(column: 0, row: 0, ports: [.top])
        ])

        #expect(!sut.hasConnection(toColumn: 1, row: 0, port: .left, onGrid: grid))
    }

    @Test
    func hasConnection_oppositeTiles_2x2_wrappingFalse_returnsFalse() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(1, 0, kind: .endPoint, orientation: .east)
            .setWrapping(false)
            .build()
        let sut = Network(tiles: [
            .init(column: 0, row: 0, ports: [.left])
        ])

        #expect(!sut.hasConnection(toColumn: 1, row: 0, port: .right, onGrid: grid))
    }

    @Test
    func hasConnection_oppositeTiles_3x3_wrappingFalse_returnsFalse() {
        let grid = TestGridBuilder(columns: 3, rows: 3)
            .setTile(1, 0, kind: .endPoint, orientation: .east)
            .setWrapping(false)
            .build()
        let sut = Network(tiles: [
            .init(column: 0, row: 0, ports: [.left])
        ])

        #expect(!sut.hasConnection(toColumn: 2, row: 0, port: .right, onGrid: grid))
    }

    @Test
    func hasConnection_oppositeTiles_2x2_wrappingTrue_returnsTrue() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(1, 0, kind: .endPoint, orientation: .east)
            .setWrapping(true)
            .build()
        let sut = Network(tiles: [
            .init(column: 0, row: 0, ports: [.left])
        ])

        #expect(sut.hasConnection(toColumn: 1, row: 0, port: .right, onGrid: grid))
    }

    @Test
    func hasConnection_oppositeTiles_3x3_wrappingTrue_returnsTrue() {
        let grid = TestGridBuilder(columns: 3, rows: 3)
            .setTile(1, 0, kind: .endPoint, orientation: .east)
            .setWrapping(true)
            .build()
        let sut = Network(tiles: [
            .init(column: 0, row: 0, ports: [.left])
        ])

        #expect(sut.hasConnection(toColumn: 2, row: 0, port: .right, onGrid: grid))
    }

    @Test
    func isClosed_emptyNetwork() {
        let grid = Grid(columns: 1, rows: 1)
        let sut = Network(tiles: [])

        #expect(sut.isClosed(onGrid: grid))
    }

    @Test
    func isClosed_closedNetwork() {
        let grid = TestGridBuilder(columns: 2, rows: 1)
            .setTile(0, 0, kind: .endPoint, orientation: .east)
            .setTile(1, 0, kind: .endPoint, orientation: .west)
            .build()
        let sut = Network.fromCoordinates(
            onGrid: grid,
            [
                (0, 0),
                (1, 0),
            ]
        )

        #expect(sut.isClosed(onGrid: grid))
    }

    @Test
    func isClosed_nonClosedNetwork() {
        let grid = TestGridBuilder(columns: 2, rows: 1)
            .setTile(0, 0, kind: .endPoint, orientation: .east)
            .setTile(1, 0, kind: .L, orientation: .west)
            .build()
        let sut = Network.fromCoordinates(
            onGrid: grid,
            [
                (0, 0),
                (1, 0),
            ]
        )

        #expect(!sut.isClosed(onGrid: grid))
    }

    @Test
    func isClosed_incompleteNetwork() {
        let grid = TestGridBuilder(columns: 2, rows: 1)
            .setTile(0, 0, kind: .endPoint, orientation: .east)
            .setTile(1, 0, kind: .endPoint, orientation: .west)
            .build()
        let sut = Network.fromCoordinates(
            onGrid: grid,
            [
                (0, 0)
            ]
        )

        #expect(!sut.isClosed(onGrid: grid))
    }

    @Test
    func isClosed_stopsOnBarriers() {
        let grid = TestGridBuilder(columns: 2, rows: 1)
            .setTile(0, 0, kind: .endPoint, orientation: .west)
            .setTile(1, 0, kind: .endPoint, orientation: .east)
            .setWrapping(false)
            .build()
        let sut = Network.fromGrid(grid)

        #expect(!sut.isClosed(onGrid: grid))
    }

    @Test
    func hasLoops_emptyNetwork() {
        let grid = Grid(columns: 1, rows: 1)
        let sut = Network(tiles: [])

        #expect(!sut.hasLoops(onGrid: grid))
    }

    @Test
    func hasLoops_nonLoopedNetwork() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(0, 0, kind: .L, orientation: .west)
            .setTile(1, 0, kind: .L, orientation: .east)
            .build()
        let sut = Network.fromCoordinates(
            onGrid: grid,
            [
                (0, 0),
                (1, 0),
            ]
        )

        #expect(!sut.hasLoops(onGrid: grid))
    }

    @Test
    func hasLoops_nonLoopedNetwork_nonWrapping() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(0, 0, kind: .I, orientation: .west)
            .setTile(1, 0, kind: .I, orientation: .east)
            .build()
        let sut = Network.fromCoordinates(
            onGrid: grid,
            [
                (0, 0),
                (1, 0),
            ]
        )

        #expect(!sut.hasLoops(onGrid: grid))
    }

    @Test
    func hasLoops_loopedNetwork() {
        let grid = TestGridBuilder(columns: 3, rows: 3)
            .setTile(0, 0, kind: .L, orientation: .east)
            .setTile(1, 0, kind: .L, orientation: .south)
            .setTile(0, 1, kind: .L, orientation: .north)
            .setTile(1, 1, kind: .L, orientation: .west)
            .build()
        let sut = Network.fromCoordinates(
            onGrid: grid,
            [
                (0, 0),
                (1, 0),
                (0, 1),
                (1, 1),
            ]
        )

        #expect(sut.hasLoops(onGrid: grid))
    }

    @Test
    func hasLoops_loopedNetwork_wrapping() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(0, 0, kind: .I, orientation: .west)
            .setTile(1, 0, kind: .I, orientation: .east)
            .setWrapping(true)
            .build()
        let sut = Network.fromCoordinates(
            onGrid: grid,
            [
                (0, 0),
                (1, 0),
            ]
        )

        #expect(sut.hasLoops(onGrid: grid))
    }

    @Test
    func isCompleteNetwork() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .build()
        let sut = Network.fromCoordinates(
            onGrid: grid,
            [
                (0, 0),
                (1, 0),
                (0, 1),
                (1, 1),
            ]
        )

        #expect(sut.isCompleteNetwork(ofGrid: grid))
    }

    @Test
    func isCompleteNetwork_missingTiles() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .build()
        let sut = Network.fromCoordinates(
            onGrid: grid,
            [
                (0, 0),
                (1, 0),
                (1, 1),
            ]
        )

        #expect(!sut.isCompleteNetwork(ofGrid: grid))
    }

    @Test
    func isCompleteNetwork_outOfBoundsTile() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .build()
        var sut = Network.fromCoordinates(
            onGrid: grid,
            [
                (0, 0),
                (1, 0),
                (0, 1),
            ]
        )
        sut.insertCoordinate(.init(column: 2, row: 1, ports: [.top]))

        #expect(!sut.isCompleteNetwork(ofGrid: grid))
    }

    @Test
    func openPorts_singleTile() {
        let grid = TestGridBuilder(columns: 3, rows: 3)
            .setTile(1, 1, kind: .L, orientation: .north, locked: true)
            .build()
        let sut = Network.fromCoordinates(onGrid: grid, [(1, 1)])

        let result = sut.openPorts(onGrid: grid)

        #expect(
            result ==
            [
                .init(column: 1, row: 1, ports: [.top, .right])
            ]
        )
    }

    @Test
    func openPorts_twoTile_nonWrappingGrid() {
        let grid = TestGridBuilder(columns: 3, rows: 3)
            .setTile(1, 1, kind: .L, orientation: .north)
            .setTile(2, 1, kind: .I, orientation: .west)
            .build()
        let sut = Network.fromCoordinates(onGrid: grid, [(1, 1), (2, 1)])

        let result = sut.openPorts(onGrid: grid)

        #expect(
            result ==
            [
                .init(column: 1, row: 1, ports: [.top]),
            ]
        )
    }

    @Test
    func openPorts_twoTile_wrappingGrid() {
        let grid = TestGridBuilder(columns: 3, rows: 3)
            .setWrapping(true)
            .setTile(1, 1, kind: .L, orientation: .north)
            .setTile(2, 1, kind: .I, orientation: .west)
            .build()
        let sut = Network.fromCoordinates(onGrid: grid, [(1, 1), (2, 1)])

        let result = sut.openPorts(onGrid: grid)

        #expect(
            result ==
            [
                .init(column: 1, row: 1, ports: [.top]),
                .init(column: 2, row: 1, ports: [.right]),
            ]
        )
    }

    @Test
    func openPorts_wrappingGrid() {
        let grid = TestGridBuilder(columns: 3, rows: 3)
            .setWrapping(true)
            .setTile(0, 1, kind: .L, orientation: .south)
            .setTile(1, 1, kind: .L, orientation: .north)
            .setTile(2, 1, kind: .I, orientation: .west)
            .build()
        let sut = Network.fromCoordinates(onGrid: grid, [(0, 1), (1, 1), (2, 1)])

        let result = sut.openPorts(onGrid: grid)

        #expect(
            result ==
            [
                .init(column: 1, row: 1, ports: [.top]),
                .init(column: 0, row: 1, ports: [.bottom]),
            ]
        )
    }

    @Test
    func openPorts_nonWrappingGrid() {
        let grid = TestGridBuilder(columns: 3, rows: 3)
            .setWrapping(false)
            .setTile(0, 1, kind: .L, orientation: .south)
            .setTile(1, 1, kind: .L, orientation: .north)
            .setTile(2, 1, kind: .I, orientation: .west)
            .build()
        let sut = Network.fromCoordinates(onGrid: grid, [(0, 1), (1, 1), (2, 1)])

        let result = sut.openPorts(onGrid: grid)

        #expect(
            result ==
            [
                .init(column: 0, row: 1, ports: [.bottom]),
                .init(column: 1, row: 1, ports: [.top]),
            ]
        )
    }

    @Test
    func openPorts_closedNetwork() {
        let grid = TestGridBuilder(columns: 3, rows: 1)
            .setWrapping(false)
            .setTile(0, 0, kind: .endPoint, orientation: .east)
            .setTile(1, 0, kind: .I, orientation: .west)
            .setTile(2, 0, kind: .endPoint, orientation: .west)
            .build()
        let sut = Network.fromCoordinates(onGrid: grid, [(0, 0), (1, 0), (2, 0)])

        let result = sut.openPorts(onGrid: grid)

        #expect(result == [])
    }

    @Test
    func splitNetwork_disconnectedNetwork() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(0, 0, kind: .endPoint, orientation: .north)
            .setTile(1, 0, kind: .endPoint, orientation: .south)
            .build()
        let sut = Network.fromCoordinates(
            onGrid: grid,
            [
                (0, 0),
                (1, 0),
            ]
        )

        let result = sut.splitNetwork(onGrid: grid)

        #expect(result.count == 2)
        #expect(
            1 ==
            result.count(where: {
                $0.tileMap == [
                    .init(column: 0, row: 0): [.top]
                ]
            })
        )
        #expect(
            1 ==
            result.count(where: {
                $0.tileMap == [
                    .init(column: 1, row: 0): [.bottom]
                ]
            })
        )
    }

    @Test
    func splitNetwork_connectedNetwork() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(0, 0, kind: .endPoint, orientation: .east)
            .setTile(1, 0, kind: .endPoint, orientation: .west)
            .build()
        let sut = Network.fromCoordinates(
            onGrid: grid,
            [
                (0, 0),
                (1, 0),
            ]
        )

        let result = sut.splitNetwork(onGrid: grid)

        #expect(result.count == 1)
        #expect(result[0].tileMap == sut.tileMap)
    }

    @Test
    func splitNetwork_disconnectedNetwork_nonWrapping() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(0, 0, kind: .endPoint, orientation: .west)
            .setTile(1, 0, kind: .endPoint, orientation: .east)
            .setWrapping(false)
            .build()
        let sut = Network.fromCoordinates(
            onGrid: grid,
            [
                (0, 0),
                (1, 0),
            ]
        )

        let result = sut.splitNetwork(onGrid: grid)

        #expect(result.count == 2)
        #expect(
            1 ==
            result.count(where: {
                $0.tileMap == [
                    .init(column: 0, row: 0): [.left]
                ]
            })
        )
        #expect(
            1 ==
            result.count(where: {
                $0.tileMap == [
                    .init(column: 1, row: 0): [.right]
                ]
            })
        )
    }

    @Test
    func splitNetwork_connectedNetwork_wrapping() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(0, 0, kind: .endPoint, orientation: .east)
            .setTile(1, 0, kind: .endPoint, orientation: .west)
            .setWrapping(true)
            .build()
        let sut = Network.fromCoordinates(
            onGrid: grid,
            [
                (0, 0),
                (1, 0),
            ]
        )

        let result = sut.splitNetwork(onGrid: grid)

        #expect(result.count == 1)
        #expect(result[0].tileMap == sut.tileMap)
    }

    @Test
    func attemptJoin_nonConnectedNetworks() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(0, 0, kind: .endPoint, orientation: .north)
            .setTile(1, 0, kind: .endPoint, orientation: .south)
            .setWrapping(false)
            .build()
        let net1 = Network.fromCoordinates(onGrid: grid, [(0, 0)])
        let net2 = Network.fromCoordinates(onGrid: grid, [(1, 0)])

        #expect(net1.attemptJoin(other: net2, onGrid: grid) == nil)
    }

    @Test
    func attemptJoin_connectedNetworks() throws {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(0, 0, kind: .endPoint, orientation: .east)
            .setTile(1, 0, kind: .I, orientation: .west)
            .setWrapping(false)
            .build()
        let net1 = Network.fromCoordinates(onGrid: grid, [(0, 0)])
        let net2 = Network.fromCoordinates(onGrid: grid, [(1, 0)])

        let result = try #require(net1.attemptJoin(other: net2, onGrid: grid))

        #expect(
            result.tileMap ==
            [
                .init(column: 0, row: 0): [.right],
                .init(column: 1, row: 0): [.left, .right],
            ]
        )
    }

    @Test
    func attemptJoin_connectedNetworks_wrapping() throws {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(0, 0, kind: .endPoint, orientation: .west)
            .setTile(1, 0, kind: .I, orientation: .east)
            .setWrapping(true)
            .build()
        let net1 = Network.fromCoordinates(onGrid: grid, [(0, 0)])
        let net2 = Network.fromCoordinates(onGrid: grid, [(1, 0)])

        let result = try #require(net1.attemptJoin(other: net2, onGrid: grid))

        #expect(
            result.tileMap ==
            [
                .init(column: 0, row: 0): [.left],
                .init(column: 1, row: 0): [.left, .right],
            ]
        )
    }

    @Test
    func attemptJoin_connectedNetworks_nonWrapping_returnsNil() throws {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(0, 0, kind: .endPoint, orientation: .west)
            .setTile(1, 0, kind: .I, orientation: .east)
            .setWrapping(false)
            .build()
        let net1 = Network.fromCoordinates(onGrid: grid, [(0, 0)])
        let net2 = Network.fromCoordinates(onGrid: grid, [(1, 0)])

        #expect(net1.attemptJoin(other: net2, onGrid: grid) == nil)
    }

    @Test
    func attemptJoin_overlappingTiles() throws {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(0, 0, kind: .endPoint, orientation: .north)
            .setTile(1, 0, kind: .endPoint, orientation: .south)
            .setTile(0, 1, kind: .endPoint, orientation: .west)
            .setWrapping(true)
            .build()
        let net1 = Network.fromCoordinates(onGrid: grid, [(1, 0), (0, 0)])
        let net2 = Network.fromCoordinates(onGrid: grid, [(1, 0), (0, 1)])

        let result = try #require(net1.attemptJoin(other: net2, onGrid: grid))

        #expect(
            result.tileMap ==
            [
                .init(column: 1, row: 0): [.bottom],
                .init(column: 0, row: 0): [.top],
                .init(column: 0, row: 1): [.left],
            ]
        )
    }

    @Test
    func attemptJoin_doNotJoinIfPortsDoNotConnect() throws {
        let grid = TestGridBuilder(columns: 2, rows: 1)
            .setTile(0, 0, kind: .endPoint, orientation: .east)
            .setTile(1, 0, kind: .endPoint, orientation: .east)
            .setWrapping(true)
            .build()
        let net1 = Network.fromCoordinates(onGrid: grid, [(0, 0)])
        let net2 = Network.fromCoordinates(onGrid: grid, [(1, 0)])

        #expect(net1.attemptJoin(other: net2, onGrid: grid) == nil)
    }

    @Test
    func fromCoordinates() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(0, 0, kind: .endPoint, orientation: .east)
            .setTile(1, 1, kind: .T, orientation: .west)
            .build()

        let result =
            Network.fromCoordinates(
                onGrid: grid,
                [
                    (0, 0),
                    (1, 1),
                ]
            )

        #expect(
            result.tileMap ==
            [
                .init(column: 0, row: 0): [.right],
                .init(column: 1, row: 1): [.left, .top, .bottom],
            ]
        )
    }

    @Test
    func fromLockedTiles() {
        let grid = TestGridBuilder(columns: 3, rows: 3)
            .setTile(0, 0, kind: .L, orientation: .east, locked: true)
            .setTile(0, 1, kind: .I, orientation: .north, locked: true)
            .setTile(0, 2, kind: .I, orientation: .north)
            .build()

        let result = Network.fromLockedTiles(onGrid: grid)

        #expect(result.count == 1)
        #expect(
            result[0].tileMap ==
            [
                .init(column: 0, row: 0): [.bottom, .right],
                .init(column: 0, row: 1): [.top, .bottom],
            ]
        )
    }

    @Test
    func fromLockedTiles_splitNetwork() {
        let grid = TestGridBuilder(columns: 3, rows: 3)
            .setTile(0, 0, kind: .L, orientation: .east, locked: true)
            .setTile(0, 1, kind: .I, orientation: .north)
            .setTile(0, 2, kind: .I, orientation: .north, locked: true)
            .build()

        let result = Network.fromLockedTiles(onGrid: grid)

        #expect(result.count == 2)
        #expect(
            1 ==
            result.count(where: {
                $0.tileMap == [
                    .init(column: 0, row: 0): [.bottom, .right],
                ]
            })
        )
        #expect(
            1 ==
            result.count(where: {
                $0.tileMap == [
                    .init(column: 0, row: 2): [.top, .bottom],
                ]
            })
        )
    }

    @Test
    func allConnectedStartingFrom() {
        let grid = TestGridBuilder(columns: 3, rows: 3)
            .setTile(0, 0, kind: .L, orientation: .east)
            .setTile(0, 1, kind: .endPoint, orientation: .north)
            .build()

        let result = Network.allConnectedStartingFrom(column: 0, row: 0, onGrid: grid)

        #expect(
            result.tileMap ==
            [
                .init(column: 0, row: 0): [.right, .bottom],
                .init(column: 0, row: 1): [.top],
            ]
        )
    }

    @Test
    func allConnectedStartingFrom_handlesLoops() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(0, 0, kind: .L, orientation: .east)
            .setTile(1, 0, kind: .L, orientation: .south)
            .setTile(0, 1, kind: .L, orientation: .north)
            .setTile(1, 1, kind: .L, orientation: .west)
            .build()

        let result = Network.allConnectedStartingFrom(column: 0, row: 0, onGrid: grid)

        #expect(
            result.tileMap ==
            [
                .init(column: 0, row: 0): [.bottom, .right],
                .init(column: 1, row: 0): [.left, .bottom],
                .init(column: 0, row: 1): [.top, .right],
                .init(column: 1, row: 1): [.top, .left],
            ]
        )
    }

    @Test
    func allConnectedStartingFrom_nonWrapping() {
        let grid = TestGridBuilder(columns: 2, rows: 1)
            .setTile(0, 0, kind: .endPoint, orientation: .west)
            .setTile(1, 0, kind: .endPoint, orientation: .east)
            .build()

        let result = Network.allConnectedStartingFrom(column: 0, row: 0, onGrid: grid)

        #expect(
            result.tileMap ==
            [
                .init(column: 0, row: 0): [.left]
            ]
        )
    }

    @Test
    func allConnectedStartingFrom_wrapping() {
        let grid = TestGridBuilder(columns: 2, rows: 1)
            .setTile(0, 0, kind: .endPoint, orientation: .west)
            .setTile(1, 0, kind: .endPoint, orientation: .east)
            .setWrapping(true)
            .build()

        let result = Network.allConnectedStartingFrom(column: 0, row: 0, onGrid: grid)

        #expect(
            result.tileMap ==
            [
                .init(column: 0, row: 0): [.left],
                .init(column: 1, row: 0): [.right],
            ]
        )
    }

    @Test
    func allConnectedStartingFromOnNetwork() {
        let grid = TestGridBuilder(columns: 3, rows: 3)
            .setTile(0, 0, kind: .L, orientation: .east)
            .setTile(0, 1, kind: .endPoint, orientation: .north)
            .build()
        let network = Network.fromCoordinates(
            onGrid: grid,
            [
                (0, 0)
            ]
        )

        let result = Network.allConnectedStartingFrom(
            column: 0,
            row: 0,
            onNetwork: network,
            onGrid: grid
        )

        #expect(
            result.tileMap ==
            [
                .init(column: 0, row: 0): [.right, .bottom],
            ]
        )
    }

    @Test
    func allConnectedStartingFromOnNetwork_stopOnGaps() {
        let grid = TestGridBuilder(columns: 3, rows: 3)
            .setTile(0, 0, kind: .I, orientation: .east)
            .setTile(1, 0, kind: .I, orientation: .east)
            .setTile(2, 0, kind: .L, orientation: .east)
            .build()
        let network = Network.fromCoordinates(
            onGrid: grid,
            [
                (0, 0),
                (2, 0),
            ]
        )

        let result = Network.allConnectedStartingFrom(
            column: 0,
            row: 0,
            onNetwork: network,
            onGrid: grid
        )

        #expect(
            result.tileMap ==
            [
                .init(column: 0, row: 0): [.left, .right],
            ]
        )
    }

    @Test
    func allConnectedStartingFromOnNetwork_handlesLoops() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(0, 0, kind: .L, orientation: .east)
            .setTile(1, 0, kind: .L, orientation: .south)
            .setTile(0, 1, kind: .L, orientation: .north)
            .setTile(1, 1, kind: .L, orientation: .west)
            .build()
        let network = Network.fromGrid(grid)

        let result = Network.allConnectedStartingFrom(
            column: 0,
            row: 0,
            onNetwork: network,
            onGrid: grid
        )

        #expect(
            result.tileMap ==
            [
                .init(column: 0, row: 0): [.bottom, .right],
                .init(column: 1, row: 0): [.left, .bottom],
                .init(column: 0, row: 1): [.top, .right],
                .init(column: 1, row: 1): [.top, .left],
            ]
        )
    }

    @Test
    func allConnectedStartingFromOnNetwork_nonWrapping() {
        let grid = TestGridBuilder(columns: 2, rows: 1)
            .setTile(0, 0, kind: .endPoint, orientation: .west)
            .setTile(1, 0, kind: .endPoint, orientation: .east)
            .build()
        let network = Network.fromGrid(grid)

        let result = Network.allConnectedStartingFrom(
            column: 0,
            row: 0,
            onNetwork: network,
            onGrid: grid
        )

        #expect(
            result.tileMap ==
            [
                .init(column: 0, row: 0): [.left],
            ]
        )
    }

    @Test
    func allConnectedStartingFromOnNetwork_wrapping() {
        let grid = TestGridBuilder(columns: 2, rows: 1)
            .setTile(0, 0, kind: .endPoint, orientation: .west)
            .setTile(1, 0, kind: .endPoint, orientation: .east)
            .setWrapping(true)
            .build()
        let network = Network.fromGrid(grid)

        let result = Network.allConnectedStartingFrom(
            column: 0,
            row: 0,
            onNetwork: network,
            onGrid: grid
        )

        #expect(
            result.tileMap ==
            [
                .init(column: 0, row: 0): [.left],
                .init(column: 1, row: 0): [.right],
            ]
        )
    }

    @Test
    func hashOfCoordinatesMatchByColumnRowOnly() {
        let coord1 = Network.CoordinateAndPorts(column: 0, row: 0, ports: [.left])
        let coord2 = Network.CoordinateAndPorts(column: 0, row: 0, ports: [.right])
        let coord3 = Network.CoordinateAndPorts(column: 1, row: 0, ports: [.left])
        let coord4 = Network.CoordinateAndPorts(column: 1, row: 0, ports: [.right])

        #expect(coord1.hashValue == coord2.hashValue)
        #expect(coord3.hashValue == coord4.hashValue)
        #expect(coord1.hashValue != coord3.hashValue)
        #expect(coord2.hashValue != coord4.hashValue)
    }

    @Test
    func isEarlierInTopBottomLeftRightSweep() {
        let coord0x0 = Network.CoordinateAndPorts(column: 0, row: 0, ports: [])
        let coord1x0 = Network.CoordinateAndPorts(column: 1, row: 0, ports: [])
        let coord1x1 = Network.CoordinateAndPorts(column: 1, row: 1, ports: [])
        let coord0x1 = Network.CoordinateAndPorts(column: 0, row: 1, ports: [])

        #expect(Network.CoordinateAndPorts.isEarlierInTopBottomLeftRightSweep(coord0x0, coord0x1))
        #expect(!Network.CoordinateAndPorts.isEarlierInTopBottomLeftRightSweep(coord0x1, coord0x0))
        #expect(Network.CoordinateAndPorts.isEarlierInTopBottomLeftRightSweep(coord0x0, coord1x0))
        #expect(!Network.CoordinateAndPorts.isEarlierInTopBottomLeftRightSweep(coord1x0, coord0x0))

        #expect(Network.CoordinateAndPorts.isEarlierInTopBottomLeftRightSweep(coord0x0, coord1x1))
        #expect(!Network.CoordinateAndPorts.isEarlierInTopBottomLeftRightSweep(coord1x1, coord0x0))
        #expect(Network.CoordinateAndPorts.isEarlierInTopBottomLeftRightSweep(coord1x0, coord0x1))
        #expect(!Network.CoordinateAndPorts.isEarlierInTopBottomLeftRightSweep(coord0x1, coord1x0))
    }
}
