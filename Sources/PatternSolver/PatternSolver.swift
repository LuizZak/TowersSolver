import Foundation
import Commons
import Geometry

public class PatternSolver: GameSolverType {
    private var _pending: PendingCheckList
    private var _performedGuesses: Int = 0

    private(set) public var state: SolverState
    private(set) public var grid: PatternGrid

    /// Maximum number of guesses to apply before giving up on the resolution of
    /// ambiguous grids.
    public var maxGuesses: Int = 10

    public init(grid: PatternGrid) {
        self.grid = grid
        state = .unsolved

        _pending = PendingCheckList(grid: grid)
    }

    @discardableResult
    public func solve() -> SolverState {
        _pending.markGridPending()

        repeat {
            // Run a round of regular grid resolution
            while _pending.hasPendingChecks {
                PatternSolver.analyzeGrid(grid: &grid, entries: &_pending)
            }

            updateState()

            guard grid.isValid() else {
                break
            }

            // Apply a guess
            guard _performedGuesses < maxGuesses else {
                break
            }
            defer { _performedGuesses += 1 }

            let guesser = PatternGuesser(grid: grid)
            guard let guess = guesser.generateNextGuess(index: _performedGuesses) else {
                break
            }
            guess.apply(to: &guesser.grid)

            let subSolver = makeSubSolver(grid: guesser.grid)

            let result = subSolver.solve()
            switch result {
            case .solved:
                self.grid = subSolver.grid
                self.state = subSolver.state

            case .unsolvable, .invalid:
                PatternSolver.applyMoves(guess.invalidatingMoves, to: &grid, entries: &_pending)

            case .unsolved:
                break
            }

            updateState()
        } while state != .solved && grid.isValid()

        return state
    }

    func makeSubSolver(grid: PatternGrid, maxGuesses: Int = 0) -> PatternSolver {
        let subSolver = PatternSolver(grid: grid)
        subSolver.maxGuesses = maxGuesses

        return subSolver
    }

    func updateState() {
        if grid.isSolved() {
            state = .solved
        } else if !grid.isValid() {
            state = .invalid
        } else {
            state = .unsolved
        }
    }

    private static func applyMove(
        _ move: PatternMove,
        to grid: inout PatternGrid,
        entries: inout PendingCheckList
    ) {
        entries.markTilesPending(move.affectedTileCoordinates)

        move.apply(to: &grid)
    }

    private static func applyMoves(
        _ moves: [PatternMove],
        to grid: inout PatternGrid,
        entries: inout PendingCheckList
    ) {
        for move in moves {
            entries.markTilesPending(move.affectedTileCoordinates)
        }

        moves.apply(to: &grid)
    }

