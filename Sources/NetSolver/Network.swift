/// Represents a sub-network in a Net grid.
/// Contains the tiles that form the network, along with their ports at the time
/// of creation.
struct Network: Equatable, Sendable {
    typealias Coordinates = Grid.CoordinateType

    var tileMap: [Coordinates: Set<EdgePort>] = [:]

    init(tileMap: [Coordinates: Set<EdgePort>]) {
        self.tileMap = tileMap
    }

    init(tiles: Set<CoordinateAndPorts>) {
        for tile in tiles {
            tileMap[tile.asGridCoordinate] = tile.ports
        }
    }

    mutating func insertCoordinate(_ coordinate: CoordinateAndPorts) {
        tileMap[coordinate.asGridCoordinate] = coordinate.ports
    }

    /// Returns `true` if this network contains a tile for a given column/row
    /// combination.
    func hasTile(forColumn column: Int, row: Int) -> Bool {
        tileMap[Coordinates(column: column, row: row)] != nil
    }

    /// Returns tile information for a given column/row in this network, if one
    /// is present.
    func tile(forColumn column: Int, row: Int) -> CoordinateAndPorts? {
        let coordinates = Coordinates(column: column, row: row)

        if let ports = tileMap[coordinates] {
            return CoordinateAndPorts(column: column, row: row, ports: ports)
        }

        return nil
    }

    /// Attempts to merge this network with a given network, returning the result
    /// of the merge, in case no conflicting ports were found in any tiles that
    /// may overlap between the two networks.
    func tryMerging(with other: Network) -> Network? {
        var copy = self

        for (coordinate, edgePorts) in other.tileMap {
            if let existing = copy.tileMap[coordinate], existing != edgePorts {
                return nil
            }

            copy.tileMap[coordinate] = edgePorts
        }

        return copy
    }

    /// Returns `true` if this network contains a tile that neighbors a tile at
    /// the given column/row, with the given port available pointing towards it.
    ///
    /// The provided grid is used to perform grid wrapping and check for barriers.
    func hasConnection(toColumn column: Int, row: Int, port: EdgePort, onGrid grid: Grid) -> Bool {
        let barriers = grid.barriersForTile(atColumn: column, row: row)
        if barriers.contains(port) {
            // If a barrier is present at the requested edge, it cannot be
            // connected with a tile from this network.
            return false
        }

        let neighbor = grid.columnRowByMoving(column: column, row: row, direction: port)
        if
            let tile = self.tile(forColumn: neighbor.column, row: neighbor.row),
            tile.ports.contains(port.opposite)
        {
            return true
        }

        return false
    }

    /// Returns `true` if this network represents a closed network, where all
    /// tiles have ports that only connect to other tiles within this network.
    ///
    /// The provided grid is used to perform grid wrapping.
    func isClosed(onGrid grid: Grid) -> Bool {
        for (coordinate, ports) in tileMap {
            let barriers = grid.barriersForTile(atColumn: coordinate.column, row: coordinate.row)

            for port in ports {
                if barriers.contains(port) {
                    return false
                }

                let coord =
                    grid.columnRowByMoving(
                        column: coordinate.column,
                        row: coordinate.row,
                        direction: port
                    )

                if !hasTile(forColumn: coord.column, row: coord.row) {
                    return false
                }
            }
        }

        return true
    }

    /// Returns `true` if the tiles in this network form any loops.
    /// The provided grid is used to perform grid wrapping and barrier checking.
    func hasLoops(onGrid grid: Grid, splitNetworks: Bool = true) -> Bool {
        if !splitNetworks {
            return _internalHasLoops(onGrid: grid)
        }

        let subNetworks = splitNetwork(onGrid: grid)

        return subNetworks.contains(where: { $0._internalHasLoops(onGrid: grid) })
    }

    /// Returns `true` if this network has the same set of tiles than the given
    /// grid.
    ///
    /// If any of the tiles is out-of-bounds on the given grid, `false` is returned.
    /// Only tile coordinates are checked, current tile ports are ignored.
    ///
    /// Passing `checkInBounds` as `false` skips bounds checking and returns true
    /// simply if the tile counts are the same.
    func isCompleteNetwork(ofGrid grid: Grid, checkInBounds: Bool = true) -> Bool {
        if tileMap.count != grid.tileCount {
            return false
        }

        guard checkInBounds else {
            return true
        }

        return tileMap.keys.allSatisfy(grid.isWithinBounds)
    }

