/// Solver step which cross-checks possible orientations with available and
/// unavailable ingoing ports, reducing the possible orientation set.
///
/// End results can be a reduction of possible orientations, or a lock in case
/// only one possible orientation was detected.
///
/// Also marks grids as invalid, in case the possible orientation set is
/// incompatible with guaranteed incoming edges or required outgoing edges.
struct GeneralTileCheckSolverStep: NetSolverStep, Sendable {
    var column: Int
    var row: Int

    func apply(on grid: Grid, delegate: NetSolverDelegate) -> [GridAction] {
        let tile = grid[column: column, row: row]
        if tile.isLocked {
            return []
        }

        let required =
            delegate
            .requiredPortsForTile(atColumn: column, row: row)

        let unavailableIncoming =
            delegate
            .unavailableIncomingPortsForTile(atColumn: column, row: row)

        let unavailableOutgoing =
            delegate
            .guaranteedOutgoingUnavailablePortsForTile(atColumn: column, row: row)
            .union(unavailableIncoming)

        // If required set has items in common with guaranteed unavailable set,
        // the grid is invalid.
        if !required.isDisjoint(with: unavailableOutgoing) {
            return [.markAsInvalid]
        }

        // If unavailable incoming ports match all available orientations of a
        // tile, the grid is invalid.
        let availableOrientations = tile.orientations(excludingPorts: unavailableOutgoing)
        if availableOrientations.isEmpty {
            return [.markAsInvalid]
        }

        let possible = delegate.possibleOrientationsForTile(atColumn: column, row: row)

        // Report impossible orientations of the tile based on the required ports
        let remainingSet =
            tile
            .orientations(includingPorts: required)
            .intersection(availableOrientations)

        let reversedRemaining =
            possible
            .subtracting(remainingSet)
            .normalizedByPortSet(onTileKind: tile.kind)

        if !reversedRemaining.isEmpty {
            // Detect ports that will become unavailable when the set of impossible
            // orientations is reported and propagate them to neighboring tiles
            var unavailablePorts = tile.commonUnavailablePorts(orientations: remainingSet)

            // Remove from set ports that are already reported as unavailable
            unavailablePorts.subtract(unavailableIncoming)

            let actionsForNeighboringTiles: [GridAction] = unavailablePorts.sorted().map {
                let (col, row) = grid.columnRowByMoving(column: column, row: row, direction: $0)

                return .markUnavailableIngoing(column: col, row: row, [$0.opposite])
            }

            let remaining = possible.subtracting(reversedRemaining)
            if remaining.count == 1, let first = remaining.first {
                return [
                    .lockOrientation(column: column, row: row, orientation: first)
                ] + actionsForNeighboringTiles
            }

            return [
                .markImpossibleOrientations(column: column, row: row, reversedRemaining)
            ] + actionsForNeighboringTiles
        }

        return []
    }
}
