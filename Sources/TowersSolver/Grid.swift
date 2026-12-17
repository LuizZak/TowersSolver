public struct Grid: Sendable {
    private(set) public var cells: [Cell]

    /// Values of visibility hints around the grid.
    /// Each side of the grid is covered w/ numbers telling how many towers can
    /// be see from that side looking across to the other side in a straight line.
    /// Visibility values of 0 indicate no visibility hints.
    public var visibilities: Visibilities

    /// Size of the square grid
    public let size: Int

    /// Returns true if all cells are currently solved.
    public var isSolved: Bool {
        for cell in cells {
            switch cell {
            case .solved:
                continue

            default:
                return false
            }
        }

        return true
    }

    /// Inits a grid of a specified side length.
    /// - precondition: size > 1
    public init(size: Int) {
        assert(size > 1, "size > 1")

        self.size = size

        cells = Array(repeating: .empty, count: size * size)

        // Init visibility hints for grid
        // Hints appear on the corners of the grid and have a number between
        // 1 - (grid size), and are used to solve the puzzle by saying how many
        // towers are visible from that corner of the grid looking past to the
        // opposite side.
        visibilities = Visibilities(size: size)
    }

    /// Restores all cell hints to either empty or to all possible values (if
    /// `toAllPossible` == true).
    ///
    /// Solved cells are left untouched.
    public mutating func resetHints(toAllPossible: Bool) {
        let set = Set(1...size)

        cells = cells.map { cell in
            switch cell {
            case .empty, .hint:
                return toAllPossible ? .hint(set) : .empty
            default:
                return cell
            }
        }
    }

    /// Removes a height from the hint of a cell at a given coordinate.
    ///
    /// Solved cells are left untouched.
    public mutating func markNot(x: Int, y: Int, height: Int) {
        modifyingCellAt(x: x, y: y) { cell in
            switch cell {
            case .hint(let hints):
                cell = .hint(hints.subtracting([height]))
            default:
                break
            }
        }
    }

    /// Marks a cell at a given x, y coordinate as solved with a given height
    public mutating func markSolved(x: Int, y: Int, height: Int) {
        modifyingCellAt(x: x, y: y) { cell in
            cell = .solved(height)
        }
    }

    /// Returns an array of cells that represents the cells at a vertical column
    /// when looking at a given direction.
    ///
    /// If `orientation == .lookingDown` the array goes from `y = 0` to y = size - 1,
    /// otherwise it goes from `y = size - 1` to `y = 0`.
    public func column(x: Int, orientation: ColumnOrientation) -> [Cell] {
        let cells = (0..<size).map { y in
            cellAt(x: x, y: y)
        }

        return orientation == .lookingDown ? cells : cells.reversed()
    }

    /// Returns an array of cells that represents the cells at a horizontal line
    /// when looking at a given direction.
    ///
    /// If `orientation == .lookingFromLeft` the array goes from `x = 0` to x = size - 1,
    /// otherwise it goes from `x = size - 1` to `x = 0`.
    public func row(y: Int, orientation: RowOrientation) -> [Cell] {
        let cells = (0..<size).map { x in
            cellAt(x: x, y: y)
        }

        return orientation == .lookingFromLeft ? cells : cells.reversed()
    }

    func columnView(x: Int, orientation: ColumnOrientation) -> CellView {
        switch orientation {
        case .lookingDown:
            return CellView(grid: self, source: .column(x, reversed: false))

        case .lookingUp:
            return CellView(grid: self, source: .column(x, reversed: true))
        }
    }

    func rowView(y: Int, orientation: RowOrientation) -> CellView {
        switch orientation {
        case .lookingFromLeft:
            return CellView(grid: self, source: .row(y, reversed: false))

        case .lookingFromRight:
            return CellView(grid: self, source: .row(y, reversed: true))
        }
    }

    /// Gets a cell at a given coordinate.
    public func cellAt(x: Int, y: Int) -> Cell {
        return cells[_index(forX: x, y: y)]
    }

    /// Changes the cell at a given coordinate to a specified cell value.
    public mutating func setCellAt(x: Int, y: Int, to cell: Cell) {
        cells[_index(forX: x, y: y)] = cell
    }

    public mutating func modifyingCellAt(x: Int, y: Int, _ closure: (inout Cell) -> Void) {
        closure(&cells[_index(forX: x, y: y)])
    }

    func _index(forX x: Int, y: Int) -> Int {
        return x + y * size
    }

    /// Stores the rows of visibility hints around the grid.
    public struct Visibilities: Sendable {
        public var top: [Int]
        public var right: [Int]
        public var bottom: [Int]
        public var left: [Int]

        /// Returns a sequential array containing the combination of
        /// `top + bottom + left + right`
        public var asArray: [Int] {
            top + bottom + left + right
        }

        /// Gets or sets the hint at a specified index.
        /// Indices are mapped into sides top -> bottom -> left -> right, where
        /// at every (gridSize) count the next index wraps into the first index
        /// in next side array.
        ///
        /// - precondition: `index < top.count + bottom.count + left.count + right.count`
        public subscript(index: Int) -> Int {
            get {
                asArray[index]
            }
            set {
                var index = index

                if index < top.count {
                    top[index] = newValue
                    return
                }
                index -= top.count

                if index < bottom.count {
                    bottom[index] = newValue
                    return
                }
                index -= bottom.count

                if index < left.count {
                    left[index] = newValue
                    return
                }
                index -= left.count

                if index < right.count {
                    right[index] = newValue
                    return
                }

                preconditionFailure("\(index) <= \(top.count + bottom.count + left.count + right.count)")
            }
        }

        public init(size: Int) {
            // Init with all zeroes on all corners
            let runs = Array(repeating: 0, count: size)

            top = runs
            right = runs
            bottom = runs
            left = runs
        }
    }

    public enum ColumnOrientation: Sendable, BitwiseCopyable {
        /// Looking from the top of the grid downwards
        case lookingDown

        /// Looking from the bottom of the grid upwards
        case lookingUp
    }

    public enum RowOrientation: Sendable, BitwiseCopyable {
        /// Looking from the left side of the grid out to the right side
        case lookingFromLeft

        /// Looking from the right side of the grid out to the left side
        case lookingFromRight
    }
}

