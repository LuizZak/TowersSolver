import Testing

@testable import Commons

struct Collection_ExtTests {
    @Test
    func indexRanges() {
        let sut = [
            0, 1, -5, 6, 0, -1, -2, 10, 15, 7
        ]

        #expect(sut.indexRanges(where: { $0 >= 0 }) == [
            (0..<2),
            (3..<5),
            (7..<10),
        ])
    }

    @Test
    func indexRanges_emptyRange() {
        let sut = [
            -1, -2, -3, -5, -1, -10
        ]

        #expect(sut.indexRanges(where: { $0 >= 0 }) == [])
    }

    @Test
    func indexRanges_fullList() {
        let sut = [
            1, 2, 3, 5, 1, 10
        ]

        #expect(sut.indexRanges(where: { $0 >= 0 }) == [
            (0..<6)
        ])
    }

    @Test
    func nextIndexRange() {
        let sut = [
            0, 1, -5, 6, 0, -1, -2, 10, 15, 7
        ]

        #expect(sut.nextIndexRange(where: { $0 >= 0 }) == (0..<2))
        #expect(sut.nextIndexRange(fromIndex: 2, where: { $0 >= 0 }) == (3..<5))
        #expect(sut.nextIndexRange(fromIndex: 8, where: { $0 >= 0 }) == (8..<10))
        #expect(sut.nextIndexRange(where: { $0 >= 100 }) == nil)
    }

    @Test
    func indicesSurrounding() {
        let sut = [
            0, 1, -5, 6, 0, -1, -2, 10, 15, 7
        ]

        #expect(sut.indicesSurrounding(index: 1, where: { $0 >= 0 }) == (0..<2))
        #expect(sut.indicesSurrounding(index: 2, where: { $0 >= 0 }) == nil)
        #expect(sut.indicesSurrounding(index: 3, where: { $0 >= 0 }) == (3..<5))
        #expect(sut.indicesSurrounding(index: 4, where: { $0 >= 0 }) == (3..<5))
        #expect(sut.indicesSurrounding(index: 5, where: { $0 >= 0 }) == nil)
        #expect(sut.indicesSurrounding(index: 6, where: { $0 >= 0 }) == nil)
        #expect(sut.indicesSurrounding(index: 7, where: { $0 >= 0 }) == (7..<10))
    }
}