    private static func analyzeGrid(
        grid: inout PatternGrid,
        entries: inout PendingCheckList
    ) {
        runStepAcrossLines(&grid, entries: &entries) { hint, tiles, setState in
            func stateAt(_ index: Int) -> PatternTile.State? {
                if index < 0 || index >= tiles.count {
                    return nil
                }

                return tiles[index].state
            }
            func setStates(_ indices: some Sequence<Int>, _ state: PatternTile.State) {
                for index in indices {
                    if tiles[index].state == state {
                        continue
                    }

                    setState(index, state)
                }
            }

            // Ignore completed tile lists, whether they are correctly solved
            // or not
            guard tiles.hasUndecidedTile() else {
                return
            }

            if hint.requiredDarkTiles == tiles.darkTileCount() {
                // If the dark tile count match the required hints, mark remaining
                // tiles as light
                for index in 0..<tiles.count {
                    if tiles[index].state != .dark {
                        setState(index, .light)
                    }
                }

                return
            } else if hint.requiredDarkTiles == tiles.darkTileCount() + tiles.undecidedTileCount() {
                // Conversely, if the required dark tile space matches the available
                // undecided space, fill the undecided tiles as dark
                for index in 0..<tiles.count {
                    if tiles[index].state == .undecided {
                        setState(index, .dark)
                    }
                }

                return
            }

            // Run tile fitter
            let tileFitter = TileFitter(hint: hint, tiles: Array(tiles))

            // Mark leading/trailing tiles that are guaranteed to be light
            if let earliestDarkTile = tileFitter.earliestDarkTile(), earliestDarkTile > 0 {
                setStates(0..<earliestDarkTile, .light)
            }
            if let latestDarkTile = tileFitter.latestDarkTile(), latestDarkTile < tiles.count - 1 {
                setStates((latestDarkTile + 1)..<tiles.count, .light)
            }

            // Clear spaces that are too small to fit any run that may overlap
            // those spaces
            for availableSpace in tiles.availableSpaceRuns() where !tiles[availableSpace].hasDarkTile() {
                guard let minRunLength = tileFitter.potentialRunLengths(forTileAt: availableSpace.startIndex)?.min() else {
                    continue
                }

                if availableSpace.count < minRunLength {
                    setStates(availableSpace, .light)
                }
            }

            // Mark tiles from overlapping ranges as dark
            let overlaps = tileFitter.overlappingIntervals()
            for case let (i, overlap?) in overlaps.enumerated() {
                setStates(overlap, .dark)

                // For overlaps that match the exact hint length, surround dark
                // tiles with light tiles
                let run = hint.runs[i]
                if overlap.count == run {
                    if overlap.lowerBound > 0 {
                        if stateAt(overlap.lowerBound - 1) != .light {
                            setState(overlap.lowerBound - 1, .light)
                        }
                    }
                    if overlap.upperBound < tiles.count {
                        if stateAt(overlap.upperBound) != .light {
                            setState(overlap.upperBound, .light)
                        }
                    }
                }
            }

            // Inspect gaps in possible dark tile runs that are definitely light.
            if
                let earliest = tileFitter.earliestAlignedRuns(),
                let latest = tileFitter.latestAlignedRuns()
            {
                assert(earliest.count == latest.count)

                for index in 0..<(earliest.count - 1) {
                    let latestCurrent = latest[index]
                    let earliestNext = earliest[index + 1]

                    // If the latest possible allocation for this run index does
                    // not overlap the earliest possible allocation for the next
                    // one, it indicates that all tiles in between are light.
                    guard latestCurrent.upperBound < earliestNext.lowerBound else {
                        continue
                    }

                    setStates(latestCurrent.upperBound..<earliestNext.lowerBound, .light)
                }
            }

            // For every dark tile, query for guaranteed dark tiles in the
            // surroundings.
            for darkTileRun in tiles.darkTileRuns() {
                let guaranteed = tileFitter.guaranteedDarkTilesSurrounding(
                    tileAtIndex: darkTileRun.lowerBound
                )

                setStates(guaranteed, .dark)

                // Also inspect the potential run lengths on top of a tile,
                // surrounding that tile with light tiles if the length happen
                // to be the only possible run length at that point.
                if stateAt(darkTileRun.lowerBound - 1) == .undecided || stateAt(darkTileRun.upperBound) == .undecided {
                    if let runLengths = tileFitter.potentialRunLengths(forTileAt: darkTileRun.lowerBound) {
                        guard runLengths.count == 1, let runLength = runLengths.first else {
                            continue
                        }

                        guard runLength == darkTileRun.count else {
                            continue
                        }

                        if darkTileRun.lowerBound > 0 && stateAt(darkTileRun.lowerBound - 1) != .light {
                            setState(darkTileRun.lowerBound - 1, .light)
                        }
                        if darkTileRun.upperBound < tiles.count && stateAt(darkTileRun.upperBound) != .light {
                            setState(darkTileRun.upperBound, .light)
                        }
                    }
                }
            }
        }
    }

    /// Runs a given closure for each solution direction (column, row) in the
    /// `entries` list, passing in the hint and the array of tiles for each
    /// direction.
    ///
    /// Also provides a closure that when fed an index and a state, changes the
    /// state for the tile at the given index on the appropriate column/row that
    /// it belongs.
    ///
    /// Returns a new grid that the closure has modified, along with a set of
    /// columns/rows that where affected in the process.
    private static func runStepAcrossLines(
        _ grid: inout PatternGrid,
        entries: inout PendingCheckList,
        _ step: @Sendable @escaping (
            _ hint: PatternGrid.RunsHint,
            _ tiles: GridTileView<PatternGrid>,
            _ setState: (_ index: Int, _ state: PatternTile.State) -> Void
        ) -> Void
    ) {
        let moves: ConcurrentValue<[PatternMove]> = .init(wrappedValue: [])

        let localGrid = grid
        let localEntries = entries

        let parallel = ParallelQueue()

        // Examine each row/column and collect potential moves
        parallel.addBlock {
            var localMoves: [PatternMove] = []

            localEntries.forEachPendingColumn { column in
                let hint = localGrid.hintForColumn(column)
                let tiles = localGrid.tilesInColumn(column)

                step(hint, tiles, { index, state in
                    let coordinate = PatternGrid.CoordinateType(column: column, row: index)

                    switch state {
                    case .dark:
                        localMoves.append(.markAsDark(localGrid.viewForTile(coordinate)))

                    case .light:
                        localMoves.append(.markAsLight(localGrid.viewForTile(coordinate)))

                    case .undecided:
                        localMoves.append(.markAsUndecided(localGrid.viewForTile(coordinate)))
                    }
                })
            }

            moves.modifyingValue { moves in
                moves.append(contentsOf: localMoves)
            }
        }

        parallel.addBlock {
            var localMoves: [PatternMove] = []

            localEntries.forEachPendingRow { row in
                let hint = localGrid.hintForRow(row)
                let tiles = localGrid.tilesInRow(row)

                step(hint, tiles, { index, state in
                    let coordinate = PatternGrid.CoordinateType(column: index, row: row)

                    switch state {
                    case .dark:
                        localMoves.append(.markAsDark(localGrid.viewForTile(coordinate)))

                    case .light:
                        localMoves.append(.markAsLight(localGrid.viewForTile(coordinate)))

                    case .undecided:
                        localMoves.append(.markAsUndecided(localGrid.viewForTile(coordinate)))
                    }
                })
            }

            moves.modifyingValue { moves in
                moves.append(contentsOf: localMoves)
            }
        }

        parallel.waitForCompletion()

        // Satisfy before applying moves
        entries.satisfyAll()

        // Apply moves and return
        applyMoves(moves.wrappedValue, to: &grid, entries: &entries)
    }