/// Represents a grid cell, w/ either a solved or unsolved state.
public enum Cell: Equatable, Sendable {
    /// Cell is empty- no hint or solution is currently in place.
    case empty

    /// Cell is not solved, but contains a set of possible heights.
    case hint(Set<Int>)

    /// Cell is solved with a given height.
    case solved(Int)

    public var hints: Set<Int>? {
        switch self {
        case .hint(let hints):
            return hints

        default:
            return nil
        }
    }

    /// Returns `true` if this cell is not solved, but has a hint.
    public var hasHints: Bool {
        switch self {
        case .hint:
            return true

        default:
            return false
        }
    }

    /// Returns `true` if this cell has a solution number set in (either correct
    /// or incorrect), i.e. `self` is an instance of `Cell.solved`
    public var hasSolution: Bool {
        if case .solved = self {
            return true
        }

        return false
    }

    public var solution: Int? {
        if case .solved(let s) = self {
            return s
        }

        return nil
    }

    @inlinable
    func symmetricDifference(_ value: inout Set<Int>) {
        switch self {
        case .empty:
            break

        case .solved(let h1):
            if value.contains(h1) {
                value.remove(h1)
            } else {
                value.insert(h1)
            }

        case .hint(let hints):
            value.formSymmetricDifference(hints)
        }
    }

    /// Returns a cell for a specified set of heights, with a different case
    /// that best matches the heights list.
    ///
    /// - If `heights.count > 1`, returns `.hint(heights)`
    /// - If `heights.count == 1`, returns `.solved(heights[0])`
    /// - If `heights.count == 0`, returns `.empty`
    public static func fromHeights(_ heights: Set<Int>) -> Cell {
        if heights.count == 0 {
            return .empty
        }

        if heights.count == 1 {
            return .solved(heights.first!)
        }

        return .hint(heights)
    }
}

extension Sequence where Iterator.Element == Cell {
    /// Returns `true` if all towers in this sequence have a solution assigned.
    public func areSolved() -> Bool {
        return !contains(where: { !$0.hasSolution })
    }

    /// For each cell in this sequence, returns the height associated with its
    /// solution. Places 0 on indexes of cells that where not solved yet.
    public func solutionHeights() -> [Int] {
        return map { cell in cell.solution ?? 0 }
    }
}

public struct CellView {
    public var grid: Grid
    public var source: Source

    public enum Source {
        case row(Int, reversed: Bool)
        case column(Int, reversed: Bool)
    }
}

extension CellView: BidirectionalCollection {
    public typealias Element = Cell
    public typealias Index = Int

    @inlinable
    public var startIndex: Int {
        0
    }

    @inlinable
    public var endIndex: Int {
        grid.size
    }

    @inlinable
    public subscript(position: Int) -> Cell {
        get {
            switch source {
            case .row(let row, reversed: false):
                return grid.cellAt(x: position, y: row)

            case .row(let row, reversed: true):
                return grid.cellAt(x: (grid.size - 1) - position, y: row)

            case .column(let column, reversed: false):
                return grid.cellAt(x: column, y: position)

            case .column(let column, reversed: true):
                return grid.cellAt(x: column, y: (grid.size - 1) - position)
            }
        }
    }

    @inlinable
    public func index(after i: Int) -> Int {
        i + 1
    }

    @inlinable
    public func index(before i: Int) -> Int {
        i - 1
    }
}