    private func _internalHasLoops(onGrid grid: Grid) -> Bool {
        if tileMap.isEmpty {
            return false
        }

        var visited: Set<CoordinateAndPorts> = []
        var toCheck: [(CoordinateAndPorts, incomingPort: EdgePort?)] = []

        if let (coordinates, ports) = tileMap.first {
            toCheck.append((CoordinateAndPorts(coordinates: coordinates, ports: ports), incomingPort: nil))
        }

        // Queues a tile into the tilesToCheck array in case it has a given port
        // available.
        func queueTile(_ x: Int, _ y: Int, port: EdgePort) {
            guard let tile = self.tile(forColumn: x, row: y) else {
                return
            }

            if tile.ports.contains(port) {
                toCheck.append((tile, port))
            }
        }

        while !toCheck.isEmpty {
            let (coordinates, incomingPort) = toCheck.removeFirst()
            let (inserted, _) = visited.insert(coordinates)
            if !inserted {
                return true
            }

            // Check in all four directions if a tile with a matching port
            // is connected with an available port on the tile
            for port in coordinates.ports where port != incomingPort {
                guard let (nextColumn, nextRow) = grid.unblockedColumnRowByMoving(column: coordinates.column, row: coordinates.row, direction: port) else {
                    continue
                }

                queueTile(nextColumn, nextRow, port: port.opposite)
            }
        }

        return false
    }

    /// Returns a set of tile coordinates from this network that have ports that
    /// do not connect to another tile from this network.
    ///
    /// The resulting set represents the coordinates for tiles that are
    /// unconnected, where ``Coordinate.ports`` maps which ports of the tile are
    /// unconnected.
    ///
    /// The provided grid is used to perform grid wrapping.
    func openPorts(onGrid grid: Grid) -> Set<CoordinateAndPorts> {
        var result: Set<CoordinateAndPorts> = []

        for (coordinates, tilePorts) in tileMap {
            var ports: Set<EdgePort> = []

            let barriers = grid.barriersForTile(atColumn: coordinates.column, row: coordinates.row)

            ports.formUnion(barriers.intersection(tilePorts))

            for port in tilePorts where !barriers.contains(port) {
                let coord =
                    grid.columnRowByMoving(
                        column: coordinates.column,
                        row: coordinates.row,
                        direction: port
                    )

                if !hasTile(forColumn: coord.column, row: coord.row) {
                    ports.insert(port)
                }
            }

            if !ports.isEmpty {
                result.insert(CoordinateAndPorts(column: coordinates.column, row: coordinates.row, ports: ports))
            }
        }

        return result
    }

    /// Attempts to split this network into its subcomponents, composed of smaller
    /// subsets of tiles from this network which are connected by ports.
    ///
    /// If this network is indivisible, the resulting array has length 1, and if
    /// this network is empty, the result is empty as well.
    ///
    /// The provided grid is used to perform grid wrapping.
    func splitNetwork(onGrid grid: Grid) -> [Network] {
        var copy = self
        var result: [Network] = []

        while let (coordinates, _) = copy.tileMap.first {
            let connected = Network.allConnectedStartingFrom(
                column: coordinates.column,
                row: coordinates.row,
                onNetwork: copy,
                onGrid: grid
            )

            for other in connected.tileMap.keys {
                copy.tileMap.removeValue(forKey: other)
            }

            result.append(connected)
        }

        return result
    }

    /// Attempts to join this network with another, returning a single connected
    /// network.
    ///
    /// If there are no connections between any of the network tiles via tile
    /// ports, `nil` is returned, instead.
    /// If one or more tile coordinates are shared between the two networks, the
    /// result is a single Network containing both tile lists.
    ///
    /// Assumes that the same tile coordinates share the same current ports on
    /// both `self` and `other`.
    ///
    /// Barriers on the grid prevent networks from being joined.
    ///
    /// The provided grid is used to perform grid wrapping.
    func attemptJoin(other: Network, onGrid grid: Grid) -> Network? {
        func flushList() -> Network {
            let merged = tileMap.merging(other.tileMap, uniquingKeysWith: { $1 })
            return Network(tileMap: merged)
        }

        for (coordinate, ports) in tileMap {
            if other.hasTile(forColumn: coordinate.column, row: coordinate.row) {
                return flushList()
            }

            for port in ports {
                guard
                    other.hasConnection(
                        toColumn: coordinate.column,
                        row: coordinate.row,
                        port: port,
                        onGrid: grid
                    )
                else {
                    continue
                }

                return flushList()
            }
        }

        return nil
    }

    struct CoordinateAndPorts: Hashable, Sendable {
        var column: Int
        var row: Int
        var ports: Set<EdgePort>

        var asGridCoordinate: Coordinates {
            .init(column: column, row: row)
        }

        init(column: Int, row: Int, ports: Set<EdgePort>) {
            self.column = column
            self.row = row
            self.ports = ports
        }

        init(coordinates: Coordinates, ports: Set<EdgePort>) {
            self.column = coordinates.column
            self.row = coordinates.row
            self.ports = ports
        }

        func hasOpenPort(_ port: EdgePort) -> Bool {
            ports.contains(port)
        }

        func withUnblockedNeighborTiles(
            in grid: Grid,
            _ closure: (_ column: Int, _ row: Int, _ port: EdgePort) -> Void
        ) {
            for port in ports {
                guard !grid.hasBarrier(fromColumn: column, row: row, direction: port) else {
                    continue
                }

                let (column, row) = grid.columnRowByMoving(column: column, row: row, direction: port)
                closure(column, row, port)
            }
        }

