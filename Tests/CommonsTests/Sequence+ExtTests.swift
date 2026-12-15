import Commons
import Testing

struct Sequence_ExtTests {
    @Test
    func commonPrefix() {
        #expect(
            [0, 1, 2].commonPrefix(sharedWith: [0, 1, 3]) == [0, 1]
        )
        #expect(
            [0, 1, 2].commonPrefix(sharedWith: [0, 3, 2]) == [0]
        )
    }

    @Test
    func commonPrefix_emptyInputs() {
        #expect(Array<Int>().commonPrefix(sharedWith: []) == [])
        #expect(
            [].commonPrefix(sharedWith: [0, 1, 2]) == []
        )
        #expect(
            [0, 1, 2].commonPrefix(sharedWith: []) == []
        )
    }

    @Test
    func commonSuffix() {
        #expect(
            [0, 1, 2, 3].commonSuffix(sharedWith: [4, 5, 2, 3]) == [2, 3]
        )
        #expect(
            [0, 1, 2, 3].commonSuffix(sharedWith: [3, 3]) == [3]
        )
    }

    @Test
    func commonSuffix_emptyInputs() {
        #expect(Array<Int>().commonSuffix(sharedWith: []) == [])
        #expect(
            [].commonSuffix(sharedWith: [0, 1, 2]) == []
        )
        #expect(
            [0, 1, 2].commonSuffix(sharedWith: []) == []
        )
    }
}
