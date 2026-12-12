import XCTest

@testable import Geometry

class Vector2Tests: XCTestCase {
    func testLessThan() {
        let vec1 = Vector2<Int>(x: 0, y: 0)
        let vec2 = Vector2<Int>(x: 1, y: 1)

        XCTAssertTrue(vec1 < vec2)
    }
}
