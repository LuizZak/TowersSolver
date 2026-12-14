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
            let n2 = charInt - charValue("A") + 10

            if n >= 0 && n < 10 {
                hints[f] = n
            } else if n2 >= 10 && n2 < 36 {
                hints[f] = n2
            } else {
                let n3 = charInt - charValue("a") + 1
                emptiesToMake = n3 - 1
            }
        }
    }

    public func generate() -> LoopyGrid {
        fatalError("Must be overridden by subclasses")
    }
}

@inline(always)
private func charValue(_ c: UnicodeScalar) -> Int {
    Int(c.value)
}