    /// Marks columns/rows of a grid as pending checks.
    private struct PendingCheckList {
        private var columnCount: Int
        private var rowCount: Int

        private var _columns: Bitmask64
        private var _rows: Bitmask64

        /// Returns `true` if any column or row on this check list are marked as
        /// pending.
        var hasPendingChecks: Bool {
            _columns.isNonZero || _rows.isNonZero
        }

        init(columnCount: Int, rowCount: Int) {
            self.columnCount = columnCount
            self.rowCount = rowCount

            _columns = 0
            _rows = 0

            // Ensure we have enough bits for each dimension
            _columns.ensureCapacity(columnCount)
            _rows.ensureCapacity(rowCount)
        }

        init(grid: PatternGrid) {
            self.init(columnCount: grid.columns, rowCount: grid.rows)
        }

        func forEachPendingColumn<E>(_ closure: (_ column: Int) throws(E) -> Void) throws(E) {
            try _columns.forEachOnBitIndex { column throws(E) in
                try closure(column)
            }
        }

        func forEachPendingRow<E>(_ closure: (_ row: Int) throws(E) -> Void) throws(E) {
            try _rows.forEachOnBitIndex { row throws(E) in
                try closure(row)
            }
        }

        /// Marks all rows/columns as satisfied.
        mutating func satisfyAll() {
            _columns.setAllBits(state: false)
            _rows.setAllBits(state: false)
        }

        /// Marks a given column index as satisfied.
        mutating func satisfyColumn(_ column: Int) {
            assert(column < columnCount)

            _columns.setBitOff(column)
        }

        /// Marks a given row index as satisfied.
        mutating func satisfyRow(_ row: Int) {
            assert(row < rowCount)

            _rows.setBitOff(row)
        }

        /// Marks a tile as pending a check.
        mutating func markTilePending(column: Int, row: Int) {
            assert(column < columnCount)
            assert(row < rowCount)

            _columns.setBitOn(column)
            _rows.setBitOn(row)
        }

        /// Marks a tile as pending a check.
        @inline(always)
        mutating func markTilePending(_ coordinate: PatternGrid.CoordinateType) {
            markTilePending(column: coordinate.column, row: coordinate.row)
        }

        /// Marks a list of tiles as pending a check.
        @inline(always)
        mutating func markTilesPending(_ coordinates: some Sequence<PatternGrid.CoordinateType>) {
            for coord in coordinates {
                markTilePending(coord)
            }
        }

        /// Marks the whole set of columns and rows as pending.
        mutating func markGridPending() {
            _columns.setBitRange(offset: 0, count: columnCount, state: true)
            _rows.setBitRange(offset: 0, count: rowCount, state: true)
        }
    }
}

private final class ParallelQueue {
    let queue: OperationQueue = OperationQueue()
    var blocks: [@Sendable () -> Void] = []

    func addBlock(_ block: @Sendable @escaping () -> Void) {
        blocks.append(block)
    }

    @inline(always)
    func waitForCompletion(sequential: Bool = false) {
        defer { blocks.removeAll() }

        if sequential {
            for block in blocks {
                block()
            }
        } else {
            blocks.forEach(queue.addOperation(_:))
            queue.waitUntilAllOperationsAreFinished()
        }
    }
}
