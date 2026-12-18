import Testing

@testable import NetSolver

struct NetGridControllerTests {
    @Test
    func orientationsForRow() {
        var grid = Grid(columns: 4, rows: 1)
        grid.tiles[0][0].orientation = .north
        grid.tiles[1][0].orientation = .east
        grid.tiles[2][0].orientation = .south
        grid.tiles[3][0].orientation = .west
        let sut = NetGridController(grid: grid)

        #expect(sut.tileOrientations(forRow: 0) == [.north, .east, .south, .west])
    }

    @Test
    func shuffle() {
        var rng = MersenneTwister(seed: 300)
        var grid = Grid(columns: 4, rows: 4)
        grid.tiles[0][0].isLocked = true
        grid.tiles[3][3].isLocked = true
        let sut = NetGridController(grid: grid)

        sut.shuffle(using: &rng)

        #expect(sut.tileOrientations(forRow: 0) == [.north, .north, .east, .south])
        #expect(sut.tileOrientations(forRow: 1) == [.south, .west, .west, .west])
        #expect(sut.tileOrientations(forRow: 2) == [.east, .east, .south, .east])
        #expect(sut.tileOrientations(forRow: 3) == [.north, .west, .north, .north])
    }

    @Test
    func shuffleRotateLockedTilesFalse() {
        var grid = Grid(columns: 4, rows: 4)
        grid.tiles[0][0].isLocked = true
        grid.tiles[3][3].isLocked = true
        let sut = NetGridController(grid: grid)

        sut.shuffle(rotateLockedTiles: false)

        #expect(sut.tileOrientations(forRow: 0)[0] == .north)
        #expect(sut.tileOrientations(forRow: 3)[3] == .north)
    }

    @Test
    func shuffleRotateLockedTilesTrue() {
        var rng = MersenneTwister(seed: 89_167_249)
        var grid = Grid(columns: 4, rows: 4)
        grid.tiles[0][0].isLocked = true
        grid.tiles[3][3].isLocked = true
        let sut = NetGridController(grid: grid)

        sut.shuffle(using: &rng, rotateLockedTiles: true)

        #expect(sut.tileOrientations(forRow: 0) == [.west, .west, .south, .west])
        #expect(sut.tileOrientations(forRow: 1) == [.north, .north, .north, .south])
        #expect(sut.tileOrientations(forRow: 2) == [.south, .east, .west, .west])
        #expect(sut.tileOrientations(forRow: 3) == [.west, .east, .north, .south])
    }

    @Test
    func canRotateTile() {
        let grid = Grid(columns: 1, rows: 1)
        let sut = NetGridController(grid: grid)

        #expect(sut.canRotateTile(atColumn: 0, row: 0))
    }

    @Test
    func canRotateTile_isLockedTile() {
        var grid = Grid(columns: 1, rows: 1)
        grid[column: 0, row: 0].isLocked = true
        let sut = NetGridController(grid: grid)

        #expect(!sut.canRotateTile(atColumn: 0, row: 0))
    }

    @Test
    func rotateTile_clockwise() {
        let grid = Grid(columns: 1, rows: 1)
        let sut = NetGridController(grid: grid)

        sut.rotateTile(atColumn: 0, row: 0, direction: .clockwise)

        #expect(sut.grid[column: 0, row: 0].orientation == .east)
    }

    @Test
    func rotateTile_counterClockwise() {
        let grid = Grid(columns: 1, rows: 1)
        let sut = NetGridController(grid: grid)

        sut.rotateTile(atColumn: 0, row: 0, direction: .counterClockwise)

        #expect(sut.grid[column: 0, row: 0].orientation == .west)
    }

    @Test
    func rotateTile_ignoreLockedTile_true() {
        var grid = Grid(columns: 1, rows: 1)
        grid[column: 0, row: 0].isLocked = true
        let sut = NetGridController(grid: grid)

        sut.rotateTile(atColumn: 0, row: 0, direction: .clockwise, ignoreIfLocked: true)

        #expect(sut.grid[column: 0, row: 0].orientation == .north)
    }

    @Test
    func rotateTile_ignoreLockedTile_false() {
        var grid = Grid(columns: 1, rows: 1)
        grid[column: 0, row: 0].isLocked = true
        let sut = NetGridController(grid: grid)

        sut.rotateTile(atColumn: 0, row: 0, direction: .clockwise, ignoreIfLocked: false)

        #expect(sut.grid[column: 0, row: 0].orientation == .east)
    }

    @Test
    func setTileOrientation() {
        let grid = Grid(columns: 1, rows: 1)
        let sut = NetGridController(grid: grid)

        sut.setTileOrientation(atColumn: 0, row: 0, orientation: .south)

        #expect(sut.grid[column: 0, row: 0].orientation == .south)
    }

    @Test
    func gameId() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/net.html#4x4:48225b3556d73a64
        let gridGen = NetGridGenerator(columns: 4, rows: 4)
        try gridGen.loadFromGameID("48225b3556d73a64")
        let sut = NetGridController(grid: gridGen.grid)

