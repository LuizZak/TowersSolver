import Testing

public func assertStringsMatch(
    _ actual: String,
    _ expected: String,
    sourceLocation: SourceLocation = #_sourceLocation
) {
    if actual != expected {
        let actualLines = actual.split(separator: "\n", omittingEmptySubsequences: false)
        let expectedLines = expected.split(separator: "\n", omittingEmptySubsequences: false)

        if actualLines.count != expectedLines.count {
            Issue.record("""
                actualLines.count != expectedLines.count (\(actualLines.count) != \(expectedLines.count))
                actual:
                \(actual)
                """, sourceLocation: sourceLocation)
        } else {
            var lineIndex = 1
            for (actualLine, expectedLine) in zip(actualLines, expectedLines) {
                if actualLine != expectedLine {
                    Issue.record("""
                        Line #\(lineIndex) does not match:
                        actual:
                        \(actualLine.debugDescription)
                        expected:
                        \(expectedLine.debugDescription)
                        """, sourceLocation: sourceLocation)
                    break
                }

                lineIndex += 1
            }
        }
    }
}

extension StringProtocol where SubSequence == Substring {
    public func trimmingTrailingWhitespace() -> Substring {
        if isEmpty {
            return ""
        }

        var trailing = index(before: endIndex)

        while trailing >= startIndex && self[trailing].isWhitespace {
            if trailing == startIndex {
                return ""
            }

            formIndex(before: &trailing)
        }

        return self[...trailing]
    }
}
