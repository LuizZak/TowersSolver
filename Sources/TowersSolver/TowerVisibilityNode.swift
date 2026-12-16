/// Holds all possible permutations of tower sequences in a recursive tree structure.
struct TowerVisibilityNode: Sendable {
    private var _depth: Int = 0

    var children: [TowerVisibilityNode]
    var height: Int

    init(height: Int) {
        children = []
        self.height = height
    }

    mutating func addChild(node: TowerVisibilityNode) {
        children.append(node)
    }

    /// Returns permutations of heights found on this node and all children nodes
    /// that amount to a given final visible tower count.
    /// All other permutations are not included, and if no combinations of nodes
    /// results in the requested visibility, an empty array is returned.
    func permutations(ofVisibleTowers visible: Int, ignoreRoot: Bool = true) -> [[Int]] {
        var all: [[Int]] = []

        _traverse(heightBudget: visible, highest: 0, ignoreRoot: ignoreRoot, [], &all)

        return all
    }

    private func _traverse(
        heightBudget: Int,
        highest: Int,
        ignoreRoot: Bool = true,
        _ heights: [Int],
        _ dumpTo: inout [[Int]]
    ) {
        var heightBudget = heightBudget
        var highest = highest

        // Bump to visible towers count and check if we exceeded maximum height
        if highest < height {
            highest = height
            heightBudget -= 1

            if heightBudget < 0 {
                return
            }
        }

        let newH: [Int]
        if ignoreRoot && height == -1 {
            newH = heights
        } else {
            newH = heights + [height]
        }

        if children.count == 0 && heightBudget == 0 {
            dumpTo.append(newH)
        } else {
            for child in children.sorted(by: { $0.height < $1.height }) {
                child._traverse(heightBudget: heightBudget, highest: highest, newH, &dumpTo)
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

    private func _possibleSolutionHeights(at index: Int, set: inout Set<Int>) {
        if height == -1 || index > 0 {
            for child in children {
                child._possibleSolutionHeights(at: height == -1 ? index : index - 1, set: &set)
            }
        } else if index == 0 {
            set.insert(height)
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
}

extension TowerVisibilityNode {
    /// Returns a root visibility node of value -1, with children that represent
    /// all possible permutations of combinations of available heights for the
    /// given cell list.
    ///
    /// Non-solvable permutations (when e.g. a combination leaves a cell that
    /// cannot be filled with any valid value) are stripped away before returning.
    public static func visibilities<C: Collection>(from cells: C) -> TowerVisibilityNode where C.Element == Cell, C.Index == Int {
        var root = TowerVisibilityNode(height: -1)
        _permute(onto: &root, cells: cells)

        root.stripShallower(than: cells.count)

        return root
    }

    private static func _permute<C: Collection>(onto node: inout TowerVisibilityNode, cells: C) where C.Element == Cell, C.Index == Int {
        guard let next = cells.first else {
            return
        }

        switch next {
        case .solved(let height):
            var newNode = TowerVisibilityNode(height: height)

            if cells.count > 1 {
                let rem = _strippingHeight(height, from: cells[1...])
                _permute(onto: &newNode, cells: rem)
            }

            node.addChild(node: newNode)

        case .hint(let hints):
            for height in hints {
                var newNode = TowerVisibilityNode(height: height)

                if cells.count > 1 {
                    let rem = _strippingHeight(height, from: cells[1...])
                    _permute(onto: &newNode, cells: rem)
                }

                node.addChild(node: newNode)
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
                if h != height {
                    return cell
                }

                return .empty
            }
        }
    }
}
