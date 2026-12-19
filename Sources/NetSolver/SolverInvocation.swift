import Commons
import Geometry

final class SolverInvocation {
    private typealias GuessMove = (column: Int, row: Int, orientation: Tile.Orientation)

    private var _generalCheckCoords: Set<Coordinates> = []

    var steps: [NetSolverStep] = []
    var grid: Grid
    var lockedNetwork: NetworkGroup
    var metadata: GridMetadata
    var isValid = true
    var maxGuesses: Int = 5
    var isSubSolver = false

    init(grid: Grid) {
        self.grid = grid
        self.metadata = GridMetadata(forGrid: grid)
        self.lockedNetwork = NetworkGroup.fromLockedGrid(onGrid: grid)

        _initPossibleOrientationsSet()
    }

    init(grid: Grid, metadata: GridMetadata, lockedNetwork: NetworkGroup) {
        self.grid = grid
        self.metadata = metadata
        self.lockedNetwork = lockedNetwork
    }

    private func _initPossibleOrientationsSet() {
        for row in 0..<grid.rows {
            for column in 0..<grid.columns {
                let tile = grid[column: column, row: row]

                let orientationSet =
                    Set(Tile.Orientation.allCases)
                    .normalizedByPortSet(onTileKind: tile.kind)

                metadata.setPossibleOrientations(column: column, row: row, orientationSet)
            }
        }
    }

    func markIsInvalid() {
        isValid = false
    }

    /// Apply all currently enqueued solver steps
    func apply() -> SolverInvocationResult {
        performSolverSteps()

        let state: SolverState
        let controller = NetGridController(grid: grid)

        if isValid && !lockedNetwork.isInvalid(onGrid: grid) {
            state = controller.isSolved() ? .solved : .unsolved
        } else {
            state = .unsolvable
        }

        return SolverInvocationResult(state: state, grid: grid)
    }

    func performSolverSteps() {
        while let step = _dequeueStep(), isValid {
            let actions = step.apply(on: grid, delegate: self)
            performGridActions(actions)
        }
    }

    func performGridActions(_ actions: [GridAction]) {
        var changedTiles: Set<Coordinates> = []

        for action in actions {
            if let coord = performGridAction(action) {
                changedTiles.insert(coord)
            }

            if !isValid {
                break
            }
        }

        for coord in changedTiles {
            _propagateTileCheck(column: coord.column, row: coord.row)
            _invalidateNeighborCaches(column: coord.column, row: coord.row)
        }
    }

    func lockOrientation(column: Int, row: Int, orientation: Tile.Orientation) {
        let tile = grid[column: column, row: row]
        if tile.isLocked && tile.orientation == orientation {
            return
        }

        grid[column: column, row: row].isLocked = true
        grid[column: column, row: row].orientation = orientation

        let ports = grid[column: column, row: row].ports

        let coordinate = Coordinates(column: column, row: row)
        let coordinateAndPorts = Network.CoordinateAndPorts(coordinates: coordinate, ports: ports)
        lockedNetwork.insertCoordinate(coordinateAndPorts, fromGrid: grid)

        if !lockedNetwork.isValid {
            markIsInvalid()
        }
    }

    func performGridAction(_ action: GridAction) -> Coordinates? {
        switch action {
        case .markAsInvalid:
            markIsInvalid()

            return nil

        case let .lockOrientation(column, row, orientation):
            if grid[column: column, row: row].isLocked {
                return nil
            }

            lockOrientation(column: column, row: row, orientation: orientation)

            return Coordinates(column: column, row: row)

        case let .markUnavailableIngoing(column, row, ports):
            // Figure out which orientations require the ports mentioned and
            // remove them from the allowed set
            let possible = metadata.possibleOrientations(column: column, row: row)
            let available = grid[column: column, row: row].orientations(excludingPorts: ports)
            guard !available.isDisjoint(with: possible) else {
                return nil
            }

            return performGridAction(
                .markImpossibleOrientations(
                    column: column,
                    row: row,
                    Set(Tile.Orientation.allCases).subtracting(available)
                )
            )

        case let .markImpossibleOrientations(column, row, orientations):
            let possible = metadata.possibleOrientations(column: column, row: row)
            var remaining = possible.subtracting(orientations)
            guard !remaining.isEmpty else {
                return nil
            }

            let tile = grid[column: column, row: row]

            remaining =
                remaining
                .normalizedByPortSet(onTileKind: tile.kind)

            metadata.setPossibleOrientations(column: column, row: row, remaining)

            // Possible orientation set contains only one item - lock tile on the
            // specified orientation
            if remaining.count == 1, let first = remaining.first {
                lockOrientation(column: column, row: row, orientation: first)
            } else if remaining.isEmpty {
                // Possible orientation set is empty - mark grid as invalid
                markIsInvalid()
            }

            return Coordinates(column: column, row: row)
        }
    }

