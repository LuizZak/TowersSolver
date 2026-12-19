import Geometry

/// A Net game grid
public struct Grid: GridType, Equatable, Sendable {
    /// Matrix of tiles, stored as [columns][rows]
    internal(set) public var tiles: [[Tile]] = []

    /// Whether the grid wraps around so tiles can connect with tiles on the
    /// opposite end of the grid.
    internal(set) public var wrapping: Bool

    /// Returns the number of tiles on this grid
    public var tileCount: Int {
        return rows * columns
    }

    /// The number of horizontal rows on this grid
    public let rows: Int
    /// The number of vertical rows on this grid
    public let columns: Int

    @inlinable
    public subscript(coordinates: Coordinates) -> Tile {
        get {
            return self[column: coordinates.column][coordinates.row]
        }
        set(newValue) {
            self[column: coordinates.column][coordinates.row] = newValue
        }
    }

    @inlinable
    public subscript(column column: Int, row row: Int) -> Tile {
        get {
            assert(isWithinBounds(column: column, row: row), "isWithinBounds(column: \(column), row: \(row))")

            return self[column: column][row]
        }
        set {
            self[column: column][row] = newValue
        }
    }

    public subscript(column column: Int) -> [Tile] {
        get {
            return tiles[column]
        }
        set {
            tiles[column] = newValue
        }
    }

    /// Initializes a new Grid instance
    ///
    /// - Parameters:
    ///   - rows: The number of horizontal rows on the grid. Must be greater than
    ///   0.
    ///   - columns: The number of vertical columns on the grid. Must be greater
    ///   than 0.
    ///   - wrapping: Whether the grid wraps around so tiles can connect with
    ///   tiles on the opposite end of the grid.
    ///
    /// - precondition: `rows > 0 && columns > 0`
    public init(columns: Int, rows: Int, wrapping: Bool = false) {
        precondition(rows > 0, "Must have at least one row")
        precondition(columns > 0, "Must have at least one column")

        self.columns = columns
        self.rows = rows
        self.wrapping = wrapping

        initGrid()
    }

    private mutating func initGrid() {
        tiles.removeAll()

        for _ in 0..<columns {
            let column = Array(repeating: Tile(kind: .I, orientation: .north), count: rows)

            tiles.append(column)
        }
    }

    /// Returns `true` if the given column/row combination represents a valid
    /// tile in this grid.
    @inline(always)
    public func isWithinBounds(column: Int, row: Int) -> Bool {
        return column >= 0 && row >= 0 && column < columns && row < rows
    }

    /// Returns whether two tiles are neighbors on the grid.
    /// Tiles are neighbors if they share an edge, or are located in the same column
    /// or row at opposite ends of the grid, in case the grid is wrapping.
    ///
    /// Neighbor detection ignores barriers, except for barriers placed for
    /// non-wrapping grids.
    @inlinable
    public func areNeighbors(atColumn1 column1: Int, row1: Int, column2: Int, row2: Int) -> Bool {
        guard isWithinBounds(column: column1, row: row1),
            isWithinBounds(column: column2, row: row2)
        else {
            return false
        }

        // Order the coordinates to make comparisons easier
        let columnLeft = min(column1, column2)
        let columnRight = max(column1, column2)

        let rowTop = min(row1, row2)
        let rowBottom = max(row1, row2)

        if columnLeft == columnRight {
            if rowBottom == rowTop + 1 {
                return true
            }
            if wrapping && rowTop == 0 && rowBottom == (rows - 1) {
                return true
            }
        }
        if rowTop == rowBottom {
            if columnRight == columnLeft + 1 {
                return true
            }
            if wrapping && columnLeft == 0 && columnRight == (columns - 1) {
                return true
            }
        }

        return false
    }

