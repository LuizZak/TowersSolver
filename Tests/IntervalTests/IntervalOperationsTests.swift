import Interval
import Testing

struct IntervalOperationsTests {
    // MARK: - Range extensions

    @Test
    func union_range() {
        #expect(
            (-1..<(0 + 1)).union((0..<(1 + 1))) == (-1..<(1 + 1))
        )

        #expect(
            (-2..<(-1 + 1)).union((1..<(2 + 1))) == (-2..<(2 + 1))
        )
    }

    @Test
    func compactIntervals_range() {
        let intervals: [Range<Int>] = [
            (-7..<(-2 + 1)),
            (-5..<(-1 + 1)),
            (1..<(9 + 1)),
            (2..<(3 + 1)),
            (4..<(5 + 1)),
            (3..<(4 + 1)),
            (10..<(13 + 1)),
            (13..<(14 + 1)),
        ]

        #expect(
            intervals.compactIntervals() ==
            [
                (-7..<(-1 + 1)),
                (1..<(9 + 1)),
                (10..<(14 + 1)),
            ]
        )
    }

    @Test
    func compactIntervalsSingleInterval_range() {
        #expect(
            [(1..<(2 + 1))].compactIntervals() ==  [(1..<(2 + 1))]
        )
    }

    @Test
    func compactIntervalsTwoNonOverlappingIntervals_range() {
        #expect(
            [(4..<(5 + 1)), (1..<(2 + 1))].compactIntervals() ==
            [(1..<(2 + 1)), (4..<(5 + 1))]
        )
    }

    // MARK: - ClosedRange extensions

    @Test
    func union_closedRange() {
        #expect(
            (-1...0).union((0...1)) == (-1...1)
        )

        #expect(
            (-2...(-1)).union((1...2)) == (-2...2)
        )
    }

    @Test
    func compactIntervals_closedRange() {
        let intervals: [ClosedRange<Int>] = [
            (-7...(-1)),
            (-5...(-1)),
            (1...9),
            (2...4),
            (3...5),
            (4...6),
            (10...14),
            (13...15),
        ]

        #expect(
            intervals.compactIntervals() ==
            [
                (-7...(-1)),
                (1...9),
                (10...15),
            ]
        )
    }

    @Test
    func compactIntervalsSingleInterval_closedRange() {
        #expect(
            [(1...2)].compactIntervals() == [(1...2)]
        )
    }

    @Test
    func compactIntervalsTwoNonOverlappingIntervals_closedRange() {
        #expect(
            [(4...5), (1...2)].compactIntervals() == [(1...2), (4...5)]
        )
    }
}
