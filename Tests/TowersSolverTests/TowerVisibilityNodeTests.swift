import Testing

@testable import TowersSolver

struct TowerVisibilityNodeTests {
    @Test
    func visibilitiesFromCells_fullHints() {
        let cells: [Cell] = [
            .hint([1, 2, 3]),
            .hint([1, 2, 3]),
            .hint([1, 2, 3]),
        ]

        let result = TowerVisibilityNode.visibilities(from: cells)

        let expected: TowerVisibilityNode =
            .make {
                $0.append(heights: [1, 2, 3])
                $0.append(heights: [1, 3, 2])
                $0.append(heights: [2, 1, 3])
                $0.append(heights: [2, 3, 1])
                $0.append(heights: [3, 1, 2])
                $0.append(heights: [3, 2, 1])
            }

        assertEqual(result, expected)
    }

    @Test
    func visibilitiesFromCells_partialHints() {
        let cells: [Cell] = [
            .hint([1, 2, 3]),
            .hint([1, 2]),
            .hint([1, 2, 3]),
        ]

        let result = TowerVisibilityNode.visibilities(from: cells)

        let expected: TowerVisibilityNode =
            .make {
                $0.append(heights: [1, 2, 3])
                $0.append(heights: [2, 1, 3])
                $0.append(heights: [3, 1, 2])
                $0.append(heights: [3, 2, 1])
            }

        assertEqual(result, expected)
    }

    @Test
    func visibilitiesFromCells_partialHints_singleOptionPath() {
        let cells: [Cell] = [
            .hint([1, 2, 3]),
            .hint([2]),
            .hint([1, 2, 3]),
        ]

        let result = TowerVisibilityNode.visibilities(from: cells)

        let expected: TowerVisibilityNode =
            .make {
                $0.append(heights: [1, 2, 3])
                $0.append(heights: [3, 2, 1])
            }

        assertEqual(result, expected)
    }

    @Test
    func removeHeightAtIndex() {
        var sut: TowerVisibilityNode =
            .make {
                $0.append(heights: [1, 2, 3])
                $0.append(heights: [1, 3, 2])
                $0.append(heights: [2, 1, 3])
                $0.append(heights: [2, 3, 1])
                $0.append(heights: [3, 1, 2])
                $0.append(heights: [3, 2, 1])
            }
        let expected: TowerVisibilityNode =
            .make {
                $0.append(heights: [1, 3, 2])
                $0.append(heights: [2, 1, 3])
                $0.append(heights: [2, 3, 1])
                $0.append(heights: [3, 1, 2])
            }

        sut.removeHeight(2, atIndex: 1)

        assertEqual(sut, expected)
    }

    @Test
    func removeHeightAtIndex_singlePath() {
        var sut: TowerVisibilityNode =
            .make {
                $0.append(heights: [1, 2, 3])
                $0.append(heights: [3, 2, 1])
            }
        let expected: TowerVisibilityNode =
            .make {
                $0.append(heights: [1])
                $0.append(heights: [3])
            }

        sut.removeHeight(2, atIndex: 1)

        assertEqual(sut, expected)
    }

    @Test
    func removeHeightAtIndex_leavingSinglePath() {
        var sut: TowerVisibilityNode =
            .make {
                $0.append(heights: [1, 2, 3])
                $0.append(heights: [1, 3, 2])
                $0.append(heights: [3, 2, 1])
            }
        let expected: TowerVisibilityNode =
            .make {
                $0.append(heights: [1])
                $0.append(heights: [1, 3, 2])
                $0.append(heights: [3])
            }

        sut.removeHeight(2, atIndex: 1)

        assertEqual(sut, expected)
    }

    @Test
    func removeHeightAtIndex_nonExistingHint() {
        var sut: TowerVisibilityNode =
            .make {
                $0.append(heights: [1, 2, 3])
                $0.append(heights: [1, 3, 2])
                $0.append(heights: [3, 2, 1])
            }
        let expected: TowerVisibilityNode =
            .make {
                $0.append(heights: [1, 2, 3])
                $0.append(heights: [1, 3, 2])
                $0.append(heights: [3, 2, 1])
            }

        sut.removeHeight(4, atIndex: 1)

        assertEqual(sut, expected)
    }

