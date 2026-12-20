import Testing

@testable import SignpostSolver

struct GridGraphTests {
    typealias Node = GridGraph.Node
    typealias Edge = GridGraph.Edge

    @Test
    func fromGrid_connectionMode_tilesInPathOfArrow() throws {
        // Game available at: https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/signpost.html#3x3:1deecaaag9a
        let gen = SignpostGridGenerator(rows: 3, columns: 3)
        try gen.loadFromGameID("1deecaaag9a")
        let grid = gen.grid

        let graph = GridGraph.fromGrid(grid, connectionMode: .tilesInPathOfArrow)

        #expect(graph.nodes.sorted() == [
            _node(0, 0), _node(1, 0), _node(2, 0),
            _node(0, 1), _node(1, 1), _node(2, 1),
            _node(0, 2), _node(1, 2), _node(2, 2),
        ])
        #expect(graph.edges.sorted() == [
            // Row 0
            _edge(0, 0, 1, 1),                      // 1st cell
            _edge(1, 0, 1, 1), _edge(1, 0, 1, 2),   // 2nd cell
            _edge(2, 0, 2, 1), _edge(2, 0, 2, 2),   // 3rd cell

            // Row 1
            _edge(0, 1, 1, 1), _edge(0, 1, 2, 1),   // 4th cell
            _edge(1, 1, 1, 0),                      // 5th cell
            _edge(2, 1, 2, 0),                      // 6th cell

            // Row 2
            _edge(0, 2, 0, 1),                      // 7th cell
            _edge(1, 2, 0, 2),                      // 8th cell
        ])
    }

    @Test
    func fromGrid_connectionMode_noConnections() throws {
        // Game available at: https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/signpost.html#3x3:1deecaaag9a
        let gen = SignpostGridGenerator(rows: 3, columns: 3)
        try gen.loadFromGameID("1deecaaag9a")
        let grid = gen.grid

        let graph = GridGraph.fromGrid(grid, connectionMode: .noConnections)

        #expect(graph.nodes.sorted() == [
            _node(0, 0), _node(1, 0), _node(2, 0),
            _node(0, 1), _node(1, 1), _node(2, 1),
            _node(0, 2), _node(1, 2), _node(2, 2),
        ])
        #expect(graph.edges == [])
    }

    @Test
    func fromGrid_connectionMode_connectedToProperty() throws {
        // Game available at: https://www.chiark.greenend.org.uk/~sgtatham/puzzles/js/signpost.html#3x3:1deecaaag9a
        let gen = SignpostGridGenerator(rows: 3, columns: 3)
        try gen.loadFromGameID("1deecaaag9a")

        gen.grid.connectTiles(start: .init(column: 1, row: 0), end: .init(column: 1, row: 1))
        gen.grid.connectTiles(start: .init(column: 0, row: 2), end: .init(column: 0, row: 1))

        let graph = GridGraph.fromGrid(gen.grid, connectionMode: .connectedToProperty)

        #expect(graph.nodes.sorted() == [
            _node(0, 0), _node(1, 0), _node(2, 0),
            _node(0, 1), _node(1, 1), _node(2, 1),
            _node(0, 2), _node(1, 2), _node(2, 2),
        ])
        #expect(graph.edges.sorted() == [
            _edge(1, 0, 1, 1), // 2nd cell
            _edge(0, 2, 0, 1), // 7th cell
        ])
    }

    private func _node(_ column: Int, _ row: Int) -> Node {
        Node(column: column, row: row)
    }

    private func _edge(_ start: Node, _ end: Node) -> Edge {
        Edge(start: start, end: end)
    }

    private func _edge(_ c0: Int, _ r0: Int, _ c1: Int, _ r1: Int) -> Edge {
        Edge(start: _node(c0, r0), end: _node(c1, r1))
    }
}
