import Geometry

public class NetGridController {
    private(set) public var grid: Grid

    private let allCoordinates: Set<Coordinates>

    public var columns: Int {
        return grid.columns
    }
    public var rows: Int {
        return grid.rows
    }

    public init(grid: Grid) {
        self.grid = grid

        allCoordinates = Set((0..<grid.columns).flatMap { column in
            (0..<grid.rows).map { row in
                Coordinates(column: column, row: row)
            }
        })
    }

    /// Returns `true` if the current grid state is invalid.
    ///
    /// Grid states are invalid if locked tiles form closed networks that do not
    /// include the full grid and/or they form loops.
    public func isInvalid() -> Bool {
        return checkIsInvalid()
    }

    /// Returns whether the current grid is solved in a valid state.
    public func isSolved() -> Bool {
        return checkIsSolved()
    }

    /// Returns whether a tile at a given column/row can be rotated.
    public func canRotateTile(atColumn column: Int, row: Int) -> Bool {
        return !grid[column: column, row: row].isLocked
    }

    /// Rotates a tile at a given column/row a given direction.
    ///
    /// Optionally specified whether to ignore the rotation command in case the
    /// tile is locked.
    ///
    /// - Parameters:
    ///   - column: The column to rotate the tile of
    ///   - row: The row to rotate the tile of
    ///   - direction: The direction of rotation
    ///   - ignoreIfLocked: Whether to ignore the rotation command in case the
    ///   tile is locked. Defaults to true.
    public func rotateTile(
        atColumn column: Int,
        row: Int,
        direction: RotationDirection,
        ignoreIfLocked: Bool = true
    ) {
        if ignoreIfLocked && grid[column: column, row: row].isLocked {
            return
        }

        switch direction {
        case .counterClockwise:
            grid[column: column, row: row].orientation.rotateLeft()

        case .clockwise:
            grid[column: column, row: row].orientation.rotateRight()
        }
    }

    /// Unconditionally sets the orientation of a tile at a given column/row
    /// to the one specified.
    public func setTileOrientation(
        atColumn column: Int,
        row: Int,
        orientation: Tile.Orientation
    ) {

        grid[column: column, row: row].orientation = orientation
    }

    /// Returns the orientations for all tiles on a given row.
    ///
    /// - precondition: `row >= 0 && row < rows`
    public func tileOrientations(forRow row: Int) -> [Tile.Orientation] {
        return grid.tilesInRow(row).map(\.orientation)
    }

    /// Returns the kinds for all tiles on a given row.
    ///
    /// - precondition: `row >= 0 && row < rows`
    public func tileKinds(forRow row: Int) -> [Tile.Kind] {
        return grid.tilesInRow(row).map(\.kind)
    }

    /// Shuffle the rotation of the tiles, optionally specifying whether to
    /// rotate locked tiles as well.
    ///
    /// - Parameters:
    ///   - rotateLockedTiles: Whether to rotate locked tiles. Defaults to false.
    public func shuffle(rotateLockedTiles: Bool = false) {
        var rng = SystemRandomNumberGenerator()

        shuffle(using: &rng, rotateLockedTiles: rotateLockedTiles)
    }

    /// Shuffle the rotation of the tiles according to a given random number
    /// generator, optionally specifying whether to rotate locked tiles as well.
    ///
    /// - Parameters:
    ///   - rng: The random number generator that will be used to derive the random
    ///   orientation of the tiles.
    ///   - rotateLockedTiles: Whether to rotate locked tiles. Defaults to false.
    public func shuffle(
        using rng: inout some RandomNumberGenerator,
        rotateLockedTiles: Bool = false
    ) {
        let orientations = Tile.Orientation.allCases

        for y in 0..<columns {
            for x in 0..<rows {
                if grid[column: x, row: y].isLocked && !rotateLockedTiles {
                    continue
                }

                grid[column: x, row: y].orientation =
                    orientations.randomElement(using: &rng) ?? .north
            }
        }
    }

