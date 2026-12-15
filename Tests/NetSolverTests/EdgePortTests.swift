import NetSolver
import Testing

struct EdgePortTests {
    @Test
    func opposite() {
        #expect(EdgePort.top.opposite == .bottom)
        #expect(EdgePort.left.opposite == .right)
        #expect(EdgePort.bottom.opposite == .top)
        #expect(EdgePort.right.opposite == .left)
    }

    @Test
    func leftRotated() {
        #expect(EdgePort.top.leftRotated == .left)
        #expect(EdgePort.right.leftRotated == .top)
        #expect(EdgePort.bottom.leftRotated == .right)
        #expect(EdgePort.left.leftRotated == .bottom)
    }

    @Test
    func rightRotated() {
        #expect(EdgePort.top.rightRotated == .right)
        #expect(EdgePort.right.rightRotated == .bottom)
        #expect(EdgePort.bottom.rightRotated == .left)
        #expect(EdgePort.left.rightRotated == .top)
    }

    @Test
    func asEdgePort() {
        #expect(Tile.Orientation.north.asEdgePort == .top)
        #expect(Tile.Orientation.east.asEdgePort == .right)
        #expect(Tile.Orientation.south.asEdgePort == .bottom)
        #expect(Tile.Orientation.west.asEdgePort == .left)
    }

    @Test
    func asOrientation() {
        #expect(EdgePort.top.asOrientation == .north)
        #expect(EdgePort.right.asOrientation == .east)
        #expect(EdgePort.bottom.asOrientation == .south)
        #expect(EdgePort.left.asOrientation == .west)
    }
}