    /// Returns a list of the four tiles surrounding a tile at a given column/row,
    /// along with the corresponding direction of the tile as an edge port from
    /// the center tile.
    ///
    /// For tiles that are at the corners of the grid, the surrounding tiles list
    /// includes tiles that are wrapped around the grid on the opposite sides.
    @inlinable
    public func surroundingTiles(column: Int, row: Int) -> [(tile: Tile, edge: EdgePort)] {
        func fetch(_ edgePort: EdgePort) -> (Tile, EdgePort) {
            let (c, r) = columnRowByMoving(column: column, row: row, direction: edgePort)

            return (self[column: c, row: r], edgePort)
        }

        return [
            fetch(.top),
            fetch(.right),
            fetch(.bottom),
            fetch(.left),
        ]
    }

    /// Returns a list of the four tile coordinates surrounding a tile at a given
    /// column/row.
    ///
    /// Coordinates are filtered based on barriers surrounding the input tile
    /// coordinate.
    @inlinable
    public func neighborUnblockedCoordinates(column: Int, row: Int) -> [Coordinates] {
        var result: [Coordinates] = []

        if let top = unblockedColumnRowByMoving(column: column, row: row, direction: .top) {
            result.append(Coordinates(top))
        }
        if let right = unblockedColumnRowByMoving(column: column, row: row, direction: .right) {
            result.append(Coordinates(right))
        }
        if let bottom = unblockedColumnRowByMoving(column: column, row: row, direction: .bottom) {
            result.append(Coordinates(bottom))
        }
        if let left = unblockedColumnRowByMoving(column: column, row: row, direction: .left) {
            result.append(Coordinates(left))
        }

        return result
    }

    /// Returns a list of the four tile coordinates surrounding a tile at a given
    /// column/row, along with the edge port that connects to them from the
    /// input coordinate.
    ///
    /// Coordinates are filtered based on barriers surrounding the input tile
    /// coordinate.
    @inlinable
    public func neighborUnblockedCoordinatesAndPorts(column: Int, row: Int) -> [(Coordinates, EdgePort)] {
        var result: [(Coordinates, EdgePort)] = []

        if let top = unblockedColumnRowByMoving(column: column, row: row, direction: .top) {
            result.append((Coordinates(top), .top))
        }
        if let right = unblockedColumnRowByMoving(column: column, row: row, direction: .right) {
            result.append((Coordinates(right), .right))
        }
        if let bottom = unblockedColumnRowByMoving(column: column, row: row, direction: .bottom) {
            result.append((Coordinates(bottom), .bottom))
        }
        if let left = unblockedColumnRowByMoving(column: column, row: row, direction: .left) {
            result.append((Coordinates(left), .left))
        }

        return result
    }

    /// Invokes a given closure for the four tile coordinates surrounding a tile
    /// at a given column/row, also passing along the edge port that connects to
    /// them from the input coordinate.
    ///
    /// Coordinates are filtered based on barriers surrounding the input tile
    /// coordinate.
    @inlinable
    public func withNeighborUnblockedCoordinatesAndPorts(column: Int, row: Int, _ closure: (Coordinates, EdgePort) -> Void) {
        if let top = unblockedColumnRowByMoving(column: column, row: row, direction: .top) {
            closure(Coordinates(top), .top)
        }
        if let right = unblockedColumnRowByMoving(column: column, row: row, direction: .right) {
            closure(Coordinates(right), .right)
        }
        if let bottom = unblockedColumnRowByMoving(column: column, row: row, direction: .bottom) {
            closure(Coordinates(bottom), .bottom)
        }
        if let left = unblockedColumnRowByMoving(column: column, row: row, direction: .left) {
            closure(Coordinates(left), .left)
        }
    }

    /// Returns the column/row that results from moving from a given column/row
    /// at a specified edge port.
    ///
    /// If querying tiles at the edge of the grid with a direction that points to
    /// out-of-bounds, the resulting column/row are wrapped around to the
    /// opposite side of the grid.
    @inlinable
    public func columnRowByMoving(column: Int, row: Int, direction: EdgePort) -> (column: Int, row: Int) {
        var column = column
        var row = row

        switch direction {
        case .top:
            row -= 1
            if row < 0 {
                row = rows - 1
            }
        case .left:
            column -= 1
            if column < 0 {
                column = columns - 1
            }
        case .bottom:
            row += 1
            if row >= rows {
                row = 0
            }
        case .right:
            column += 1
            if column >= columns {
                column = 0
            }
        }

        return (column, row)
    }