    /// Returns a string representing the current grid as a game ID that can be
    /// loaded into Simon Tatham's implementation of Net at
    /// https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/net.html
    internal func gameId() -> String {
        var gameId = "\(rows)x\(columns)\(grid.wrapping ? "w" : ""):"

        for y in 0..<rows {
            for x in 0..<columns {
                // Tile, encoded as an integer
                var tile: Int = 0

                for port in grid[column: x, row: y].ports {
                    switch port {
                    case .top:
                        tile |= EncodedTileConstants.upBitCode

                    case .right:
                        tile |= EncodedTileConstants.rightBitCode

                    case .bottom:
                        tile |= EncodedTileConstants.downBitCode

                    case .left:
                        tile |= EncodedTileConstants.leftBitCode
                    }
                }

                gameId.append(String(tile, radix: 16))
            }
        }

        return gameId
    }

    private func checkIsInvalid() -> Bool {
        // Detect locked tiles facing barriers or other locked tiles that have no
        // connecting ports between them
        for row in 0..<rows {
            for column in 0..<columns {
                let tile = grid[column: column, row: row]
                guard tile.isLocked else {
                    continue
                }

                let barriers = grid.barriersForTile(atColumn: column, row: row)

                for port in tile.ports {
                    if barriers.contains(port) {
                        return true
                    }

                    // Detect neighbor tiles that are locked as well but the current
                    // tile has an edge pointing towards them while they do not
                    let neighbor = grid.columnRowByMoving(column: column, row: row, direction: port)
                    let neighborTile = grid[column: neighbor.column, row: neighbor.row]
                    if neighborTile.isLocked && !neighborTile.ports.contains(port.opposite) {
                        return true
                    }
                }
            }
        }

        let networks = Network.fromLockedTiles(onGrid: grid)

        if networks.contains(where: { $0.hasLoops(onGrid: grid, splitNetworks: false) }) {
            return true
        }

        // Detect closed sub-networks that do not contain the whole grid
        if let closedNetwork = networks.first(where: { $0.isClosed(onGrid: grid) }) {
            if !closedNetwork.isCompleteNetwork(ofGrid: grid, checkInBounds: false) {
                return true
            }
        }

        return false
    }

    private func checkIsSolved() -> Bool {
        var tilesToCheck: [(Coordinates, incomingPort: EdgePort?)] = [(.zero, nil)]
        var tilesChecked: Set<Coordinates> = []

        // Queues a neighboring  tile into the tilesToCheck array in case it has
        // a given port available.
        //
        // Returns whether the queuing was successful.
        func queueTile(atX x: Int, y: Int, port: EdgePort) -> Bool {
            guard x >= 0 && x < columns && y >= 0 && y < rows else {
                return false
            }

            if grid[column: x, row: y].ports.contains(port) {
                tilesToCheck.append((Coordinates(column: x, row: y), port))
                return true
            }

            return false
        }

        while !tilesToCheck.isEmpty {
            let (currentCoordinate, incomingPort) = tilesToCheck.removeFirst()

            let (inserted, _) = tilesChecked.insert(currentCoordinate)
            guard inserted else {
                // Loop detected
                return false
            }

            let tile = grid[currentCoordinate]

            let barriers = grid.barriersForTile(atColumn: currentCoordinate.column, row: currentCoordinate.row)

            // Check in all four directions if a tile with a matching port
            // is connected with an available port on the tile
            for port in tile.ports where port != incomingPort {
                if barriers.contains(port) {
                    // Tile is pointing to border on non-wrapping grid, or a
                    // barrier
                    return false
                }

                let next = grid.columnRowByMoving(
                    column: currentCoordinate.column,
                    row: currentCoordinate.row,
                    direction: port
                )

                if !queueTile(atX: next.column, y: next.row, port: port.opposite) {
                    return false
                }
            }
        }

        return tilesChecked == allCoordinates
    }
}

/// Represents the direction of rotation for a tile
public enum RotationDirection: Sendable {
    /// Alias for `counterClockwise`
    static let left = counterClockwise
    /// Alias for `clockwise`
    static let right = clockwise

    case clockwise
    case counterClockwise
}
