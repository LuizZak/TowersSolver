import MiniLexer

public class BaseLoopyGridGenerator: LoopyGridGenerator {
    var hints: [Int: Int] = [:]
    var facesCount: Int

    init(facesCount: Int) {
        self.facesCount = facesCount
    }

    public func setHint(faceIndex index: Int, hint: Int?) {
        hints[index] = hint
    }

    public func loadHints(from gameId: String) throws {
        hints = [:]

        var lexer = Lexer(input: gameId)

        var emptiesToMake = 0
        let faces = facesCount

        for f in 0..<faces {
            if emptiesToMake > 0 {
                emptiesToMake -= 1
                hints[f] = nil
                continue
            }

            let nextChar = try lexer.next()

            let charInt = Int(nextChar.value)

            let n = charInt - charValue("0")
            let n2 = charInt - charValue("A")

            if n >= 0 && n < 10 {
                hints[f] = n
            } else if n2 >= 0 && n2 < 26 {
                hints[f] = n2 + 10
            } else {
                let n3 = charInt - charValue("a")
                emptiesToMake = n3
            }
        }

        if emptiesToMake > 0 {
            throw LexerError.miscellaneous("Found excess trailing empty spaces: \(emptiesToMake) left unaccounted for")
        }
    }

    public func generateGameId() -> String {
        fatalError("Must be overridden by subclasses")
    }

    public func generateHintsString() -> String {
        var buffer = ""

        let zeroValue = charValue("0")
        let capAValue = charValue("A")
        let aValue = charValue("a")

        var lastFaceIndex: Int = 0

        for (face, hint) in hints.sorted(by: { $0.key < $1.key }) {
            var toLast = face - lastFaceIndex - 1
            while toLast > 0 {
                let skip = min(toLast, 26)

                let value = aValue + skip - 1
                buffer += "\(valueToChar(value))"

                toLast -= skip
            }

            if hint >= 0 && hint < 10 {
                buffer += "\(valueToChar(zeroValue + hint))"
            } else if hint >= 10 && hint < 36 {
                buffer += "\(valueToChar(capAValue + hint - 10))"
            }

            lastFaceIndex = face
        }

        var toLast = facesCount - lastFaceIndex - 1
        while toLast > 0 {
            let skip = min(toLast, 26)

            let value = aValue + skip - 1
            buffer += "\(valueToChar(value))"

            toLast -= skip
        }

        return buffer
    }

    public func generate() -> LoopyGrid {
        fatalError("Must be overridden by subclasses")
    }
}

@inline(always)
private func charValue(_ c: UnicodeScalar) -> Int {
    Int(c.value)
}

@inline(always)
private func valueToChar(_ value: Int) -> UnicodeScalar {
    UnicodeScalar(value)!
}
