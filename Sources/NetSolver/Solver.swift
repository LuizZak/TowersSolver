import Commons

/// Solver for a Net game
public final class Solver: GameSolverType {
    private(set) public var grid: Grid
    public var maxGuesses: Int = 0

    private(set) public var state: SolverState = .unsolved

    public init(grid: Grid) {
        self.grid = grid
    }

    /// Attempts to solve the grid for this solver, returning a boolean value
    /// indicating whether the solve attempt succeeded.
    public func solve() -> SolverState {
        let solverInvocation = SolverInvocation(grid: grid)
        solverInvocation.maxGuesses = maxGuesses

        enqueueInitialSteps(on: solverInvocation)

        let result = performSolverCycles(solverInvocation)
        state = result

        return result
    }

    /// Performs solver cycles for a given solver, including any guesses, and
    /// returns a resulting solver state.
    func performSolverCycles(_ solver: SolverInvocation) -> SolverState {
        while true {
            let result = solver.apply()
            grid = result.grid

            switch result.state {
            case .unsolved:
                let preGrid = solver.grid

                let step = LoopDetectionSolverStep()

                solver.enqueue(step)
                let result = solver.apply()

                switch result.state {
                case .solved:
                    self.grid = result.grid
                    return .solved

                default:
                    break
                }

                if preGrid != solver.grid {
                    continue
                }

                switch solver.performGuessMoves() {
                case .gridSolved(let grid):
                    self.grid = grid
                    return .solved

                case .gridChanged:
                    continue

                case .gridInvalid:
                    return .invalid

                case .guessesExhausted, .gridUnchanged:
                    return .unsolved
                }

            case .solved, .invalid, .unsolvable:
                return result.state
            }
        }
    }

    func enqueueInitialSteps(on delegate: NetSolverDelegate) {
        for row in 0..<grid.rows {
            for column in 0..<grid.columns {
                // Enqueue barrier checks for tiles bordering barriers
                if !grid.barriersForTile(atColumn: column, row: row).isEmpty {
                    delegate.enqueue(AwayFromBarriersSolverStep(column: column, row: row))
                }

                // Enqueue end-point checks
                if grid[column: column, row: row].kind == .endPoint {
                    delegate.enqueue(EndPointNeighborsSolverStep(column: column, row: row))
                }
            }
        }

        delegate.enqueue(FlankedTileCheckerSolverStep())
    }
}