        func hash(into hasher: inout Hasher) {
            hasher.combine(column)
            hasher.combine(row)
        }
    }
}

extension Network {
    /// Creates a network from the given list of coordinates, fetching information
    /// about tile ports from the provided grid.
    static func fromCoordinates(onGrid grid: Grid, _ coordinates: [(column: Int, row: Int)]) -> Network {
        var result = Network(tiles: [])

        for coord in coordinates {
            let tile = grid[column: coord.column, row: coord.row]

            let netCoord = CoordinateAndPorts(column: coord.column, row: coord.row, ports: tile.ports)
            result.insertCoordinate(netCoord)
        }

        return result
    }

    /// Creates a single network that is formed out of all the tiles of a grid.
    /// The resulting network may contain unconnected sub-networks, if they are
    /// present in the underlying grid.
    static func fromGrid(_ grid: Grid) -> Network {
        var network = Network(tiles: [])

        for row in 0..<grid.rows {
            for column in 0..<grid.columns {
                let tile = grid[column: column, row: row]

                network.insertCoordinate(CoordinateAndPorts(column: column, row: row, ports: tile.ports))
            }
        }

        return network
    }

    /// Creates a list of networks formed by the currently locked tiles on a grid.
    static func fromLockedTiles(onGrid grid: Grid) -> [Network] {
        var network = Network(tiles: [])

        for row in 0..<grid.rows {
            for column in 0..<grid.columns {
                let tile = grid[column: column, row: row]
                guard tile.isLocked else {
                    continue
                }

                network.insertCoordinate(CoordinateAndPorts(column: column, row: row, ports: tile.ports))
            }
        }

        return network.splitNetwork(onGrid: grid)
    }

    /// Creates a network by spanning all connected tiles starting from a tile
    /// at a given column/row combination.
    ///
    /// Barriers are taking into consideration when traversing the grid.
    static func allConnectedStartingFrom(column: Int, row: Int, onGrid grid: Grid) -> Network {
        var tiles: Set<CoordinateAndPorts> = []
        var queue: [(column: Int, row: Int)] = [(column, row)]

        while !queue.isEmpty {
            let current = queue.removeFirst()

            if tiles.contains(where: { ($0.column, $0.row) == current }) {
                continue
            }

            let tile = grid[column: current.column, row: current.row]
            let barriers = grid.barriersForTile(atColumn: current.column, row: current.row)

            tiles.insert(CoordinateAndPorts(column: current.column, row: current.row, ports: tile.ports))

            for port in tile.ports where !barriers.contains(port) {
                let neighbor = grid.columnRowByMoving(
                    column: current.column,
                    row: current.row,
                    direction: port
                )
                let neighborPorts = grid[column: neighbor.column, row: neighbor.row]

                if neighborPorts.ports.contains(port.opposite) {
                    queue.append(neighbor)
                }
            }
        }

        return Network(tiles: tiles)
    }

    /// Creates a network by spanning all connected tiles starting from a tile
    /// at a given column/row combination on a given Network.
    ///
    /// The resulting Network only spans as far as the connected tiles within
    /// the provided Network, not skipping gaps for tiles that are missing but
    /// connected on the underlying grid.
    ///
    /// Barriers are taking into consideration when traversing the grid.
    static func allConnectedStartingFrom(
        column: Int,
        row: Int,
        onNetwork network: Network,
        onGrid grid: Grid
    ) -> Network {
        guard let start = network.tile(forColumn: column, row: row) else {
            return Network(tiles: [])
        }

        var tiles: Set<CoordinateAndPorts> = []
        var queue: [CoordinateAndPorts] = [start]

        while !queue.isEmpty {
            let current = queue.removeFirst()
            if !tiles.insert(current).inserted {
                continue
            }

            let barriers = grid.barriersForTile(atColumn: current.column, row: current.row)

            for port in current.ports where !barriers.contains(port) {
                let neighbor = grid.columnRowByMoving(
                    column: current.column,
                    row: current.row,
                    direction: port
                )

                if let next = network.tile(forColumn: neighbor.column, row: neighbor.row) {
                    if next.ports.contains(port.opposite) {
                        queue.append(next)
                    }
                }
            }
        }

        return Network(tiles: tiles)
    }
}

extension Network.CoordinateAndPorts {
    /// Returns `true` if `coord1` comes first in a top-bottom/left-right sweep
    /// of the grid compared to `coord2`, `false` otherwise.
    ///
    /// Used to sort coordinates according to a top-bottom/left-right sweep of
    /// the grid.
    static func isEarlierInTopBottomLeftRightSweep(_ coord1: Self, _ coord2: Self) -> Bool {
        if coord1.row < coord2.row {
            return true
        }
        if coord1.row == coord2.row {
            if coord1.column < coord2.column {
                return true
            }
        }

        return false
    }
}
