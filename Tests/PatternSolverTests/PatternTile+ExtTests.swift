import Testing

@testable import PatternSolver

struct PatternTile_ExtTests {
    @Test
    func darkTileRuns() {
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][O][ ][ ][O][ ][O][O][▋][ ][O][O][ ][O]
        let sut = tiles(
            .undecided,
            .dark,
            .undecided,
            .undecided,
            .dark,
            .undecided,
            .dark,
            .dark,
            .light,
            .undecided,
            .dark,
            .dark,
            .undecided,
            .dark
        )

        #expect(sut.darkTileRuns() == [
            (1..<2),
            (4..<5),
            (6..<8),
            (10..<12),
            (13..<14),
        ])
    }

    @Test
    func availableSpaceRuns() {
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][O][ ][ ][O][▋][O][O][▋][ ][O][O][ ][O]
        let sut = tiles(
            .undecided,
            .dark,
            .undecided,
            .undecided,
            .dark,
            .light,
            .dark,
            .dark,
            .light,
            .undecided,
            .dark,
            .dark,
            .undecided,
            .dark
        )

        #expect(sut.availableSpaceRuns() == [
            (0..<5),
            (6..<8),
            (9..<14),
        ])
    }

    @Test
    func nextAvailableSpace() {
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][O][ ][ ][O][ ][O][O][▋][ ][O][O][ ][ ]
        let sut = tiles(
            .undecided,
            .dark,
            .undecided,
            .undecided,
            .dark,
            .undecided,
            .dark,
            .dark,
            .light,
            .undecided,
            .dark,
            .dark,
            .undecided,
            .undecided
        )

        #expect(
            sut.nextAvailableSpace(fromIndex: 0) ==
            0..<8
        )
        #expect(
            sut.nextAvailableSpace(fromIndex: 1) ==
            1..<8
        )
        #expect(
            sut.nextAvailableSpace(fromIndex: 7) ==
            7..<8
        )
        #expect(
            sut.nextAvailableSpace(fromIndex: 8) ==
            9..<14
        )
        #expect(
            sut.nextAvailableSpace(fromIndex: 9) ==
            9..<14
        )
        #expect(
            sut.nextAvailableSpace(fromIndex: 10) ==
            10..<14
        )
    }

    @Test
    func availableSpaceSurrounding() {
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][O][ ][ ][O][ ][O][O][▋][ ][O][O][ ][ ]
        let sut = tiles(
            .undecided,
            .dark,
            .undecided,
            .undecided,
            .dark,
            .undecided,
            .dark,
            .dark,
            .light,
            .undecided,
            .dark,
            .dark,
            .undecided,
            .undecided
        )

        #expect(
            sut.availableSpaceSurrounding(index: 0) ==
            0..<8
        )
        #expect(
            sut.availableSpaceSurrounding(index: 1) ==
            0..<8
        )
        #expect(
            sut.availableSpaceSurrounding(index: 7) ==
            0..<8
        )
        #expect(sut.availableSpaceSurrounding(index: 8) == nil)
        #expect(
            sut.availableSpaceSurrounding(index: 9) ==
            9..<14
        )
        #expect(
            sut.availableSpaceSurrounding(index: 10) ==
            9..<14
        )
    }

    @Test
    func leftmostEnclosedDarkTileRuns_emptyTileSet() {
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][ ][ ][ ]
        let sut = tiles(
            .undecided,
            .undecided,
            .undecided,
            .undecided
        )

        let result = sut.leftmostEnclosedDarkTileRuns()

        #expect(result == [])
    }

    @Test
    func leftmostEnclosedDarkTileRuns_stopOnUnboundedRuns() {
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [O][O][▋][O][O][O][▋][O][O][ ]
        let sut = tiles(
            .dark,
            .dark,
            .light,
            .dark,
            .dark,
            .dark,
            .light,
            .dark,
            .dark,
            .undecided
        )

        let result = sut.leftmostEnclosedDarkTileRuns()

        #expect(result == [
            (0..<2),
            (3..<6),
        ])
    }

    @Test
    func leftmostEnclosedDarkTileRuns_stopOnFirstUndecidedTile() {
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [O][O][▋][ ][▋][O][O][O][▋][O][O][ ]
        let sut = tiles(
            .dark,
            .dark,
            .light,
            .undecided,
            .light,
            .dark,
            .dark,
            .dark,
            .light,
            .dark,
            .dark,
            .undecided
        )

        let result = sut.leftmostEnclosedDarkTileRuns()

        #expect(result == [
            (0..<2),
        ])
    }

    @Test
    func leftmostEnclosedDarkTileRuns_stopOnFirstRunTrailingAnUndecidedTile() {
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][O][O][▋][O][O][O][▋][O][O][ ]
        let sut = tiles(
            .undecided,
            .dark,
            .dark,
            .light,
            .dark,
            .dark,
            .dark,
            .light,
            .dark,
            .dark,
            .undecided
        )

        let result = sut.leftmostEnclosedDarkTileRuns()

        #expect(result == [])
    }

    // MARK: - Test utils

    private func tiles(_ states: PatternTile.State...) -> [PatternTile] {
        states.map {
            .init(state: $0)
        }
    }
}
