import Testing

@testable import PatternSolver

struct TileFitterTests {
    @Test
    func tileListTooSmallForHints_isValid_isFalse() {
        let sut = makeSut(hint: [1, 2, 3], tiles: tiles(.undecided))

        #expect(!sut.isValid)
    }

    @Test
    func potentialRunIndices() {
        // Runs:
        // [O][O]
        // [O][O][O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][ ][ ][ ][ ][ ][ ][ ][ ][▋][ ][ ] (12 total)
        let sut = makeSut(hint: [2, 3], tiles: tiles(
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .light,
            .undecided,
            .undecided
        ))

        #expect(sut.potentialRunIndices(forTileAt: 0) == [0])
        #expect(sut.potentialRunIndices(forTileAt: 3) == [0, 1])
        #expect(sut.potentialRunIndices(forTileAt: 8) == [1])
        #expect(sut.potentialRunIndices(forTileAt: 10) == [])
        #expect(sut.potentialRunIndices(forTileAt: 11) == [])
    }

    @Test
    func potentialRunLengths() {
        // Runs:
        // [O][O]
        // [O][O]
        // [O][O][O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][ ][ ][ ][ ][ ][ ][ ][ ][ ][ ][ ][ ][▋][ ][ ] (15 total)
        let sut = makeSut(hint: [2, 2, 3], tiles: tiles(
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .light,
            .undecided,
            .undecided
        ))

        #expect(sut.potentialRunLengths(forTileAt: 0) == [2])
        #expect(sut.potentialRunLengths(forTileAt: 4) == [2])
        #expect(sut.potentialRunLengths(forTileAt: 7) == [2, 3])
        #expect(sut.potentialRunLengths(forTileAt: 11) == [3])
        #expect(sut.potentialRunLengths(forTileAt: 13) == [])
        #expect(sut.potentialRunLengths(forTileAt: 14) == [])
    }

    @Test
    func guaranteedDarkTilesSurrounding_runPrecedingSeparator() {
        // Runs:
        // [O][O][O][O] (4)
        // [O][O] (2)
        // [O][O][O][O][O][O][O] (7)
        // [O][O][O] (3)
        // [O][O][O] (3)
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][ ][ ][ ][ ] x [ ][ ][ ][ ][ ] x [ ][ ][ ][ ][ ] x [ ][ ][ ][ ][ ] x [ ][ ][ ][ ][ ] x [ ][ ][ ][O][O] x [▋][ ][ ][ ][ ] (35 total)
        let sut = makeSut(hint: [4, 2, 7, 3, 3], tiles: tiles(
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            //
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            //
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            //
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            //
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            //
            .undecided,
            .undecided,
            .undecided,
            .dark,
            .dark,
            //
            .light,
            .undecided,
            .undecided,
            .undecided,
            .undecided
        ))

