/// Metadata used alongside grids to store solver logic-specific information
struct GridMetadata: Sendable {
    private let rows: Int
    private let columns: Int

    /// Tile metadata, stored as [rows][columns]
    private var metadata: [[TileMetadata]]

    init(forGrid grid: Grid) {
        rows = grid.rows
        columns = grid.columns
        metadata = []

        initMetadata(grid: grid)
    }

    private mutating func initMetadata(grid: Grid) {
        metadata.removeAll()

        for row in 0..<rows {
            var r: [TileMetadata] = []

            for column in 0..<columns {
                r.append(TileMetadata(tile: grid[column: column, row: row]))
            }

            metadata.append(r)
        }
    }

    private func metadata(atColumn column: Int, row: Int) -> TileMetadata {
        return metadata[row][column]
    }

    mutating func setPossibleOrientations(
        column: Int,
        row: Int,
        _ orientations: Set<Tile.Orientation>
    ) {
        metadata[row][column].possibleOrientations = orientations
    }

    mutating func setRequiredPorts(
        column: Int,
        row: Int,
        _ requiredPorts: Set<EdgePort>?
    ) {
        metadata[row][column].requiredPorts = requiredPorts
    }

    mutating func setUnavailablePorts(
        column: Int,
        row: Int,
        _ unavailableIncomingPorts: Set<EdgePort>?
    ) {
        metadata[row][column].unavailableIncomingPorts = unavailableIncomingPorts
    }

    /// Returns the list of possible orientations for a tile at a given column/row
    /// combination.
    func possibleOrientations(column: Int, row: Int) -> Set<Tile.Orientation> {
        metadata(atColumn: column, row: row).possibleOrientations
    }

    /// Returns the list of required ports for a tile at a given column/row
    /// combination.
    func requiredPorts(column: Int, row: Int) -> Set<EdgePort>? {
        metadata(atColumn: column, row: row).requiredPorts
    }

    /// Returns the list of unavailable ports for a tile at a given column/row
    /// combination.
    func unavailableIncomingPorts(column: Int, row: Int) -> Set<EdgePort>? {
        metadata(atColumn: column, row: row).unavailableIncomingPorts
    }
}

extension GridMetadata {
    /// Metadata for a tile on a grid
    fileprivate struct TileMetadata: Sendable {
        /// Kind of tile
        var kind: Tile.Kind

        /// Set of possible orientations for a tile
        var possibleOrientations: Set<Tile.Orientation> = Set(Tile.Orientation.allCases)

        /// Set of required ports for a tile.
        var requiredPorts: Set<EdgePort>?

        /// Set of currently unavailable incoming ports for a tile.
        var unavailableIncomingPorts: Set<EdgePort>?

        init(tile: Tile) {
            kind = tile.kind
        }
    }
}