        #expect(sut.gameId() == "4x4:48225b3556d73a64")
    }

    @Test
    func gameId_wrappingTrue() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/net.html#4x4:48225b3556d73a64
        let gridGen = NetGridGenerator(columns: 4, rows: 4)
        try gridGen.loadFromGameID("48225b3556d73a64")
        var grid = gridGen.grid
        grid.wrapping = true
        let sut = NetGridController(grid: grid)

        #expect(sut.gameId() == "4x4w:48225b3556d73a64")
    }

    @Test
    func isSolved_4x4_unsolved() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/net.html#4x4:48225b3556d73a64
        let gridGen = NetGridGenerator(columns: 4, rows: 4)
        try gridGen.loadFromGameID("48225b3556d73a64")
        let sut = NetGridController(grid: gridGen.grid)

        #expect(!sut.isSolved())
    }

    @Test
    func isSolved_4x4_solved() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/net.html#4x4:8888ab6aa3de3562
        let gridGen = NetGridGenerator(columns: 4, rows: 4)
        try gridGen.loadFromGameID("8888ab6aa3de3562")
        let sut = NetGridController(grid: gridGen.grid)

        #expect(sut.isSolved())
    }

    @Test
    func isSolved_nonWrapping() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(0, 0, kind: .L, orientation: .south)
            .setTile(1, 0, kind: .L, orientation: .east)
            .setTile(0, 1, kind: .endPoint, orientation: .north)
            .setTile(1, 1, kind: .endPoint, orientation: .north)
            .setWrapping(false)
            .build()
        let sut = NetGridController(grid: grid)

        #expect(!sut.isSolved())
    }

    @Test
    func isSolved_wrapping() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(0, 0, kind: .L, orientation: .south)
            .setTile(1, 0, kind: .L, orientation: .east)
            .setTile(0, 1, kind: .endPoint, orientation: .north)
            .setTile(1, 1, kind: .endPoint, orientation: .north)
            .setWrapping(true)
            .build()
        let sut = NetGridController(grid: grid)

        #expect(sut.isSolved())
    }

    @Test
    func isSolved_loopingGrid_returnsFalse() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(0, 0, kind: .L, orientation: .east)
            .setTile(1, 0, kind: .L, orientation: .south)
            .setTile(0, 1, kind: .L, orientation: .north)
            .setTile(1, 1, kind: .L, orientation: .west)
            .build()
        let sut = NetGridController(grid: grid)

        #expect(!sut.isSolved())
    }

    @Test
    func isInvalid_4x4_solved_returnsFalse() throws {
        // Game available at:
        // https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/net.html#4x4:8888ab6aa3de3562
        let grid = try TestGridBuilder(columns: 4, rows: 4)
            .fromGameID("8888ab6aa3de3562")
            .setAllTilesLocked(true)
            .build()
        let sut = NetGridController(grid: grid)

        #expect(!sut.isInvalid())
    }

    @Test
    func isInvalid_nonLockedGrid_returnsFalse() {
        let grid = TestGridBuilder(columns: 1, rows: 1)
            .build()
        let sut = NetGridController(grid: grid)

        #expect(!sut.isInvalid())
    }

    @Test
    func isInvalid_lockedGrid_subNetwork_returnsTrue() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(0, 0, kind: .endPoint, orientation: .east, locked: true)
            .setTile(1, 0, kind: .endPoint, orientation: .west, locked: true)
            .build()
        let sut = NetGridController(grid: grid)

        #expect(sut.isInvalid())
    }

    @Test
    func isInvalid_nonLockedGrid_loop_returnsFalse() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(0, 0, kind: .L, orientation: .east, locked: false)
            .setTile(1, 0, kind: .L, orientation: .south, locked: true)
            .setTile(0, 1, kind: .L, orientation: .north, locked: true)
            .setTile(1, 1, kind: .L, orientation: .west, locked: true)
            .build()
        let sut = NetGridController(grid: grid)

        #expect(!sut.isInvalid())
    }

    @Test
    func isInvalid_lockedTileFacingAwayFromOtherLockedTileWithNoConnection_returnsFalse() {
        let grid = TestGridBuilder(columns: 4, rows: 4)
            .setTile(1, 1, kind: .L, orientation: .west, locked: true)
            .setTile(2, 1, kind: .L, orientation: .east, locked: true)
            .build()
        let sut = NetGridController(grid: grid)

        #expect(!sut.isInvalid())
    }

    @Test
    func isInvalid_lockedGrid_loop_returnsTrue() {
        let grid = TestGridBuilder(columns: 2, rows: 2)
            .setTile(0, 0, kind: .L, orientation: .east, locked: true)
            .setTile(1, 0, kind: .L, orientation: .south, locked: true)
            .setTile(0, 1, kind: .L, orientation: .north, locked: true)
            .setTile(1, 1, kind: .L, orientation: .west, locked: true)
            .build()
        let sut = NetGridController(grid: grid)

        #expect(sut.isInvalid())
    }

    @Test
    func isInvalid_lockedTileFacingBarrier_returnsTrue() {
        let grid = TestGridBuilder(columns: 2, rows: 1)
            .setTile(0, 0, kind: .endPoint, orientation: .west, locked: true)
            .build()
        let sut = NetGridController(grid: grid)

        #expect(sut.isInvalid())
    }

    @Test
    func isInvalid_lockedTileFacingLockedTileWithNoAvailablePorts_returnsTrue() {
        let grid = TestGridBuilder(columns: 3, rows: 3)
            .setTile(0, 1, kind: .endPoint, orientation: .east, locked: true)
            .setTile(1, 1, kind: .endPoint, orientation: .east, locked: true)
            .build()
        let sut = NetGridController(grid: grid)

        #expect(sut.isInvalid())
    }
}
