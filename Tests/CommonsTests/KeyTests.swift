import Commons
import Testing

struct KeyTests {
    @Test
    func isEquatable() {
        #expect(Key<String, Int>(1) == Key<String, Int>(1))
        #expect(Key<String, Int>(1) != Key<String, Int>(2))
    }
}
