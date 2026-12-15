@propertyWrapper
public final class ConcurrentValue<T> {
    @usableFromInline
    var _lock: ReadWriteLock

    @usableFromInline
    var _value: T

    @inlinable
    public var wrappedValue: T {
        get {
            _lock.lockingForRead { _value }
        }
        _modify {
            var l = _lock.lockForWrite()
            yield &_value
            l.unlock()
        }
    }

    @inlinable
    public init(wrappedValue: T) {
        _lock = ReadWriteLock()

        self._value = wrappedValue
    }

    @inlinable
    public func modifyingValue<U, E>(_ block: (inout T) throws(E) -> U) throws(E) -> U {
        try _lock.lockingForWrite { () throws(E) in
            try block(&_value)
        }
    }
}

extension ConcurrentValue: @unchecked Sendable where T: Sendable { }
