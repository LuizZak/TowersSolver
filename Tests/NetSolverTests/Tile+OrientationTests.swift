import Testing

@testable import NetSolver

struct Tile_OrientationTests {
    @Test
    func orientationsForKindIncludingPorts_lineTile() {
        #expect(
            Tile.orientationsForKind(kind: .I, includingPorts: []) ==
            [.north, .east, .south, .west]
        )
        #expect(
            Tile.orientationsForKind(kind: .I, includingPorts: [.top]) ==
            [.north, .south]
        )
        #expect(
            Tile.orientationsForKind(kind: .I, includingPorts: [.right]) ==
            [.east, .west]
        )
        #expect(
            Tile.orientationsForKind(kind: .I, includingPorts: [.bottom]) ==
            [.north, .south]
        )
        #expect(
            Tile.orientationsForKind(kind: .I, includingPorts: [.left]) ==
            [.east, .west]
        )
    }

    @Test
    func orientationsForKindIncludingPorts_cornerTile() {
        #expect(
            Tile.orientationsForKind(kind: .L, includingPorts: []) ==
            [.north, .east, .south, .west]
        )
        #expect(
            Tile.orientationsForKind(kind: .L, includingPorts: [.top]) ==
            [.north, .west]
        )
        #expect(
            Tile.orientationsForKind(kind: .L, includingPorts: [.right]) ==
            [.north, .east]
        )
        #expect(
            Tile.orientationsForKind(kind: .L, includingPorts: [.bottom]) ==
            [.east, .south]
        )
        #expect(
            Tile.orientationsForKind(kind: .L, includingPorts: [.left]) ==
            [.south, .west]
        )
    }

    @Test
    func orientationsForKindIncludingPorts_tripleTile() {
        #expect(
            Tile.orientationsForKind(kind: .T, includingPorts: []) ==
            [.north, .east, .south, .west]
        )
        #expect(
            Tile.orientationsForKind(kind: .T, includingPorts: [.top]) ==
            [.west, .north, .east]
        )
        #expect(
            Tile.orientationsForKind(kind: .T, includingPorts: [.right]) ==
            [.north, .east, .south]
        )
        #expect(
            Tile.orientationsForKind(kind: .T, includingPorts: [.bottom]) ==
            [.east, .south, .west]
        )
        #expect(
            Tile.orientationsForKind(kind: .T, includingPorts: [.left]) ==
            [.south, .west, .north]
        )
    }

    @Test
    func orientationsForKindIncludingPorts_endPoint() {
        #expect(
            Tile.orientationsForKind(kind: .endPoint, includingPorts: []) ==
            [.north, .east, .south, .west]
        )
        #expect(
            Tile.orientationsForKind(kind: .endPoint, includingPorts: [.top]) ==
            [.north]
        )
        #expect(
            Tile.orientationsForKind(kind: .endPoint, includingPorts: [.right]) ==
            [.east]
        )
        #expect(
            Tile.orientationsForKind(kind: .endPoint, includingPorts: [.bottom]) ==
            [.south]
        )
        #expect(
            Tile.orientationsForKind(kind: .endPoint, includingPorts: [.left]) ==
            [.west]
        )
    }

    @Test
    func orientationsForKindIncludingPorts() {
        #expect(
            Tile.orientationsForKind(kind: .I, includingPorts: [.top, .left]).isEmpty
        )
        #expect(
            Tile.orientationsForKind(kind: .L, includingPorts: [.top, .left]) ==
            [.west]
        )
        #expect(
            Tile.orientationsForKind(kind: .T, includingPorts: [.top, .left]) ==
            [.west, .north]
        )
        #expect(
            Tile.orientationsForKind(kind: .L, includingPorts: [.bottom]) ==
            [.east, .south]
        )
        #expect(
            Tile.orientationsForKind(
                kind: .endPoint,
                includingPorts: [.top, .left, .right, .bottom]
            ).isEmpty
        )
    }

    @Test
    func orientationsForKindExcludingPorts_lineTile() {
        #expect(
            Tile.orientationsForKind(kind: .I, excludingPorts: []) ==
            [.north, .west, .east, .south]
        )
        #expect(
            Tile.orientationsForKind(kind: .I, excludingPorts: [.top]) ==
            [.east, .west]
        )
        #expect(
            Tile.orientationsForKind(kind: .I, excludingPorts: [.right]) ==
            [.north, .south]
        )
        #expect(
            Tile.orientationsForKind(kind: .I, excludingPorts: [.bottom]) ==
            [.east, .west]
        )
        #expect(
            Tile.orientationsForKind(kind: .I, excludingPorts: [.left]) ==
            [.north, .south]
        )
    }

    @Test
    func orientationsForKindExcludingPorts_cornerTile() {
        #expect(
            Tile.orientationsForKind(kind: .L, excludingPorts: []) ==
            [.north, .west, .east, .south]
        )
        #expect(
            Tile.orientationsForKind(kind: .L, excludingPorts: [.top]) ==
            [.east, .south]
        )
        #expect(
            Tile.orientationsForKind(kind: .L, excludingPorts: [.right]) ==
            [.south, .west]
        )
        #expect(
            Tile.orientationsForKind(kind: .L, excludingPorts: [.bottom]) ==
            [.west, .north]
        )
        #expect(
            Tile.orientationsForKind(kind: .L, excludingPorts: [.left]) ==
            [.north, .east]
        )
    }

    @Test
    func orientationsForKindExcludingPorts_tripleTile() {
        #expect(
            Tile.orientationsForKind(kind: .T, excludingPorts: []) ==
            [.north, .west, .east, .south]
        )
        #expect(
            Tile.orientationsForKind(kind: .T, excludingPorts: [.top]) ==
            [.south]
        )
        #expect(
            Tile.orientationsForKind(kind: .T, excludingPorts: [.right]) ==
            [.west]
        )
        #expect(
            Tile.orientationsForKind(kind: .T, excludingPorts: [.bottom]) ==
            [.north]
        )
        #expect(
            Tile.orientationsForKind(kind: .T, excludingPorts: [.left]) ==
            [.east]
        )
    }

    @Test
    func orientationsForKindExcludingPorts_endPoint() {
        #expect(
            Tile.orientationsForKind(kind: .endPoint, excludingPorts: []) ==
            [.north, .west, .east, .south]
        )
        #expect(
            Tile.orientationsForKind(kind: .endPoint, excludingPorts: [.top]) ==
            [.west, .east, .south]
        )
        #expect(
            Tile.orientationsForKind(kind: .endPoint, excludingPorts: [.right]) ==
            [.north, .south, .west]
        )
        #expect(
            Tile.orientationsForKind(kind: .endPoint, excludingPorts: [.bottom]) ==
            [.east, .west, .north]
        )
        #expect(
            Tile.orientationsForKind(kind: .endPoint, excludingPorts: [.left]) ==
            [.south, .north, .east]
        )
    }

    @Test
    func orientationsForKindExcludingPorts() {
        #expect(
            Tile.orientationsForKind(kind: .I, excludingPorts: [.top, .left]).isEmpty
        )
        #expect(
            Tile.orientationsForKind(kind: .L, excludingPorts: [.top, .left]) ==
            [.east]
        )
        #expect(
            Tile.orientationsForKind(kind: .T, excludingPorts: [.top, .left]).isEmpty
        )
        #expect(
            Tile.orientationsForKind(kind: .L, excludingPorts: [.bottom]) ==
            [.west, .north]
        )
        #expect(
            Tile.orientationsForKind(
                kind: .endPoint,
                excludingPorts: [.top, .left, .right, .bottom]
            ).isEmpty
        )
    }

    @Test
    func leftRotated() {
        #expect(Tile.Orientation.north.leftRotated == .west)
        #expect(Tile.Orientation.east.leftRotated == .north)
        #expect(Tile.Orientation.south.leftRotated == .east)
        #expect(Tile.Orientation.west.leftRotated == .south)
    }

    @Test
    func rightRotated() {
        #expect(Tile.Orientation.north.rightRotated == .east)
        #expect(Tile.Orientation.east.rightRotated == .south)
        #expect(Tile.Orientation.south.rightRotated == .west)
        #expect(Tile.Orientation.west.rightRotated == .north)
    }

    @Test
    func rotateLeft() {
        var sut = Tile.Orientation.north

        sut.rotateLeft()
        #expect(sut == .west)
        sut.rotateLeft()
        #expect(sut == .south)
        sut.rotateLeft()
        #expect(sut == .east)
        sut.rotateLeft()
        #expect(sut == .north)
    }

    @Test
    func rotateRight() {
        var sut = Tile.Orientation.north

        sut.rotateRight()
        #expect(sut == .east)
        sut.rotateRight()
        #expect(sut == .south)
        sut.rotateRight()
        #expect(sut == .west)
        sut.rotateRight()
        #expect(sut == .north)
    }

    @Test
    func normalizedByPortSetOnTileKind_lineTile() {
        let set = Set(Tile.Orientation.allCases)

        #expect(set.normalizedByPortSet(onTileKind: .I) == [.north, .east])
    }

    @Test
    func normalizedByPortSetOnTileKind_lineTile_southWest() {
        let set: Set<Tile.Orientation> = [.south, .west]

        #expect(set.normalizedByPortSet(onTileKind: .I) == [.south, .west])
    }

    @Test
    func normalizedByPortSetOnTileKind_cornerTile() {
        let set = Set(Tile.Orientation.allCases)

        #expect(set.normalizedByPortSet(onTileKind: .L) == [.north, .east, .south, .west])
    }

    @Test
    func normalizedByPortSetOnTileKind_tripleTile() {
        let set = Set(Tile.Orientation.allCases)

        #expect(set.normalizedByPortSet(onTileKind: .T) == [.north, .east, .south, .west])
    }

    @Test
    func normalizedByPortSetOnTileKind_endPoint() {
        let set = Set(Tile.Orientation.allCases)

        #expect(
            set.normalizedByPortSet(onTileKind: .endPoint) ==
            [.north, .east, .south, .west]
        )
    }

    @Test
    func description() {
        #expect(Tile.Orientation.north.description == "north")
        #expect(Tile.Orientation.east.description == "east")
        #expect(Tile.Orientation.south.description == "south")
        #expect(Tile.Orientation.west.description == "west")
    }
}