    /// Returns the column/row that results from moving from a given column/row
    /// at a specified edge port.
    ///
    /// If querying tiles at the edge of the grid with a direction that points to
    /// out-of-bounds, the resulting column/row are wrapped around to the
    /// opposite side of the grid, unless the grid is non-wrapping, in which case
    /// `nil` is returned, instead.
    ///
    /// `nil` is also returned if the move is blocked by barriers.
    public func unblockedColumnRowByMoving(column: Int, row: Int, direction: EdgePort) -> (column: Int, row: Int)? {
        if hasBarrier(fromColumn: column, row: row, direction: direction) {
            return nil
        }

        return columnRowByMoving(column: column, row: row, direction: direction)
    }

    /// Returns a set of edges that are barred for a tile at a given column/row
    /// combination.
    ///
    /// Includes barriers for outer edge tiles for non-wrapping grids.
    @inlinable
    public func barriersForTile(atColumn column: Int, row: Int) -> Set<EdgePort> {
        var result: Set<EdgePort> = []

        // Report barriers for tiles that are surrounding the edges of the grid
        // if this grid is non-wrapping
        if !wrapping {
            if column == 0 {
                result.insert(.left)
            }
            if row == 0 {
                result.insert(.top)
            }
            if column == columns - 1 {
                result.insert(.right)
            }
            if row == rows - 1 {
                result.insert(.bottom)
            }
        }

        return result
    }

    /// Returns whether moving from a given coordinate in a given direction
    /// represented by an edge port hits a barrier.
    public func hasBarrier(fromColumn column: Int, row: Int, direction: EdgePort) -> Bool {
        switch direction {
        case .top:
            if row <= 0 {
                return !wrapping
            }

        case .left:
            if column <= 0 {
                return !wrapping
            }

        case .bottom:
            if row >= rows - 1 {
                return !wrapping
            }

        case .right:
            if column >= columns - 1 {
                return !wrapping
            }
        }

        return false
    }

    /// Returns the edge port that connects the first tile to the second.
    /// In case the tiles are not neighbors, `nil` is returned, instead.
    ///
    /// Tiles that are adjacent across grid bounds on wrapped grids are detected
    /// as well.
    ///
    /// Edge port ignores tile kinds and orientations and operates solely on
    /// coordinates.
    @inlinable
    public func edgePort(from tile1: (column: Int, row: Int), to tile2: (column: Int, row: Int)) -> EdgePort? {
        guard
            areNeighbors(
                atColumn1: tile1.column,
                row1: tile1.row,
                column2: tile2.column,
                row2: tile2.row
            )
        else {
            return nil
        }

        // Horizontal neighbors
        if tile1.row == tile2.row {
            if tile1.column == tile2.column - 1 {
                return .right
            }
            if tile1.column == tile2.column + 1 {
                return .left
            }

            // Wrapping grid detection
            if wrapping {
                if tile1.column == columns - 1 && tile2.column == 0 {
                    return .right
                }
                if tile1.column == 0 && tile2.column == columns - 1 {
                    return .left
                }
            }
        }

        // Vertical neighbors
        if tile1.column == tile2.column {
            if tile1.row == tile2.row - 1 {
                return .bottom
            }
            if tile1.row == tile2.row + 1 {
                return .top
            }

            // Wrapping grid detection
            if wrapping {
                if tile1.row == rows - 1 && tile2.row == 0 {
                    return .bottom
                }
                if tile1.row == 0 && tile2.row == rows - 1 {
                    return .top
                }
            }
        }

        return nil
    }
}
