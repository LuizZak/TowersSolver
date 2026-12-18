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

                if !otherTile.hasOpenPort(outPort.opposite) {
                    isValid = false
                } else {
                    if adjacent.contains(i) {
                        // Loop found!
                        isValid = false
                    } else {
                        adjacent.append(i)
                    }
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
