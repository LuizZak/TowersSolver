/// Holds all possible permutations of tower sequences in a recursive tree structure.
struct TowerVisibilityNode: Equatable, Sendable {
    static var root: Self {
        .init(height: -1)
    }

    /// Current height of this node. Is -1 if this is a root node.
    var height: Int

    /// Children of this node.
    var children: [TowerVisibilityNode]

    var isRoot: Bool {
        height == -1
    }

    var isEmpty: Bool {
        children.isEmpty
    }

    var debugDescription: String {
        if children.isEmpty {
            "\(height)"
        } else {
            "\(height) [\(children.map(\.debugDescription).joined(separator: ", "))]"
        }
    }

    init(height: Int) {
        children = []
        self.height = height
    }

    mutating func addChild(node: TowerVisibilityNode) {
        children.append(node)
    }

    /// Returns permutations of heights found on this node and all children nodes
    /// that amount to a given final visible tower count.
    ///
    /// Each entry in the outer array is the possible tower heights, ordered
    /// depth wise.
    ///
    /// All other permutations are not included, and if no combinations of nodes
    /// results in the requested visibility, an empty array is returned.
    func permutations(ofVisibleTowers visible: Int) -> [[Int]] {
        if isEmpty {
            return []
        }

        var all: [[Int]] = []
        var scratch: [Int] = .init(repeating: 0, count: _depth() - 1)

        for child in children {
            child._traverse(heightBudget: visible, highest: 0, index: 0, &scratch, &all)
        }

        return all
    }

    private func _traverse(
        heightBudget: Int,
        highest: Int,
        index: Int,
        _ heights: inout [Int],
        _ dumpTo: inout [[Int]]
    ) {
        var heightBudget = heightBudget
        var highest = highest

        // Bump to visible towers count and check if we exceeded maximum height
        if highest < height {
            if heightBudget < 1 {
                return
            }

            highest = height
            heightBudget -= 1
        }

        heights[index] = height

        if children.count == 0 && heightBudget == 0 {
            dumpTo.append(heights)
        } else {
            for child in children {
                child._traverse(heightBudget: heightBudget, highest: highest, index: index + 1, &heights, &dumpTo)
            }
        }
    }

    /// From all valid possibilities represented by this tree, returns all the
    /// possible values at a given index (depth on the tree).
    func possibleSolutionHeights(at index: Int) -> Set<Int> {
        var set = Set<Int>()

        _possibleSolutionHeights(at: index, set: &set)

        return set
    }

    /// Returns all possible solution heights that can be represented by this
    /// tower visibility node instance, indexed by order.
    func allPossibleSolutionHeights() -> [Set<Int>] {
        var result: [Set<Int>] = .init(repeating: [], count: _depth() - 1)

        _possibleSolutionHeights(depth: 0, result: &result)

        return result
    }

    private func _possibleSolutionHeights(at index: Int, set: inout Set<Int>) {
        if isRoot || index > 0 {
            for child in children {
                child._possibleSolutionHeights(at: isRoot ? index : index - 1, set: &set)
            }
        } else if index == 0 {
            set.insert(height)
        }
    }

    private func _possibleSolutionHeights(depth: Int, result: inout [Set<Int>]) {
        for child in children {
            child._possibleSolutionHeights(
                depth: isRoot ? depth : depth + 1,
                result: &result
            )
        }

        if !isRoot {
            result[depth].insert(height)
        }
    }

    mutating func removeHeight(_ height: Int, atIndex index: Int) {
        if isRoot {
            if index == 0 {
                for i in (0..<children.count).reversed() {
                    if children[i].height == height {
                        children.remove(at: i)
                    }
                }
            } else {
                for i in 0..<children.count {
                    children[i].removeHeight(height, atIndex: index)
                }
            }
        } else {
            if index == 1 {
                for i in (0..<children.count).reversed() {
                    if children[i].height == height {
                        children.remove(at: i)
                    }
                }
            } else if index > 1 {
                for i in 0..<children.count {
                    children[i].removeHeight(height, atIndex: index - 1)
                }
            }
        }
    }

    mutating func setHeight(_ height: Int, atIndex index: Int) {
        if isRoot {
            for i in (0..<children.count).reversed() {
                if index == 0 {
                    if children[i].height != height {
                        children.remove(at: i)
                    }
                } else {
                    if children[i].height == height {
                        children.remove(at: i)
                    } else {
                        children[i].setHeight(height, atIndex: index)
                    }
                }
            }
        } else if index > 0 {
            for i in (0..<children.count).reversed() {
                if index == 1 {
                    if children[i].height != height {
                        children.remove(at: i)
                    }
                } else if index > 1 {
                    if children[i].height == height {
                        children.remove(at: i)
                    } else {
                        children[i].setHeight(height, atIndex: index - 1)
                    }
                }
            }
        }
    }

    private mutating func removeHeight(_ height: Int) {
        for i in (0..<children.count).reversed() {
            children[i].removeHeight(height)

            if children[i].height == height {
                children.remove(at: i)
            }
        }
    }

    /// Strips all children that are shallower than a given depth, returning the
    /// depth of this node in the process.
    @discardableResult
    mutating func stripShallower(than depth: Int) -> Int {
        var selfDepth = 1

        for i in (0..<children.count).reversed() {
            let childDepth = children[i].stripShallower(than: depth - 1)

            if childDepth < depth {
                children.remove(at: i)
            } else {
                selfDepth = max(selfDepth, childDepth + 1)
            }
        }

        return selfDepth
    }

    private func _depth() -> Int {
        var result = 1

        for child in children {
            result = max(result, child._depth() + 1)
        }

        return result
    }
}

extension TowerVisibilityNode {
    /// Returns a root visibility node of value -1, with children that represent
    /// all possible permutations of combinations of available heights for the
    /// given cell list.
    ///
    /// Non-solvable permutations (when e.g. a combination leaves a cell that
    /// cannot be filled with any valid value) are stripped away before returning.
    static func visibilities<C: Collection>(from cells: C) -> TowerVisibilityNode where C.Element == Cell, C.Index == Int {
        var root = TowerVisibilityNode(height: -1)
        _permute(onto: &root, cells: cells)

        root.stripShallower(than: cells.count)

        return root
    }

    private static func _permute<C: Collection>(onto node: inout TowerVisibilityNode, cells: C) where C.Element == Cell, C.Index == Int {
        guard let next = cells.first else {
            return
        }

        @inline(always)
        func propagate(_ height: Int) {
            var newNode = TowerVisibilityNode(height: height)

            if cells.count > 1 {
                let rem = _strippingHeight(height, from: cells[1...])
                _permute(onto: &newNode, cells: rem)
            }

            node.addChild(node: newNode)
        }

        switch next {
        case .solved(let h1):
            propagate(h1)

        case .hint(let hints):
            for height in hints {
                propagate(height)
            }

        case .empty:
            break
        }
    }

    private static func _strippingHeight<C: Collection>(_ height: Int, from cells: C) -> [Cell] where C.Element == Cell {
        return cells.map { cell in
            switch cell {
            case .empty:
                return cell

            case .hint(var heights):
                heights.remove(height)

                return Cell.fromHeights(heights)

            case .solved(let h):
                if h == height {
                    return .empty
                }

                return cell
            }
        }
    }
}