    func performGuessMoves() -> GuessMovesResult {
        guard maxGuesses > 0 else {
            return .guessesExhausted
        }

        var guesses = _generateGuessMoves()

        while maxGuesses > 0, let next = guesses.popLast() {
            let subSolver = makeSubSolver()
            subSolver.lockOrientation(
                column: next.column,
                row: next.row,
                orientation: next.orientation
            )
            subSolver._propagateTileCheck(column: next.column, row: next.row)
            subSolver._invalidateNeighborCaches(column: next.column, row: next.row)

            maxGuesses -= 1

            let result = subSolver.apply()

            switch result.state {
            case .solved:
                self.grid = result.grid
                self.metadata = subSolver.metadata
                self.lockedNetwork = subSolver.lockedNetwork
                return .gridSolved(result.grid)

            case .invalid, .unsolvable:
                let coord = performGridAction(
                    .markImpossibleOrientations(
                        column: next.column,
                        row: next.row,
                        [next.orientation]
                    )
                )
                if !isValid {
                    return .gridInvalid
                }

                if let coord {
                    _propagateTileCheck(column: next.column, row: next.row)
                    _invalidateNeighborCaches(column: coord.column, row: coord.row)
                    return .gridChanged
                }

                return .gridUnchanged

            case .unsolved:
                continue
            }
        }

        return .guessesExhausted
    }

    func makeSubSolver() -> SolverInvocation {
        let solver = SolverInvocation(grid: grid, metadata: metadata, lockedNetwork: lockedNetwork)
        solver.maxGuesses = maxGuesses - 1
        solver.isValid = isValid
        solver.isSubSolver = true

        return solver
    }

    private func _dequeueStep() -> NetSolverStep? {
        if !steps.isEmpty {
            let next = steps.removeFirst()
            return next
        }

        if let next = _generalCheckCoords.first {
            _generalCheckCoords.remove(next)

            return GeneralTileCheckSolverStep(column: next.column, row: next.row)
        }

        return nil
    }

    private func _invalidateNeighborCaches(column: Int, row: Int) {
        let coord = Coordinates(column: column, row: row)

        if !grid[column: column, row: row].isLocked {
            metadata.setRequiredPorts(column: coord.column, row: coord.row, nil)
            metadata.setUnavailablePorts(column: coord.column, row: coord.row, nil)
        }

        for neighbor in grid.neighborUnblockedCoordinates(column: column, row: row) {
            if !grid[column: neighbor.column, row: neighbor.row].isLocked {
                metadata.setRequiredPorts(column: neighbor.column, row: neighbor.row, nil)
                metadata.setUnavailablePorts(column: neighbor.column, row: neighbor.row, nil)
            }
        }
    }

    private func _propagateTileCheck(column: Int, row: Int) {
        _enqueueGeneralTileCheck(column: column, row: row)

        grid.withNeighborUnblockedCoordinatesAndPorts(column: column, row: row) { (neighbor, _) in
            _enqueueGeneralTileCheck(column: neighbor.column, row: neighbor.row)
        }
    }

    private func _hasEnqueuedGeneralTileCheck(column: Int, row: Int) -> Bool {
        _generalCheckCoords.contains(Coordinates(column: column, row: row))
    }

    private func _enqueueGeneralTileCheck(column: Int, row: Int) {
        guard !grid[column: column, row: row].isLocked else {
            return
        }
        guard !_hasEnqueuedGeneralTileCheck(column: column, row: row) else {
            return
        }

        _generalCheckCoords.insert(Coordinates(column: column, row: row))
    }

    private func _generateGuessMoves() -> [GuessMove] {
        var guesses: [GuessMove] = []

        for row in 0..<grid.rows {
            for column in 0..<grid.columns {
                let tile = grid[column: column, row: row]
                guard !tile.isLocked else { continue }

                // Find orientations that match required and available ports
                // for this tile
                let required = requiredPortsForTile(atColumn: column, row: row)

                let reduced =
                    tile
                    .orientations(
                        excludingPorts: unavailableIncomingPortsForTile(atColumn: column, row: row)
                    )
                    .filter {
                        required.isSubset(of: Tile.portsForTile(kind: tile.kind, orientation: $0))
                    }

                for orientation in metadata.possibleOrientations(column: column, row: row).intersection(reduced).sorted() {
                    guesses.append((column: column, row: row, orientation: orientation))
                }
            }
        }

        return guesses
    }

