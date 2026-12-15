import Testing

public func expectThrows<R>(_ exp: @autoclosure () throws -> R, sourceLocation: SourceLocation = #_sourceLocation) {
    do {
        _=try exp()
        Issue.record("Expected error to be thrown", sourceLocation: sourceLocation)
    } catch {
    }
}

public func expectNoThrow<R>(_ exp: @autoclosure () throws -> R, sourceLocation: SourceLocation = #_sourceLocation) {
    do {
        _=try exp()
    } catch {
        Issue.record("Expected no error to be thrown", sourceLocation: sourceLocation)
    }
}
