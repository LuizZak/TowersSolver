import Geometry

/// A grouping of multiple disconnected networks.
///
/// Changes to the network group can be made to merge the sub networks.
struct NetworkGroup: Equatable, Sendable {
    var networks: [Network] = []

    /// Whether at any point after creating this network group, a new coordinate
    /// was inserted that conflicts with one or more networks.
    var isValid: Bool = true

    /// Inserts a given coordinate into this network group, merging together any
    /// networks that happen to share a tile with the given coordinate's ports.
    mutating func insertCoordinate(
        _ coordinate: Network.CoordinateAndPorts,
        fromGrid grid: Grid
    ) {
        var adjacent: [Int] = []

        for (i, network) in networks.enumerated() {
            coordinate.withUnblockedNeighborTiles(in: grid) { (column, row, outPort) in
                // Invalidate the group in case the tile points to a barrier
                if grid.hasBarrier(fromColumn: column, row: row, direction: outPort.opposite) {
                    isValid = false
                }

                guard let otherTile = network.tile(forColumn: column, row: row) else {
                    return
                }

                // Locking tile is pointing to a tile that does not have a matching
                // open port
                if !otherTile.hasOpenPort(outPort.opposite) {
                    isValid = false
                } else if adjacent.contains(i) {
                    // Loop found!
                    isValid = false
                } else {
                    adjacent.append(i)
                }
            }
        }

        // Merge networks
        if adjacent.isEmpty {
            let network = Network(tiles: [coordinate])
            networks.append(network)
        } else if adjacent.count == 1 {
            networks[adjacent[0]].insertCoordinate(coordinate)
        } else {
            let targetIndex = adjacent[0]
            networks[targetIndex].insertCoordinate(coordinate)

            for index in (1..<adjacent.count).reversed() {
                let networkIndex = adjacent[index]
                let incoming = networks[networkIndex]
                if let merged = networks[targetIndex].tryMerging(with: incoming) {
                    networks[targetIndex] = merged
                } else {
                    isValid = false
                }

                networks.remove(at: networkIndex)
            }
        }
    }

    /// Returns the index of the network that contains a given tile in this
    /// network group.
    ///
    /// Returns `nil` in case no network contains the given coordinates.
    func networkIndex(at coordinate: Coordinates) -> Int? {
        for (i, network) in networks.enumerated() {
            if network.hasTile(forColumn: coordinate.column, row: coordinate.row) {
                return i
            }
        }

        return nil
    }

    /// Returns the indices of networks that have an open port pointing to a given
    /// tile coordinates.
    ///
    /// The same index may appear multiple times, which may either indicate that
    /// the tile is locked and belongs to a single network, or indicates that
    /// the tile is unlocked and the grid has a loop.
    func openPortNetworksSurrounding(column: Int, row: Int, onGrid grid: Grid) -> [Int] {
        var result: [Int] = []

        for (i, network) in networks.enumerated() {
            grid.withNeighborUnblockedCoordinatesAndPorts(column: column, row: row) { neighbor, port in
                if let tile = network.tile(forColumn: neighbor.column, row: neighbor.row) {
                    if tile.ports.contains(port.opposite) {
                        result.append(i)
                    }
                }
            }
        }

        return result
    }

    /// Returns whether a tile at a given column and row has a loop surrounding
    /// it, if it were to be locked.
    ///
    /// If the tile at that coordinate is unlocked, `false` is returned, instead.
    func hasLoopsSurrounding(column: Int, row: Int, onGrid grid: Grid) -> Bool {
        guard !grid[column: column, row: row].isLocked else {
            return false
        }

        for network in networks {
            var hasSeen = false
            var hasLoop = false

            grid.withNeighborUnblockedCoordinatesAndPorts(column: column, row: row) { neighbor, port in
                if let tile = network.tile(forColumn: neighbor.column, row: neighbor.row) {
                    if tile.ports.contains(port.opposite) {
                        if hasSeen {
                            hasLoop = true
                        }

                        hasSeen = true
                    }
                }
            }

            if hasLoop {
                return true
            }
        }

        return false
    }

    /// Returns whether this network group represents an invalid network of locked
    /// tiles when applied to a given grid.
    func isInvalid(onGrid grid: Grid) -> Bool {
        if !isValid {
            return true
        }

        if networks.count > 1 {
            if networks.contains(where: { $0.isClosed(onGrid: grid) }) {
                return true
            }
        }

        return false
    }

    /// Creates a network group formed by the currently locked tiles on a grid.
    static func fromLockedGrid(onGrid grid: Grid) -> NetworkGroup {
        let controller = NetGridController(grid: grid)

        let networks = Network.fromLockedTiles(onGrid: grid)

        return NetworkGroup(networks: networks, isValid: !controller.isInvalid())
    }
}
