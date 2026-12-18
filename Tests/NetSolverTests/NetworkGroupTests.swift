import Testing
import Geometry

@testable import NetSolver

struct NetworkGroupTests {
    @Test
    func fromLockedGrid_disparateNetworks() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setWrapping(true)
            .setTile(0, 0, kind: .endPoint, orientation: .south, locked: true)
            .setTile(1, 0, kind: .endPoint, orientation: .south, locked: true)
            .setTile(0, 1, kind: .I, orientation: .west)
            .setTile(1, 1, kind: .T, orientation: .south)
            .build()

        let sut = NetworkGroup.fromLockedGrid(onGrid: grid)

        #expect(sut.networks.count == 2)
        #expect(sut.isValid)
    }

    @Test
    func insertCoordinate_disconnected() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setWrapping(true)
            .setTile(0, 0, kind: .L, orientation: .north)
            .setTile(1, 0, kind: .I, orientation: .west)
            .setTile(0, 1, kind: .endPoint, orientation: .west, locked: true)
            .setTile(1, 1, kind: .T, orientation: .south)
            .build()
        var sut = NetworkGroup.fromLockedGrid(onGrid: grid)

        sut.insertCoordinate(.init(column: 1, row: 0, ports: [.top, .right]), fromGrid: grid)

        #expect(sut.networks.count == 2)
        #expect(sut.isValid)
    }

    @Test
    func insertCoordinate_mergingOneNetwork() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setWrapping(true)
            .setTile(0, 0, kind: .L, orientation: .north, locked: true)
            .setTile(1, 0, kind: .I, orientation: .west)
            .setTile(0, 1, kind: .endPoint, orientation: .west)
            .setTile(1, 1, kind: .T, orientation: .south)
            .build()
        var sut = NetworkGroup.fromLockedGrid(onGrid: grid)

        sut.insertCoordinate(.init(column: 1, row: 0, ports: [.left, .bottom]), fromGrid: grid)

        #expect(sut.networks.count == 1)
        #expect(sut.isValid)
    }

    @Test
    func insertCoordinate_mergingOneNetwork_atTwoPoints() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(0, 0, kind: .L, orientation: .east, locked: true)
            .setTile(1, 0, kind: .L, orientation: .south, locked: true)
            .setTile(0, 1, kind: .L, orientation: .west)
            .setTile(1, 1, kind: .L, orientation: .west, locked: true)
            .build()
        var sut = NetworkGroup.fromLockedGrid(onGrid: grid)

        sut.insertCoordinate(.init(column: 0, row: 1, ports: [.top, .right]), fromGrid: grid)

        #expect(sut.networks.count == 1)
        #expect(!sut.isValid)
    }

    @Test
    func insertCoordinate_mergingTwoNetworks() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(0, 0, kind: .endPoint, orientation: .east, locked: true)
            .setTile(1, 0, kind: .L, orientation: .north)
            .setTile(0, 1, kind: .T, orientation: .south)
            .setTile(1, 1, kind: .endPoint, orientation: .north, locked: true)
            .build()
        var sut = NetworkGroup.fromLockedGrid(onGrid: grid)

        sut.insertCoordinate(.init(column: 1, row: 0, ports: [.left, .bottom]), fromGrid: grid)

        let expectedTileMap: [Coordinates: Set<EdgePort>] = [
            Coordinates(column: 0, row: 0): [.right],
            Coordinates(column: 1, row: 0): [.left, .bottom],
            Coordinates(column: 1, row: 1): [.top],
        ]

        #expect(sut.networks.count == 1)
        #expect(sut.networks[0].tileMap == expectedTileMap)
        #expect(sut.isValid)
    }

    @Test
    func insertCoordinate_invalidMerge() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setWrapping(true)
            .setTile(0, 0, kind: .L, orientation: .north, locked: true)
            .setTile(1, 0, kind: .L, orientation: .north)
            .setTile(0, 1, kind: .T, orientation: .south)
            .setTile(1, 1, kind: .endPoint, orientation: .north)
            .build()
        var sut = NetworkGroup.fromLockedGrid(onGrid: grid)

        sut.insertCoordinate(.init(column: 1, row: 0, ports: [.top, .right]), fromGrid: grid)

        #expect(sut.networks.count == 2)
        #expect(!sut.isValid)
    }
}
