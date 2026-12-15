import Testing

@testable import Geometry

struct Vector2Tests {
    @Test
    func lessThan() {
        let vec1 = Vector2<Int>(x: 0, y: 0)
        let vec2 = Vector2<Int>(x: 1, y: 1)

        #expect(vec1 < vec2)
    }
}