        #expect(
            sut.guaranteedDarkTilesSurrounding(tileAtIndex: 29) ==
            [27, 28, 29]
        )
        #expect(
            sut.guaranteedDarkTilesSurrounding(tileAtIndex: 28) ==
            [27, 28, 29]
        )
        #expect(
            sut.guaranteedDarkTilesSurrounding(tileAtIndex: 26) ==
            []
        )
    }

    @Test
    func guaranteedDarkTilesSurrounding_runSucceedingSeparator() {
        // Runs:
        // [O][O][O] (3)
        // [O][O][O] (3)
        // [O][O][O][O][O][O][O] (7)
        // [O][O] (2)
        // [O][O][O][O] (4)
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][ ][ ][ ][▋] x [O][O][ ][ ][ ] x [ ][ ][ ][ ][ ] x [ ][ ][ ][ ][ ] x [ ][ ][ ][ ][ ] x [ ][ ][ ][ ][ ] x [ ][ ][ ][ ][ ] (35 total)
        let sut = makeSut(hint: [3, 3, 7, 2, 4], tiles: tiles(
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .light,
            //
            .dark,
            .dark,
            .undecided,
            .undecided,
            .undecided,
            //
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            //
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            //
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            //
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            //
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided
        ))

        #expect(
            sut.guaranteedDarkTilesSurrounding(tileAtIndex: 5) ==
            [5, 6, 7]
        )
        #expect(
            sut.guaranteedDarkTilesSurrounding(tileAtIndex: 6) ==
            [5, 6, 7]
        )
        #expect(
            sut.guaranteedDarkTilesSurrounding(tileAtIndex: 7) ==
            []
        )
    }

    // MARK: - fitRunsEarliest

    @Test
    func fitRunsEarliest_fullFill_emptyTiles_singleHint() {
        // Runs:
        // [O][O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][ ]
        //
        // Expected result:
        // [O][O]
        let sut = makeSut(hint: [2], tiles: tiles(
            .undecided,
            .undecided
        ))

        let result = sut.fitRunsEarliest()

        #expect(result == [
            (0..<(1 + 1)),
        ])
    }

    @Test
    func fitRunsEarliest_partialFill_emptyTiles_singleHint() {
        // Runs:
        // [O][O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][ ][ ]
        //
        // Expected result:
        // [O][O][ ]
        let sut = makeSut(hint: [2], tiles: tiles(
            .undecided,
            .undecided,
            .undecided
        ))

        let result = sut.fitRunsEarliest()

        #expect(result == [
            (0..<(1 + 1)),
        ])
    }

    @Test
    func fitRunsEarliest_partialFill_existingRun() {
        // Runs:
        // [O][O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [O][O][▋]
        //
        // Expected result:
        // [O][O][ ]
        let sut = makeSut(hint: [2], tiles: tiles(
            .dark,
            .dark,
            .light
        ))

        let result = sut.fitRunsEarliest()

        #expect(result == [
            (0..<(1 + 1)),
        ])
    }

    @Test
    func fitRunsEarliest_partialFill_lastHintFilled_singleHint() {
        // Runs:
        // [O][O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][ ][ ][ ][O]
        //
        // Expected result:
        // [ ][ ][ ][O][O]
        let sut = makeSut(hint: [2], tiles: tiles(
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .dark
        ))

        let result = sut.fitRunsEarliest()

        #expect(result == [
            (3..<(4 + 1)),
        ])
    }

    @Test
    func fitRunsEarliest_trailingRuns() {
        // Runs:
        // [O][O]
        // [O][O][O][O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][O][ ][ ][ ][O][O][ ][ ]
        //
        // Expected result:
        // [O][O][ ][O][O][O][O][ ][ ]
        let sut = makeSut(hint: [2, 4], tiles: tiles(
            .undecided,
            .dark,
            .undecided,
            .undecided,
            .undecided,
            .dark,
            .dark,
            .undecided,
            .undecided
        ))

        let result = sut.fitRunsEarliest()

        #expect(result == [
            (0..<(1 + 1)),
            (3..<(6 + 1)),
        ])
    }

    @Test
    func fitRunsEarliest_prefilledTiles() {
        // Runs:
        // [O][O][O]
        // [O][O][O][O]
        // [O][O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][O][ ][ ][ ][O][ ][O][O][▋][ ][ ][O][ ][ ][ ]
        //
        // Expected result:
        // [O][O][O][ ][ ][O][O][O][O][▋][ ][O][O][ ][ ][ ]
        let sut = makeSut(hint: [3, 4, 2], tiles: tiles(
            .undecided,
            .dark,
            .undecided,
            .undecided,
            .undecided,
            .dark,
            .undecided,
            .dark,
            .dark,
            .light,
            .undecided,
            .undecided,
            .dark,
            .undecided,
            .undecided,
            .undecided
        ))

        let result = sut.fitRunsEarliest()

        #expect(result == [
            (0..<(2 + 1)),
            (5..<(8 + 1)),
            (11..<(12 + 1)),
        ])
    }

    @Test
    func fitRunsEarliest_singleTileFits() {
        // Runs:
        // [O][O][O][O]
        // [O]
        // [O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [O][O][O][O][ ][ ][ ][O][▋][▋]
        //
        // Expected result:
        // [O][O][O][O][ ][O][ ][O][▋][▋]
        let sut = makeSut(hint: [4, 1, 1], tiles: tiles(
            .dark,
            .dark,
            .dark,
            .dark,
            .undecided,
            .undecided,
            .undecided,
            .dark,
            .light,
            .light
        ))

        let result = sut.fitRunsEarliest()

        #expect(result == [
            (0..<(3 + 1)),
            (5..<(5 + 1)),
            (7..<(7 + 1)),
        ])
    }

    @Test
    func fitRunsEarliest_undecidedSpaceFit() {
        // Runs:
        // [O]
        // [O][O][O][O]
        // [O]
        // [O][O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [O][ ][ ][ ][▋][O][O][O][O][O][▋][ ][▋][O][O]
        //
        // Expected result:
        // [O][ ][ ][ ][▋][O][O][O][O][O][▋][O][▋][O][O]
        let sut = makeSut(hint: [1, 5, 1, 2], tiles: tiles(
            .dark,
            .undecided,
            .undecided,
            .undecided,
            .light,
            .dark,
            .dark,
            .dark,
            .dark,
            .dark,
            .light,
            .undecided,
            .light,
            .dark,
            .dark
        ))

        let result = sut.fitRunsEarliest()

        #expect(result == [
            (0..<(0 + 1)),
            (5..<(9 + 1)),
            (11..<(11 + 1)),
            (13..<(14 + 1)),
        ])
    }

    @Test
    func fitRunsEarliest_rejectZeroRunHint() {
        // Runs:
        // [] (0-length)
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][ ]
        //
        // Expected result:
        // nil
        let sut = makeSut(hint: [0], tiles: tiles(
            .undecided,
            .undecided
        ))

        let result = sut.fitRunsEarliest()

        #expect(result == nil)
    }

    @Test
    func fitRunsEarliest_rejectRunsExceedingExistingTiles() {
        // Runs:
        // [O][O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][O][O][O][ ]
        //
        // Expected result:
        // nil
        let sut = makeSut(hint: [2], tiles: tiles(
            .undecided,
            .dark,
            .dark,
            .dark,
            .undecided
        ))

        let result = sut.fitRunsEarliest()

        #expect(result == nil)
    }

    @Test
    func fitRunsEarliest_rejectExcessivelyLongRun() {
        // Runs:
        // [O][O][O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][ ]
        //
        // Expected result:
        // nil
        let sut = makeSut(hint: [3], tiles: tiles(
            .undecided,
            .undecided
        ))

        let result = sut.fitRunsEarliest()

        #expect(result == nil)
    }

    // MARK: - fitRunsLatest

    @Test
    func fitRunsLatest_fullFill_emptyTiles_singleHint() {
        // Runs:
        // [O][O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][ ]
        //
        // Expected result:
        // nil
        let sut = makeSut(hint: [2], tiles: tiles(
            .undecided,
            .undecided
        ))

        let result = sut.fitRunsLatest()

        #expect(result == [
            (0..<(1 + 1)),
        ])
    }

    @Test
    func fitRunsLatest_partialFill_emptyTiles_singleHint() {
        // Runs:
        // [O][O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][ ][ ]
        //
        // Expected result:
        // nil
        let sut = makeSut(hint: [2], tiles: tiles(
            .undecided,
            .undecided,
            .undecided
        ))

        let result = sut.fitRunsLatest()

        #expect(result == [
            (1..<(2 + 1)),
        ])
    }

    @Test
    func fitRunsLatest_partialFill_existingRun() {
        // Runs:
        // [O][O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [O][O][▋]
        //
        // Expected result:
        // [O][O][ ]
        let sut = makeSut(hint: [2], tiles: tiles(
            .dark,
            .dark,
            .light
        ))

        let result = sut.fitRunsLatest()

        #expect(result == [
            (0..<(1 + 1)),
        ])
    }

    @Test
    func fitRunsLatest_prefilledTiles() {
        // Runs:
        // [O][O][O]
        // [O][O][O][O]
        // [O][O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][O][ ][ ][ ][O][ ][O][O][▋][ ][ ][O][ ][ ][ ]
        //
        // Expected result:
        // [ ][O][O][O][ ][O][O][O][O][▋][ ][ ][O][O][ ][ ]
        let sut = makeSut(hint: [3, 4, 2], tiles: tiles(
            .undecided,
            .dark,
            .undecided,
            .undecided,
            .undecided,
            .dark,
            .undecided,
            .dark,
            .dark,
            .light,
            .undecided,
            .undecided,
            .dark,
            .undecided,
            .undecided,
            .undecided
        ))

        let result = sut.fitRunsLatest()

        #expect(result == [
            (1..<(3 + 1)),
            (5..<(8 + 1)),
            (12..<(13 + 1)),
        ])
    }

    @Test
    func fitRunsLatest_singleTileFits() {
        // Runs:
        // [O][O][O][O]
        // [O]
        // [O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [O][O][O][O][ ][ ][ ][O][▋][▋]
        //
        // Expected result:
        // [O][O][O][O][ ][O][ ][O][▋][▋]
        let sut = makeSut(hint: [4, 1, 1], tiles: tiles(
            .dark,
            .dark,
            .dark,
            .dark,
            .undecided,
            .undecided,
            .undecided,
            .dark,
            .light,
            .light
        ))

        let result = sut.fitRunsLatest()

        #expect(result == [
            (0..<(3 + 1)),
            (5..<(5 + 1)),
            (7..<(7 + 1)),
        ])
    }

    @Test
    func fitRunsLatest_undecidedSpaceFit() {
        // Runs:
        // [O]
        // [O][O][O][O]
        // [O]
        // [O][O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [O][ ][ ][ ][▋][O][O][O][O][O][▋][ ][▋][O][O]
        //
        // Expected result:
        // [O][ ][ ][ ][▋][O][O][O][O][O][▋][O][▋][O][O]
        let sut = makeSut(hint: [1, 5, 1, 2], tiles: tiles(
            .dark,
            .undecided,
            .undecided,
            .undecided,
            .light,
            .dark,
            .dark,
            .dark,
            .dark,
            .dark,
            .light,
            .undecided,
            .light,
            .dark,
            .dark
        ))

        let result = sut.fitRunsLatest()

        #expect(result == [
            (0..<(0 + 1)),
            (5..<(9 + 1)),
            (11..<(11 + 1)),
            (13..<(14 + 1)),
        ])
    }

    @Test
    func fitRunsLatest_finalizeSingleTileRuns() {
        // Runs:
        // [O]
        // [O]
        // [O][O][O][O][O][O][O][O]
        // [O][O][O][O]
        // [O][O][O][O][O]
        // [O][O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [▋][O][▋][O][ ][ ][ ][ ][ ][ ][ ][ ][O][ ][ ][ ][O][ ][ ][ ][ ][ ][ ][ ][ ][ ][ ][ ][ ][ ][ ][▋][▋][ ][ ]
        //
        // Expected result:
        // [▋][O][▋][O][ ][ ][ ][ ][ ][ ][ ][ ][O][O][O][O][O][O][O][O][ ][O][O][O][O][ ][O][O][O][O][O][▋][▋][O][O]
        let sut = makeSut(hint: [1, 1, 8, 4, 5, 2], tiles: tiles(
            .light,
            .dark,
            .light,
            .dark,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .dark,
            .undecided,
            .undecided,
            .undecided,
            .dark,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .undecided,
            .light,
            .light,
            .undecided,
            .undecided
        ))

        let result = sut.fitRunsLatest()

        #expect(result == [
            (1..<(1 + 1)),
            (3..<(3 + 1)),
            (12..<(19 + 1)),
            (21..<(24 + 1)),
            (26..<(30 + 1)),
            (33..<(34 + 1)),
        ])
    }

    @Test
    func fitRunsLatest_rejectZeroRunHint() {
        // Runs:
        // [] (0-length)
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][ ]
        //
        // Expected result:
        // nil
        let sut = makeSut(hint: [0], tiles: tiles(
            .undecided,
            .undecided
        ))

        let result = sut.fitRunsLatest()

        #expect(result == nil)
    }

    @Test
    func fitRunsLatest_rejectRunsExceedingExistingTiles() {
        // Runs:
        // [O][O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][O][O][O][ ]
        //
        // Expected result:
        // nil
        let sut = makeSut(hint: [2], tiles: tiles(
            .undecided,
            .dark,
            .dark,
            .dark,
            .undecided
        ))

        let result = sut.fitRunsLatest()

        #expect(result == nil)
    }

    @Test
    func fitRunsLatest_rejectExcessivelyLongRun() {
        // Runs:
        // [O][O][O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][ ]
        //
        // Expected result:
        // nil
        let sut = makeSut(hint: [3], tiles: tiles(
            .undecided,
            .undecided
        ))

        let result = sut.fitRunsLatest()

        #expect(result == nil)
    }

    @Test
    func fitRunsLatest_rejectUnavoidableOverlappingRuns_emptyTiles() {
        // Runs:
        // [O][O]
        // [O][O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][ ][ ][ ]
        //
        // Expected result:
        // nil
        let sut = makeSut(hint: [2, 2], tiles: tiles(
            .undecided,
            .undecided,
            .undecided,
            .undecided
        ))

        let result = sut.fitRunsLatest()

        #expect(result == nil)
    }

    @Test
    func fitRunsLatest_rejectUnavoidableOverlappingRuns_prefilledTiles() {
        // Runs:
        // [O][O]
        // [O][O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][O][O][ ]
        //
        // Expected result:
        // nil
        let sut = makeSut(hint: [2, 2], tiles: tiles(
            .undecided,
            .dark,
            .dark,
            .undecided
        ))

        let result = sut.fitRunsLatest()

        #expect(result == nil)
    }

    // MARK: -

    @Test
    func earliestDarkTile() {
        // Runs:
        // [O][O][O]
        // [O][O][O][O]
        // [O][O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][O][ ][ ][ ][O][ ][O][O][▋][ ][ ][O][ ][ ][ ]
        let sut = makeSut(hint: [3, 4, 2], tiles: tiles(
            .undecided,
            .dark,
            .undecided,
            .undecided,
            .undecided,
            .dark,
            .undecided,
            .dark,
            .dark,
            .light,
            .undecided,
            .undecided,
            .dark,
            .undecided,
            .undecided,
            .undecided
        ))

        let result = sut.earliestDarkTile()

        #expect(result == 0)
    }

    @Test
    func latestDarkTile() {
        // Runs:
        // [O][O][O]
        // [O][O][O][O]
        // [O][O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [ ][O][ ][ ][ ][O][ ][O][O][▋][ ][ ][O][ ][ ][ ]
        let sut = makeSut(hint: [3, 4, 2], tiles: tiles(
            .undecided,
            .dark,
            .undecided,
            .undecided,
            .undecided,
            .dark,
            .undecided,
            .dark,
            .dark,
            .light,
            .undecided,
            .undecided,
            .dark,
            .undecided,
            .undecided,
            .undecided
        ))

        let result = sut.latestDarkTile()

        #expect(result == 13)
    }

    @Test
    func overlappingIntervals_singleTile() {
        // Runs:
        // [O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [O][ ]
        let sut = makeSut(hint: [1], tiles: tiles(
            .dark,
            .undecided
        ))

        let result = sut.overlappingIntervals()

        #expect(result == [
            (0..<(0 + 1)),
        ])
    }

    @Test
    func overlappingIntervals_undecidedSpaceFit() {
        // Runs:
        // [O]
        // [O][O][O][O]
        // [O]
        // [O][O]
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [O][ ][ ][ ][▋][O][O][O][O][O][▋][ ][▋][O][O]
        //
        // Expected result:
        // [O][ ][ ][ ][▋][O][O][O][O][O][▋][O][▋][O][O]
        let sut = makeSut(hint: [1, 5, 1, 2], tiles: tiles(
            .dark,
            .undecided,
            .undecided,
            .undecided,
            .light,
            .dark,
            .dark,
            .dark,
            .dark,
            .dark,
            .light,
            .undecided,
            .light,
            .dark,
            .dark
        ))

        let result = sut.overlappingIntervals()

        #expect(result == [
            (0..<(0 + 1)),
            (5..<(9 + 1)),
            (11..<(11 + 1)),
            (13..<(14 + 1)),
        ])
    }

    @Test
    func earliestAlignedRuns_encompassExistingRuns() {
        // Runs:
        // [O][O][O][O][O] (5x)
        // [O][O][O][O][O][O][O][O][O][O][O] (11x)
        // [O][O][O][O][O] (5x)
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [O][O][O][O][O][▋][ ][ ][O][O][O][O][O][O][O][O][O][ ][ ][ ][▋][▋][▋][▋][▋][O][O][O][O][O][▋][▋][▋][▋]
        //
        // Expected result:
        // [O][O][O][O][O][▋][O][O][O][O][O][O][O][O][O][O][O][ ][ ][ ][▋][▋][▋][▋][▋][O][O][O][O][O][▋][▋][▋][▋]
        let sut = makeSut(hint: [5, 11, 5], tiles: tiles(
            .dark,
            .dark,
            .dark,
            .dark,
            .dark,
            .light,
            .undecided,
            .undecided,
            .dark,
            .dark,
            .dark,
            .dark,
            .dark,
            .dark,
            .dark,
            .dark,
            .dark,
            .undecided,
            .undecided,
            .undecided,
            .light,
            .light,
            .light,
            .light,
            .light,
            .dark,
            .dark,
            .dark,
            .dark,
            .dark,
            .light,
            .light,
            .light,
            .light
        ))

        let result = sut.earliestAlignedRuns()

        #expect(result == [
            (0..<(4 + 1)),
            (6..<(16 + 1)),
            (25..<(29 + 1)),
        ])
    }

    @Test
    func latestAlignedRuns_encompassExistingRuns() {
        // Runs:
        // [O][O][O][O][O] (5x)
        // [O][O][O][O][O][O][O][O][O][O][O] (11x)
        // [O][O][O][O][O] (5x)
        //
        // Tiles: (O = dark, ▋ = light, empty = undecided)
        // [O][O][O][O][O][▋][ ][ ][O][O][O][O][O][O][O][O][O][ ][ ][ ][▋][▋][▋][▋][▋][O][O][O][O][O][▋][▋][▋][▋]
        //
        // Expected result:
        // [O][O][O][O][O][▋][ ][ ][O][O][O][O][O][O][O][O][O][O][O][ ][▋][▋][▋][▋][▋][O][O][O][O][O][▋][▋][▋][▋]
        let sut = makeSut(hint: [5, 11, 5], tiles: tiles(
            .dark,
            .dark,
            .dark,
            .dark,
            .dark,
            .light,
            .undecided,
            .undecided,
            .dark,
            .dark,
            .dark,
            .dark,
            .dark,
            .dark,
            .dark,
            .dark,
            .dark,
            .undecided,
            .undecided,
            .undecided,
            .light,
            .light,
            .light,
            .light,
            .light,
            .dark,
            .dark,
            .dark,
            .dark,
            .dark,
            .light,
            .light,
            .light,
            .light
        ))

        let result = sut.latestAlignedRuns()

        #expect(result == [
            (0..<(4 + 1)),
            (8..<(18 + 1)),
            (25..<(29 + 1)),
        ])
    }

    // MARK: - Private test factory methods

    private func makeSut(hint: PatternGrid.RunsHint, tiles: [PatternTile]) -> TileFitter<[PatternTile]> {
        return TileFitter(hint: hint, tiles: tiles)
    }

    private func tile(_ state: PatternTile.State) -> PatternTile {
        .init(state: state)
    }

    private func tiles(_ states: PatternTile.State...) -> [PatternTile] {
        states.map {
            .init(state: $0)
        }
    }

    private func tilesArray(_ states: [PatternTile.State]) -> [PatternTile] {
        states.map {
            .init(state: $0)
        }
    }
}