    @Test
    func removeHeightAtIndex_firstDepth() {
        var sut: TowerVisibilityNode =
            .make {
                $0.append(heights: [1, 2, 3])
                $0.append(heights: [1, 3, 2])
                $0.append(heights: [3, 2, 1])
            }
        let expected: TowerVisibilityNode =
            .make {
                $0.append(heights: [3, 2, 1])
            }

        sut.removeHeight(1, atIndex: 0)

        assertEqual(sut, expected)
    }

    @Test
    func removeHeightAtIndex_lastDepth() {
        var sut: TowerVisibilityNode =
            .make {
                $0.append(heights: [1, 2, 3])
                $0.append(heights: [1, 3, 2])
                $0.append(heights: [3, 2, 1])
            }
        let expected: TowerVisibilityNode =
            .make {
                $0.append(heights: [1, 2])
                $0.append(heights: [1, 3, 2])
                $0.append(heights: [3, 2, 1])
            }

        sut.removeHeight(3, atIndex: 2)

        assertEqual(sut, expected)
    }

    @Test
    func setHeightAtIndex() {
        var sut: TowerVisibilityNode =
            .make {
                $0.append(heights: [1, 2, 3])
                $0.append(heights: [1, 3, 2])
                $0.append(heights: [2, 1, 3])
                $0.append(heights: [2, 3, 1])
                $0.append(heights: [3, 1, 2])
                $0.append(heights: [3, 2, 1])
            }
        let expected: TowerVisibilityNode =
            .make {
                $0.append(heights: [1, 2, 3])
                $0.append(heights: [3, 2, 1])
            }

        sut.setHeight(2, atIndex: 1)

        assertEqual(sut, expected)
    }
}

// MARK: - Test internals

private func assertEqual(
    _ actual: TowerVisibilityNode,
    _ expected: TowerVisibilityNode,
    sourceLocation: SourceLocation = #_sourceLocation
) {
    let actual = actual.sorted()
    let expected = expected.sorted()

    if actual != expected {
        Issue.record(
            """
            actual != expected:
            \(actual.debugDescription) !=
            \(expected.debugDescription)
            """,
            sourceLocation: sourceLocation
        )
    }
}

private func makeSut(heights: [Set<Int>]) -> TowerVisibilityNode {
    let cells = heights.map(Cell.fromHeights(_:))

    return TowerVisibilityNode.visibilities(from: cells)
}

private extension TowerVisibilityNode {
    mutating func sort() {
        for i in 0..<children.count {
            children[i].sort()
        }

        children.sort(by: {
            $0.height < $1.height
        })
    }

    func sorted() -> Self {
        var copy = self
        copy.sort()
        return copy
    }

    func scope(_ closure: (inout Self) -> Void) -> Self {
        var copy = self
        closure(&copy)
        return copy
    }

    mutating func append(_ node: Self) {
        addChild(node: node)
    }

    mutating func append(_ height: Int) {
        addChild(node: TowerVisibilityNode(height: height))
    }

    mutating func append(_ height: Int, _ modifier: (inout Self) -> Void) {
        var node = TowerVisibilityNode(height: height)
        modifier(&node)
        addChild(node: node)
    }

    mutating func append<C: Collection>(heights: C) where C.Element == Int, C.Index == Int {
        guard let nextHeight = heights.first else {
            return
        }

        let remaining = heights.dropFirst()

        for i in 0..<children.count {
            if children[i].height == nextHeight {
                if !remaining.isEmpty {
                    children[i].append(heights: remaining)
                }
                return
            }
        }

        var newChild = TowerVisibilityNode(height: nextHeight)
        if !remaining.isEmpty {
            newChild.append(heights: remaining)
        }
        addChild(node: newChild)
    }

    func appending(_ node: Self) -> Self {
        var copy = self
        copy.append(node)
        return copy
    }

    func appending(_ height: Int) -> Self {
        var copy = self
        copy.append(height)
        return copy
    }

    static func make(hints: [Set<Int>]) -> Self {
        let cells = hints.map(Cell.fromHeights(_:))

        return .visibilities(from: cells)
    }

    static func make(_ closure: (inout TowerVisibilityNode) -> Void) -> TowerVisibilityNode {
        TowerVisibilityNode.root.scope(closure)
    }
}