    @discardableResult
    private func _updateRequiredPorts(column: Int, row: Int) -> Set<EdgePort> {
        var ports: Set<EdgePort> = []

        // Check surrounding tiles for guaranteed available ports and tiles that
        // are locked while facing towards the requested tile
        grid.withNeighborUnblockedCoordinatesAndPorts(column: column, row: row) { neighborCoordinates, edgePort in
            let neighborCoordinates = grid.columnRowByMoving(
                column: column,
                row: row,
                direction: edgePort
            )

            // Edge port that points from the neighbor tile back to the queried
            // tile
            let backEdgePort = edgePort.opposite

            // Check locked tiles that face towards from the tile
            let neighbor = grid[column: neighborCoordinates.column, row: neighborCoordinates.row]
            if neighbor.isLocked && neighbor.ports.contains(backEdgePort) {
                ports.insert(edgePort)
                return
            }
            // Check guaranteed available back ports from available orientations
            let neighborOrientations = metadata.possibleOrientations(
                column: neighborCoordinates.column,
                row: neighborCoordinates.row
            )
            let neighborCommonAvailable = neighbor.commonAvailablePorts(
                orientations: neighborOrientations
            )

            if neighborCommonAvailable.contains(backEdgePort) {
                ports.insert(edgePort)
            }
        }

        metadata.setRequiredPorts(column: column, row: row, ports)

        return ports
    }

    @discardableResult
    private func _updateUnavailableIncomingPorts(column: Int, row: Int) -> Set<EdgePort> {
        // Start with barriers
        var unavailable = grid.barriersForTile(atColumn: column, row: row)

        // Check surrounding tiles for guaranteed unavailability and tiles that
        // are locked while facing away the requested tile
        grid.withNeighborUnblockedCoordinatesAndPorts(column: column, row: row) { neighborCoordinates, edgePort in
            let neighborCoordinates = grid.columnRowByMoving(
                column: column,
                row: row,
                direction: edgePort
            )

            // Edge port that points from the neighbor tile back to the queried
            // tile
            let backEdgePort = edgePort.opposite

            // Check locked tiles that face away from the tile
            let neighbor = grid[column: neighborCoordinates.column, row: neighborCoordinates.row]
            if neighbor.isLocked && !neighbor.ports.contains(backEdgePort) {
                unavailable.insert(edgePort)
                return
            }
            // Check guaranteed unavailable back ports from available orientations
            let neighborOrientations = metadata.possibleOrientations(
                column: neighborCoordinates.column,
                row: neighborCoordinates.row
            )
            let neighborUnavailable = neighbor.commonUnavailablePorts(orientations: neighborOrientations)
            if neighborUnavailable.contains(backEdgePort) {
                unavailable.insert(edgePort)
            }
        }

        metadata.setUnavailablePorts(column: column, row: row, unavailable)

        return unavailable
    }

    struct SolverInvocationResult: Sendable {
        var state: SolverState
        var grid: Grid
    }

    enum GuessMovesResult: Sendable {
        case gridSolved(Grid)
        case gridChanged
        case gridInvalid
        case gridUnchanged
        case guessesExhausted
    }
}

extension SolverInvocation: NetSolverDelegate {
    func enqueue(_ step: NetSolverStep) {
        steps.append(step)
    }

    func lockedTileNetworks() -> [Network] {
        Network.fromLockedTiles(onGrid: grid)
    }

    func lockedNetworkGroup() -> NetworkGroup {
        lockedNetwork
    }

    func possibleOrientationsForTile(atColumn column: Int, row: Int) -> Set<Tile.Orientation> {
        metadata.possibleOrientations(column: column, row: row)
    }

    func requiredPortsForTile(atColumn column: Int, row: Int) -> Set<EdgePort> {
        if let cached = metadata.requiredPorts(column: column, row: row) {
            return cached
        }

        return _updateRequiredPorts(column: column, row: row)
    }

    func unavailableIncomingPortsForTile(atColumn column: Int, row: Int) -> Set<EdgePort> {
        if let cached = metadata.unavailableIncomingPorts(column: column, row: row) {
            return cached
        }

        return _updateUnavailableIncomingPorts(column: column, row: row)
    }

    func guaranteedOutgoingAvailablePortsForTile(atColumn column: Int, row: Int) -> Set<EdgePort> {
        let tile = grid[column: column, row: row]
        if tile.isLocked {
            return tile.ports
        }

        let orientations = metadata.possibleOrientations(column: column, row: row)
        return tile.commonAvailablePorts(orientations: orientations)
    }

    func guaranteedOutgoingUnavailablePortsForTile(atColumn column: Int, row: Int) -> Set<EdgePort> {
        let tile = grid[column: column, row: row]
        if tile.isLocked {
            return tile.ports.symmetricDifference(EdgePort.allCases)
        }

        let orientations = metadata.possibleOrientations(column: column, row: row)
        return tile.commonUnavailablePorts(orientations: orientations)
    }
}
