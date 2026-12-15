import Testing

@testable import NetSolver

struct GridTests {
    @Test
    func isWithinBounds() {
        let grid = Grid(columns: 2, rows: 3)

        #expect(grid.isWithinBounds(column: 0, row: 0))
        #expect(grid.isWithinBounds(column: 1, row: 0))
        #expect(grid.isWithinBounds(column: 0, row: 1))
        #expect(grid.isWithinBounds(column: 1, row: 1))
        #expect(grid.isWithinBounds(column: 0, row: 2))
        #expect(grid.isWithinBounds(column: 1, row: 2))
    }

    @Test
    func isWithinBounds_returnsFalseForOutOfBounds() {
        let grid = Grid(columns: 2, rows: 3)

        #expect(!grid.isWithinBounds(column: -1, row: 0))
        #expect(!grid.isWithinBounds(column: 0, row: -1))
        #expect(!grid.isWithinBounds(column: 2, row: 0))
        #expect(!grid.isWithinBounds(column: 0, row: 3))
    }

    @Test
    func areNeighbors() {
        let grid = Grid(columns: 3, rows: 3)

        #expect(grid.areNeighbors(atColumn1: 1, row1: 1, column2: 1, row2: 0))
        #expect(grid.areNeighbors(atColumn1: 1, row1: 1, column2: 2, row2: 1))
        #expect(grid.areNeighbors(atColumn1: 1, row1: 1, column2: 1, row2: 2))
        #expect(grid.areNeighbors(atColumn1: 1, row1: 1, column2: 0, row2: 1))
    }

    @Test
    func areNeighbors_diagonalTiles_returnsFalse() {
        let grid = Grid(columns: 3, rows: 3)

        #expect(!grid.areNeighbors(atColumn1: 1, row1: 1, column2: 0, row2: 0))
        #expect(!grid.areNeighbors(atColumn1: 1, row1: 1, column2: 2, row2: 0))
        #expect(!grid.areNeighbors(atColumn1: 1, row1: 1, column2: 2, row2: 2))
        #expect(!grid.areNeighbors(atColumn1: 1, row1: 1, column2: 0, row2: 2))
    }

    @Test
    func areNeighbors_oppositeTiles_wrappingGrid_returnsTrue() {
        let grid = Grid(columns: 3, rows: 3, wrapping: true)

        #expect(grid.areNeighbors(atColumn1: 0, row1: 0, column2: 2, row2: 0))
        #expect(grid.areNeighbors(atColumn1: 0, row1: 0, column2: 0, row2: 2))
        #expect(grid.areNeighbors(atColumn1: 2, row1: 0, column2: 0, row2: 0))
        #expect(grid.areNeighbors(atColumn1: 0, row1: 2, column2: 0, row2: 0))
    }

    @Test
    func areNeighbors_oppositeTiles_nonWrappingGrid_returnsFalse() {
        let grid = Grid(columns: 3, rows: 3, wrapping: false)

        #expect(!grid.areNeighbors(atColumn1: 0, row1: 0, column2: 2, row2: 0))
        #expect(!grid.areNeighbors(atColumn1: 0, row1: 0, column2: 0, row2: 2))
        #expect(!grid.areNeighbors(atColumn1: 2, row1: 0, column2: 0, row2: 0))
        #expect(!grid.areNeighbors(atColumn1: 0, row1: 2, column2: 0, row2: 0))
    }

    @Test
    func barriersForTile_1x1_nonWrapping() {
        let grid = Grid(columns: 1, rows: 1, wrapping: false)

        #expect(grid.barriersForTile(atColumn: 0, row: 0) == [.top, .left, .right, .bottom])
    }

    @Test
    func barriersForTile_2x2_nonWrapping() {
        let grid = Grid(columns: 2, rows: 2, wrapping: false)

        #expect(grid.barriersForTile(atColumn: 0, row: 0) == [.top, .left])
        #expect(grid.barriersForTile(atColumn: 1, row: 0) == [.top, .right])
        #expect(grid.barriersForTile(atColumn: 0, row: 1) == [.bottom, .left])
        #expect(grid.barriersForTile(atColumn: 1, row: 1) == [.bottom, .right])
    }

    @Test
    func barriersForTile_3x3_nonWrapping() {
        let grid = Grid(columns: 3, rows: 3, wrapping: false)

        #expect(grid.barriersForTile(atColumn: 0, row: 0) == [.top, .left])
        #expect(grid.barriersForTile(atColumn: 1, row: 0) == [.top])
        #expect(grid.barriersForTile(atColumn: 2, row: 0) == [.top, .right])
        #expect(grid.barriersForTile(atColumn: 0, row: 1) == [.left])
        #expect(grid.barriersForTile(atColumn: 1, row: 1) == [])
        #expect(grid.barriersForTile(atColumn: 2, row: 1) == [.right])
        #expect(grid.barriersForTile(atColumn: 0, row: 2) == [.bottom, .left])
        #expect(grid.barriersForTile(atColumn: 1, row: 2) == [.bottom])
        #expect(grid.barriersForTile(atColumn: 2, row: 2) == [.bottom, .right])
    }

    @Test
    func barriersForTile_wrapping() {
        let grid = Grid(columns: 3, rows: 3, wrapping: true)

        #expect(grid.barriersForTile(atColumn: 0, row: 0).isEmpty)
        #expect(grid.barriersForTile(atColumn: 1, row: 0).isEmpty)
        #expect(grid.barriersForTile(atColumn: 2, row: 0).isEmpty)
        #expect(grid.barriersForTile(atColumn: 0, row: 1).isEmpty)
        #expect(grid.barriersForTile(atColumn: 1, row: 1).isEmpty)
        #expect(grid.barriersForTile(atColumn: 3, row: 1).isEmpty)
        #expect(grid.barriersForTile(atColumn: 0, row: 2).isEmpty)
        #expect(grid.barriersForTile(atColumn: 1, row: 2).isEmpty)
        #expect(grid.barriersForTile(atColumn: 2, row: 2).isEmpty)
    }

    @Test
    func columnRowByMoving_top() {
        let grid = Grid(columns: 3, rows: 3)

        #expect(grid.columnRowByMoving(column: 1, row: 1, direction: .top) == (1, 0))
    }

    @Test
    func columnRowByMoving_top_wrapping() {
        let grid = Grid(columns: 3, rows: 3)

        #expect(grid.columnRowByMoving(column: 1, row: 0, direction: .top) == (1, grid.rows - 1))
    }

    @Test
    func columnRowByMoving_left() {
        let grid = Grid(columns: 3, rows: 3)

        #expect(grid.columnRowByMoving(column: 1, row: 1, direction: .left) == (0, 1))
    }

    @Test
    func columnRowByMoving_left_wrapping() {
        let grid = Grid(columns: 3, rows: 3)

        #expect(
            grid.columnRowByMoving(column: 0, row: 1, direction: .left) == (grid.columns - 1, 1)
        )
    }

    @Test
    func columnRowByMoving_right() {
        let grid = Grid(columns: 3, rows: 3)

        #expect(grid.columnRowByMoving(column: 1, row: 1, direction: .right) == (2, 1))
    }

    @Test
    func columnRowByMoving_right_wrapping() {
        let grid = Grid(columns: 3, rows: 3)

        #expect(grid.columnRowByMoving(column: 2, row: 1, direction: .right) == (0, 1))
    }

    @Test
    func columnRowByMoving_bottom() {
        let grid = Grid(columns: 3, rows: 3)

        #expect(grid.columnRowByMoving(column: 1, row: 1, direction: .bottom) == (1, 2))
    }

    @Test
    func columnRowByMoving_bottom_wrapping() {
        let grid = Grid(columns: 3, rows: 3)

        #expect(grid.columnRowByMoving(column: 1, row: 2, direction: .bottom) == (1, 0))
    }

    @Test
    func edgePort_neighborTiles() {
        let grid = Grid(columns: 3, rows: 3)

        #expect(grid.edgePort(from: (column: 1, row: 1), to: (1, 0)) == .top)
        #expect(grid.edgePort(from: (column: 1, row: 1), to: (2, 1)) == .right)
        #expect(grid.edgePort(from: (column: 1, row: 1), to: (1, 2)) == .bottom)
        #expect(grid.edgePort(from: (column: 1, row: 1), to: (0, 1)) == .left)
    }

    @Test
    func edgePort_nonNeighborTiles_returnsNil() {
        let grid = Grid(columns: 3, rows: 3)

        #expect(grid.edgePort(from: (column: 1, row: 1), to: (0, 0)) == nil)
        #expect(grid.edgePort(from: (column: 1, row: 1), to: (2, 0)) == nil)
        #expect(grid.edgePort(from: (column: 1, row: 1), to: (2, 2)) == nil)
        #expect(grid.edgePort(from: (column: 1, row: 1), to: (0, 2)) == nil)
    }

    @Test
    func edgePort_neighborTiles_wrappingGrid() {
        let grid = Grid(columns: 3, rows: 3, wrapping: true)

        #expect(grid.edgePort(from: (column: 0, row: 1), to: (2, 1)) == .left)
        #expect(grid.edgePort(from: (column: 2, row: 1), to: (0, 1)) == .right)
        #expect(grid.edgePort(from: (column: 1, row: 0), to: (1, 2)) == .top)
        #expect(grid.edgePort(from: (column: 1, row: 2), to: (1, 0)) == .bottom)
    }

    @Test
    func edgePort_neighborTiles_nonWrappingGrid_returnsNil() {
        let grid = Grid(columns: 3, rows: 3, wrapping: false)

        #expect(grid.edgePort(from: (column: 0, row: 1), to: (2, 1)) == nil)
        #expect(grid.edgePort(from: (column: 2, row: 1), to: (0, 1)) == nil)
        #expect(grid.edgePort(from: (column: 1, row: 0), to: (1, 2)) == nil)
        #expect(grid.edgePort(from: (column: 1, row: 2), to: (1, 0)) == nil)
    }
}
