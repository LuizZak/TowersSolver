import Foundation

/// A bitmask with 8 bits of contiguous storage.
public typealias Bitmask8 = Bitmask<UInt8>

/// A bitmask with 16 bits of contiguous storage.
public typealias Bitmask16 = Bitmask<UInt16>

/// A bitmask with 32 bits of contiguous storage.
public typealias Bitmask32 = Bitmask<UInt32>

/// A bitmask with 64 bits of contiguous storage.
public typealias Bitmask64 = Bitmask<UInt64>

/// A type used to describe runs of bits for quick, compact querying of boolean
/// states, using a specified fixed-width integer type for the backing storage.
public struct Bitmask<Storage: FixedWidthInteger> {
    /// Main bitmask with the initial `Storage.bitWidth` bits of this bitmask
    /// along with a trailing array of `Storage` values, if storage is larger
    /// than one value long.
    @usableFromInline
    var _storage: _Storage

    /// Indexes using 0-based storage index. 0 index into `self._storage`, while
    /// indices 1 or greater index into `_remaining` array with a -1 offset.
    @usableFromInline
    subscript(storageIndex storageIndex: Int) -> Storage {
        get {
            _storage[storageIndex]
        }
        set {
            _storage[storageIndex] = newValue
        }
    }

    /// Indexes using 0-based storage index. 0 index into `self._storage`, while
    /// indices 1 or greater index into `_remaining` array with a -1 offset
    ///
    /// Indices past `self.storageLength` result in a return value of `0`.
    @usableFromInline
    subscript(safeStorageIndex storageIndex: Int) -> Storage {
        get {
            if storageIndex >= storageLength {
                return 0
            }

            return _storage[storageIndex]
        }
    }

    /// The number of bits available on this type.
    @inlinable
    public var bitWidth: Int {
        _storage.count * Storage.bitWidth
    }

    /// Returns the length of the storage for this bitmask, as in the number of
    /// individual `Storage.bitWidth` numbers in the backing storage.
    ///
    /// When calling `withStorage`, the closure will be called `storageLength`
    /// times with the individual `Storage.bitWidth` numbers.
    @inlinable
    public var storageLength: Int {
        _storage.count
    }

    /// Returns whether all bits in this bitmask are zero.
    @inlinable
    public var isAllZeroes: Bool {
        _storage.isAllZeroes
    }

    /// Returns whether any bit in this bitmask is not a zero.
    @inlinable
    public var isNonZero: Bool {
        !isAllZeroes
    }

    /// The number of bits in this bitmask that are on.
    @inlinable
    public var nonzeroBitCount: Int {
        var result: Int = 0

        withStorage { value in
            result += value.nonzeroBitCount
        }

        return result
    }

    /// Initializes a zeroed-out bitmask value.
    @inlinable
    public init() {
        self._storage = .single(0)
    }

    @usableFromInline
    internal init(_storage: _Storage) {
        self._storage = _storage
    }

    /// Initializes a new bitmask with a specified bit range on.
    @inlinable
    public init(onBitRange: Range<Int>) {
        self.init()

        setBitRange(onBitRange, state: true)
    }

    /// Initializes a new bitmask with a specified bit range on.
    @inlinable
    public init(onBitRange: ClosedRange<Int>) {
        self.init()

        setBitRange(onBitRange, state: true)
    }

    // TODO: Rename to `init(bitsOf:)`
    /// Initializes a new bitmask with the bits a specified list of `Storage`
    /// sequences.
    ///
    /// - note: Values are passed in little-endian order: the 0th bit is in the
    /// 0th index's 0th bit.
    @inlinable
    public init(bits: [Storage]) {
        self.init()

        guard !bits.isEmpty else {
            return
        }

        self._storage = .init(values: bits)
    }

    /// Initializes this bitmask object as a copy of a given bitmask object.
    @inlinable
    public init(_ bitmask: Self) {
        self = bitmask
    }

    /// Initializes this bitmask object by extracting all of the bits from a given
    /// bitmask object of arbitrary bit count.
    @inlinable
    public init<T>(_ bitmask: Bitmask<T>) {
        let newStorage: [Storage]? = bitmask._storage.withContiguousStorageIfAvailable { buffer in
            let totalBytes = MemoryLayout<T>.size * bitmask.storageLength
            var (count, remainder) = totalBytes.quotientAndRemainder(dividingBy: MemoryLayout<Storage>.size)

            if remainder > 0 {
                count += 1
            }

            return Array(unsafeUninitializedCapacity: count) { arrayBuffer, counter in
                buffer.withMemoryRebound(to: UInt8.self) { ptr in
                    ptr.copyBytes(to: arrayBuffer)

                    // Collect the remaining bytes that are left that cannot be
                    // transformed into a whole Storage value.
                    if remainder > 0 {
                        var last: Storage = 0b0

                        for index in 0..<remainder {
                            let bytes = ptr[buffer.count - remainder + index]

                            last |= Storage(truncatingIfNeeded: bytes) << (index * UInt8.bitWidth)
                        }

                        arrayBuffer[count - 1] = last
                    }

                    counter = count
                }
            }
        }

        if let newStorage = newStorage {
            self.init(_storage: .multiple(newStorage))
        } else {
            // Fallback to slower indexing method
            self.init()

            if Storage.bitWidth < T.bitWidth {
                ensureBitCount(bitmask.bitWidth)

                let bitsPerStorage = T.bitWidth / Storage.bitWidth

                var storageIndex = 0
                for bitmaskIndex in 0..<bitmask.storageLength {
                    let bits = bitmask[storageIndex: bitmaskIndex]

                    for offset in 0..<bitsPerStorage {
                        defer { storageIndex += 1 }
                        let cast = Storage(truncatingIfNeeded: bits >> (offset * bitsPerStorage))

                        self[storageIndex: storageIndex] = cast
                    }
                }
            } else {
                ensureBitCount(bitmask.bitWidth)

                let bitsPerStorage = Storage.bitWidth / T.bitWidth

                var storageIndex = 0
                for bitmaskIndex in stride(from: 0, to: bitmask.bitWidth / bitsPerStorage, by: bitsPerStorage) {
                    defer { storageIndex += 1 }

                    var bits: Storage = 0b0
                    let end = bitmask.storageLength

                    for offset in 0..<bitsPerStorage {
                        let index = bitmaskIndex + offset
                        if index >= end {
                            break
                        }

                        let bitIndex = offset * T.bitWidth
                        bits |= Storage(bitmask[storageIndex: index]) << bitIndex
                    }

                    self[storageIndex: storageIndex] = bits
                }
            }
        }

        compact()
    }

    /// Returns whether a bit on a given index is set within this bitmask.
    ///
    /// - precondition: `index >= 0`.
    @inlinable
    public func isBitSet(_ index: Int) -> Bool {
        let (storageIndex, modBit) = storageIndexAndBitOffset(for: index)

        let mask: Storage = 0b1 << modBit

        return (self[storageIndex: storageIndex] & mask) != 0
    }

    /// Returns whether all bits on a given range are off within this bitmask.
    ///
    /// - note: Bit indices are passed in little-endian order: the 0th bit is the
    /// 0th index.
    /// - precondition: `offset >= 0`.
    @inlinable
    public func isBitRangeZero(offset: Int, count: Int) -> Bool {
        precondition(offset >= 0)

        var result = true

        withStorageRange(start: offset, count: count) { bits, start, count in
            var mask: Storage = ~0 >> (Storage.bitWidth - count)
            mask = mask << Storage(start)

            result = result && (bits & mask) == 0
        }

        return result
    }

    /// Extracts `Storage.bitWidth` of bits from the bitmask starting at the
    /// specified bit offset. Bits that are referenced beyond `self.bitWidth`
    /// are set to 0.
    ///
    /// - precondition: `offset >= 0`.
    public func extractBits(offset: Int) -> Storage {
        precondition(offset >= 0)

        let bitStart = offset
        let bitEnd = offset + Storage.bitWidth

        let (startIndex, modOffset) = storageIndexAndBitOffset(for: bitStart)
        let endIndex = storageIndex(for: bitEnd)

        assert(
            endIndex <= startIndex + 1,
            "Expected \(Storage.bitWidth) bits of storage to span a maximum of two consecutive \(Storage.self) indices."
        )

        if startIndex == endIndex {
            return self[safeStorageIndex: startIndex]
        }

        var result: Storage = 0b0

        let bits0 = self[safeStorageIndex: startIndex]
        let bits1 = self[safeStorageIndex: endIndex]

        result = (bits0 >> modOffset) | ((bits1 << (Storage.bitWidth - modOffset)))

        return result
    }

    /// Sets `Storage.bitWidth` bits on the bitmask starting at the specified bit
    /// offset.
    /// Extra storage is created if offset + Storage.bitWidth is beyond the end
    /// of this bitmask's range.
    ///
    /// - note: Bit indices are passed in little-endian order: the 0th bit is the
    /// 0th index.
    public mutating func setBits(offset: Int, bits: Storage) {
        if offset < -Storage.bitWidth {
            return
        }
        if offset < 0 {
            let mask: Storage = ~0b0 << (Storage.bitWidth - -offset)
            self[storageIndex: 0] = (self[storageIndex: 0] & mask) | (bits >> -offset)

            return
        }

        let bitStart = offset
        let bitEnd = offset + Storage.bitWidth - 1

        ensureBitCount(bitEnd)

        let startIndex = max(0, storageIndex(for: bitStart))
        let endIndex = max(0, storageIndex(for: bitEnd))

        assert(
            endIndex <= startIndex + 1,
            "Expected \(Storage.bitWidth) bits of storage to span a maximum of two consecutive \(Storage.self) indices."
        )

        if startIndex == endIndex {
            self[storageIndex: startIndex] = bits
        } else {
            let modOffset = offset % Storage.bitWidth

            self[storageIndex: startIndex] |= (bits << modOffset)
            self[storageIndex: endIndex] |= (bits >> (Storage.bitWidth - modOffset))
        }
    }

    /// Changes the state of a specific bit on this bitmask.
    ///
    /// - note: Bit index is passed in little-endian order: the 0th bit is the
    /// 0th index.
    /// - precondition: `index >= 0`.
    @inlinable
    public mutating func setBit(_ index: Int, state: Bool) {
        if state {
            setBitOn(index)
        } else {
            setBitOff(index)
        }
    }

    /// Sets a specific bit on within this bitmask.
    ///
    /// - note: Bit index is passed in little-endian order: the 0th bit is the
    /// 0th index.
    /// - precondition: `index >= 0`.
    @inlinable
    public mutating func setBitOn(_ index: Int) {
        precondition(index >= 0)

        ensureBitCount(index + 1)

        let (storageIndex, modBit) = storageIndexAndBitOffset(for: index)
        let mask: Storage = 0b1 << modBit

        self[storageIndex: storageIndex] |= mask
    }

    /// Sets a specific bit off within this bitmask.
    ///
    /// - note: Bit index is passed in little-endian order: the 0th bit is the
    /// 0th index.
    /// - precondition: `index >= 0`.
    @inlinable
    public mutating func setBitOff(_ index: Int) {
        precondition(index >= 0)

        ensureBitCount(index + 1)

        let (storageIndex, modBit) = storageIndexAndBitOffset(for: index)
        let mask: Storage = 0b1 << modBit

        self[storageIndex: storageIndex] &= ~mask
    }

    /// Sets a range of bits in this bitmask to a specified state.
    ///
    /// - note: Bit indices are passed in little-endian order: the 0th bit is the
    /// 0th index.
    @inlinable
    public mutating func setBitRange(_ range: Range<Int>, state: Bool) {
        setBitRange(offset: range.lowerBound, count: range.count, state: state)
    }

    /// Sets a range of bits in this bitmask to a specified state.
    ///
    /// - note: Bit indices are passed in little-endian order: the 0th bit is the
    /// 0th index.
    @inlinable
    public mutating func setBitRange(_ range: ClosedRange<Int>, state: Bool) {
        setBitRange(offset: range.lowerBound, count: range.count, state: state)
    }

    /// Sets a range of bits in this bitmask to a specified state.
    ///
    /// - note: Bit indices are passed in little-endian order: the 0th bit is the
    /// 0th index.
    @inlinable
    public mutating func setBitRange(offset: Int, count: Int, state: Bool) {
        ensureBitCount(offset + count)

        withMutableStorageRange(start: offset, count: count) { bits, offset, count in
            var mask: Storage = ~0 >> (Storage.bitWidth - count)
            mask = mask << Storage(offset)

            if state {
                bits |= mask
            } else {
                bits &= ~mask
            }
        }
    }

    /// Sets all the bits available on this bitmask to a specified state.
    ///
    /// The total number of bits set is always `Storage.bitWidth`.
    @inlinable
    public mutating func setAllBits(state: Bool) {
        let newValue: Storage = state ? ~0 : 0

        _storage.withMutableStorage { value in
            value = newValue
        }
    }

    /// Returns a copy of this bitmask object with all on bits shifted left by a
    /// given amount.
    @inlinable
    public func shiftingBitsLeft(count: Int) -> Self {
        var copy = self
        copy.shiftBitsLeft(count: count)
        return copy
    }

    /// Shifts all on bits left by a given amount.
    @inlinable
    public mutating func shiftBitsLeft(count: Int) {
        _shift(count: count)
    }

    /// Returns a copy of this bitmask object with all on bits shifted right by a
    /// given amount.
    @inlinable
    public func shiftingBitsRight(count: Int) -> Self {
        var copy = self
        copy.shiftBitsRight(count: count)
        return copy
    }

    /// Shifts all on bits right by a given amount.
    @inlinable
    public mutating func shiftBitsRight(count: Int) {
        _shift(count: -count)
    }

    /// Ensures that bitmask has at least `bitCount` number of bits available as
    /// a backing storage after this function returns.
    @inlinable
    public mutating func ensureCapacity(_ bitCount: Int) {
        ensureBitCount(bitCount)
    }

    /// Returns a copy of this bitmask where the storage is the minimal count of
    /// `Storage` bits capable of representing the `1` bits on this bitmask.
    @inlinable
    public func compacted() -> Self {
        Self(_storage: _storage.compacted())
    }

    /// Reduces the storage elements of this bitmask to be the minimal count of
    /// `Storage` bits capable of representing the `1` bits on this bitmask.
    @inlinable
    public mutating func compact() {
        _storage.compact()
    }

    /// Exposes the storage of this bitmask with a given closure, invoking it
    /// in sequence from the earliest bit indices to the latest, packing the
    /// boolean states into sequences of `Storage.bitWidth` bits in `Storage`
    /// values.
    ///
    /// - note: Bits are passed in little-endian order.
    @inlinable
    public func withStorage<E>(_ closure: (Storage) throws(E) -> Void) throws(E) {
        try _storage.withStorage(closure)
    }

    /// Invokes a given closure for every bit index in this bitmask that are `1`,
    /// from the lowest bit index to the highest.
    ///
    /// - note: Bits are passed in little-endian order.
    @inlinable
    public func forEachOnBitIndex<E>(_ closure: (Int) throws(E) -> Void) throws(E) {
        var totalLength: Int = 0

        try withStorage { bits throws(E) in
            for i in 0..<bits.bitWidth {
                if (bits >> i) & 0b1 == 0b1 {
                    try closure(totalLength + i)
                }
            }

            totalLength += bits.bitWidth
        }
    }

    @usableFromInline
    mutating func ensureBitCount(_ count: Int) {
        let (storageCount, remainder) = storageIndexAndBitOffset(for: count)

        if remainder > 0 {
            _storage.ensureCapacity(count: storageCount + 1)
        } else {
            _storage.ensureCapacity(count: storageCount)
        }
    }

    @inlinable
    func storageIndex(for bitIndex: Int) -> Int {
        bitIndex / Storage.bitWidth
    }

    @inlinable
    func storageIndexAndBitOffset(for bitIndex: Int) -> (storageIndex: Int, bitIndex: Int) {
        let (index, bitIndex) = bitIndex.quotientAndRemainder(dividingBy: Storage.bitWidth)
        return (index, bitIndex)
    }

    /// For a given bit start and count, invokes a given closure to retrieve the
    /// storage values that correspond to the bit indices covered by
    /// `start..<start+count`.
    ///
    /// The invoked closure receives a storage value, and a `start` and `count`
    /// of its own, indicating the bit range within that storage that overlaps
    /// the bit range that was originally requested.
    ///
    /// - note: Bit indices are passed in little-endian order: the 0th bit is the
    /// 0th index.
    @inlinable
    func withStorageRange<E>(
        start: Int,
        count: Int,
        _ closure: (Storage, _ start: Int, _ count: Int) throws(E) -> Void
    ) throws(E) {
        let (startStorage, startBitOffset) = storageIndexAndBitOffset(for: start)
        let (endStorage, finalBitOffset) = storageIndexAndBitOffset(for: start + count)

        // Start cell only access
        if startStorage | endStorage == 0 {
            try closure(_storage[0], start, count)
            return
        }

        for index in startStorage...endStorage {
            let startBit = index > startStorage ? 0 : startBitOffset
            let endBit = index < endStorage ? Storage.bitWidth : finalBitOffset

            try closure(self[storageIndex: index], startBit, endBit - startBit)
        }
    }

    /// For a given bit start and count, invokes a given closure to mutate storage
    /// values that correspond to the bit indices covered by `start..<start+count`.
    ///
    /// The invoked closure receives a storage value to mutate, and a `start`
    /// and `count` of its own, indicating the bit range within that storage that
    /// overlaps the bit range that was originally requested.
    ///
    /// - note: Bit indices are passed in little-endian order: the 0th bit is the
    /// 0th index.
    @inlinable
    mutating func withMutableStorageRange<E>(
        start: Int,
        count: Int,
        _ closure: (inout Storage, _ start: Int, _ count: Int) throws(E) -> Void
    ) throws(E) {
        let (startStorage, startBitOffset) = storageIndexAndBitOffset(for: start)
        let (endStorage, finalBitOffset) = storageIndexAndBitOffset(for: start + count)

        // Start cell only access
        if startStorage | endStorage == 0 {
            try closure(&_storage[0], start, count)
            return
        }

        for index in startStorage...endStorage {
            let startBit = index > startStorage ? 0 : startBitOffset
            let endBit = index < endStorage ? Storage.bitWidth : finalBitOffset

            try closure(&self[storageIndex: index], startBit, endBit - startBit)
        }
    }

    @inlinable
    mutating func _shift(count: Int) {
        switch storageIndexAndBitOffset(for: count) {
        case (let q, 0):
            // If shift is a multiple of Storage.bitWidth, do a full storage
            // shift instead.
            _storage.shift(count: q)

        default:
            var result = Bitmask()

            let bitStart = count
            let bitEnd = bitWidth + count

            result.ensureBitCount(bitEnd)

            for (index, bits) in _storage.enumerated() {
                result.setBits(offset: bitStart + index * Storage.bitWidth, bits: bits)
            }

            self = result.compacted()
        }
    }

    /// Internal storage for a Bitmask type, supporting trailing storage elements
    /// in an array, as necessary.
    @usableFromInline
    internal enum _Storage: Hashable, Collection {
        /// Single storage element.
        case single(Storage)

        /// Multi-storage element. Note: Storage is reversed: the first index
        /// is the most significant bits, i.e. Little Endian.
        case multiple([Storage])

        @inlinable
        var firstValue: Storage {
            switch self {
            case .single(let value):
                return value

            case .multiple(let packed):
                return packed[0]
            }
        }

        @inlinable
        var isAllZeroes: Bool {
            switch self {
            case .single(let value):
                return value == 0

            case .multiple(let packed):
                for entry in packed {
                    if entry != 0 {
                        return false
                    }
                }

                return true
            }
        }

        @inlinable
        var startIndex: Int {
            0
        }

        @inlinable
        var count: Int {
            switch self {
            case .single:
                return 1

            case .multiple(let packed):
                return packed.count
            }
        }

        @inlinable
        var endIndex: Int {
            switch self {
            case .single:
                return 1

            case .multiple(let packed):
                return packed.endIndex
            }
        }

        @inlinable
        subscript(position: Int) -> Storage {
            @inlinable
            get {
                switch self {
                case .single(let value):
                    precondition(position == 0, "position == 0")
                    return value

                case .multiple(let packed):
                    return packed[position]
                }
            }
            @inlinable
            set {
                let storageCount = position
                if storageCount > endIndex {
                    ensureCapacity(count: storageCount)
                }

                switch self {
                case .single:
                    self = .single(newValue)

                case .multiple(var packed):
                    packed[position] = newValue
                    self = .multiple(packed)
                }
            }
        }

        @inlinable
        init(values: [Storage]) {
            if values.isEmpty {
                self = .single(0)
            } else if values.count == 1 {
                self = .single(values[0])
            } else {
                self = .multiple(values)
            }
        }

        @inlinable
        func index(after i: Int) -> Int {
            i + 1
        }

        @inlinable
        mutating func compact() {
            switch self {
            case .single:
                break

            case .multiple(var packed):
                if let lastNonZero = packed.lastIndex(where: { $0 != 0 }), lastNonZero < packed.endIndex {
                    packed.removeSubrange((lastNonZero + 1)...)
                    self = .multiple(packed)
                } else {
                    self = .single(0)
                }
            }
        }

        @inlinable
        func compacted() -> Self {
            var copy = self
            copy.compact()
            return copy
        }

        /// Shifts whole storage multiples of `Storage` to the left or right,
        /// depending on the sign of `count`, filling the initial storage with
        /// zeroed-out values if shifting to the left, and subtracting storage
        /// if shifting to the right.
        ///
        /// Shifting by zero is a no-op.
        @inlinable
        mutating func shift(count: Int) {
            if count == 0 {
                return
            }

            if count > 0 {
                self = .init(values: Array(repeating: 0b0, count: count) + Array(self))
            } else {
                self = .init(values: Array(self.dropFirst(-count)))
            }
        }

        @inlinable
        func withStorage<E>(_ closure: (Storage) throws(E) -> Void) throws(E) {
            switch self {
            case .single(let value):
                try closure(value)

            case .multiple(let packed):
                for entry in packed {
                    try closure(entry)
                }
            }
        }

        @inlinable
        mutating func withMutableStorage<E>(_ closure: (inout Storage) throws(E) -> Void) throws(E) {
            switch self {
            case .single(var value):
                try closure(&value)
                self = .single(value)

            case .multiple(var values):
                for i in 0..<values.count {
                    try closure(&values[i])
                }

                self = .multiple(values)
            }
        }

        @inlinable
        mutating func ensureCapacity(count: Int) {
            guard count > self.count else {
                return
            }

            switch self {
            case .single(let storage):
                let newStorage = [Storage](unsafeUninitializedCapacity: count) { buffer, bufferCount in
                    buffer.update(repeating: 0b0)
                    buffer[0] = storage

                    bufferCount = count
                }

                self = .multiple(newStorage)

            case .multiple(var packed):
                let extraStorage = count - packed.count

                if extraStorage > 0 {
                    packed.append(contentsOf: [Storage](repeating: 0, count: extraStorage))
                    self = .multiple(packed)
                }
            }
        }

        @inlinable
        func withContiguousStorageIfAvailable<R>(_ body: (UnsafeBufferPointer<Storage>) throws -> R) rethrows -> R? {
            switch self {
            case .single(let storage):
                return try withUnsafePointer(to: storage) { ptr in
                    let buffer = UnsafeBufferPointer(start: ptr, count: 1)
                    return try body(buffer)
                }

            case .multiple(let packed):
                return try packed.withContiguousStorageIfAvailable { _storagePtr in
                    try body(_storagePtr)
                }
            }
        }

        @usableFromInline
        func hash(into hasher: inout Hasher) {
            switch self {
            case .single(let value):
                hasher.combine(value)

            case .multiple(let values):
                // Empty hashes the same as if it was a single zero
                if values.isEmpty {
                    hasher.combine(0 as Storage)
                    return
                }

                var trail = values.endIndex - 1

                // Ignore trailing zeroes
                while values[trail] == 0, trail > 0 {
                    trail -= 1
                }

                // Hash the remaining values
                while trail >= 0 {
                    hasher.combine(values[trail])
                    trail -= 1
                }
            }
        }

        @inlinable
        static func areEqual(_ lhs: Self, _ rhs: Self) -> Bool {
            switch (lhs, rhs) {
            case (.single(let lhs), .single(let rhs)):
                return lhs == rhs

            case (.single(let lhs), .multiple(let rhs)):
                switch rhs.count {
                case 0:
                    return lhs == 0

                case 1:
                    return rhs[0] == lhs

                default:
                    if rhs[0] != lhs {
                        return false
                    }

                    for rhs in rhs.dropFirst() {
                        if rhs != 0 {
                            return false
                        }
                    }

                    return true
                }

            case (.multiple(let lhs), .single(let rhs)):
                switch lhs.count {
                case 0:
                    return rhs == 0

                case 1:
                    return lhs[0] == rhs

                default:
                    if lhs[0] != rhs {
                        return false
                    }

                    for lhs in lhs.dropFirst() {
                        if lhs != 0 {
                            return false
                        }
                    }

                    return true
                }

            case (.multiple(let lhs), .multiple(let rhs)):
                if lhs.count == rhs.count {
                    return lhs == rhs
                }

                let commonCount = Swift.min(lhs.count, rhs.count)
                for i in 0..<commonCount {
                    if lhs[i] != rhs[i] {
                        return false
                    }
                }

                // Trailing bits must all be zero
                if lhs.count > commonCount {
                    for i in commonCount..<lhs.count {
                        if lhs[i] != 0 {
                            return false
                        }
                    }
                } else if rhs.count > commonCount {
                    for i in commonCount..<rhs.count {
                        if rhs[i] != 0 {
                            return false
                        }
                    }
                }

                return true
            }
        }

        @inlinable
        static func _binaryOp(lhs: Self, rhs: Self, op: (Storage, Storage) -> Storage) -> Self {
            switch (lhs, rhs) {
            case (.single(let lValue), .single(let rValue)):
                return .single(op(lValue, rValue))

            case (.single(let lValue), .multiple(let rPacked)):
                var storage = [Storage](repeating: 0b0, count: rPacked.count)
                storage[0] = op(lValue, rPacked[0])

                for index in 1..<storage.count {
                    storage[index] = op(0b0, rPacked[index])
                }

                return .multiple(storage)

            case (.multiple(let lPacked), .single(let rValue)):
                var storage = [Storage](repeating: 0b0, count: lPacked.count)
                storage[0] = op(lPacked[0], rValue)

                for index in 1..<storage.count {
                    storage[index] = op(lPacked[index], 0b0)
                }

                return .multiple(storage)

            case (.multiple(let lPacked), .multiple(let rPacked)):
                let minCount = Swift.min(lPacked.count, rPacked.count)
                let totalCount = Swift.max(lPacked.count, rPacked.count)

                var storage = [Storage](repeating: 0b0, count: totalCount)

                // Fill the common storage amount
                for index in 0..<minCount {
                    storage[index] = op(lPacked[index], rPacked[index])
                }

                // Apply operator to remaining elements past minimum common storage
                if lPacked.count > rPacked.count {
                    for index in minCount..<totalCount {
                        storage[index] = op(lPacked[index], 0b0)
                    }
                } else if lPacked.count < rPacked.count {
                    for index in minCount..<totalCount {
                        storage[index] = op(0b0, rPacked[index])
                    }
                }

                return .multiple(storage)
            }
        }

        @inlinable
        static func _binaryAssignOp(lhs: inout Self, rhs: Self, op: (Storage, Storage) -> Storage) {
            switch (lhs, rhs) {
            case (.single(let lValue), .single(let rValue)):
                lhs = .single(op(lValue, rValue))

            case (.single(let lValue), .multiple(let rPacked)):
                if rPacked.count == 0 {
                    lhs = .single(op(lValue, 0))
                    return
                }

                var storage = [Storage](repeating: 0b0, count: Swift.max(1, rPacked.count))
                storage[0] = op(lValue, rPacked[0])

                for index in 1..<storage.count {
                    storage[index] = op(0b0, rPacked[index])
                }

                lhs = .multiple(storage)

            case (.multiple(var lPacked), .single(let rValue)):
                lPacked[0] = op(lPacked[0], rValue)

                for index in 1..<lPacked.count {
                    lPacked[index] = op(lPacked[index], 0b0)
                }

                lhs = .multiple(lPacked)

            case (.multiple(var lPacked), .multiple(let rPacked)):
                let minCount = Swift.min(lPacked.count, rPacked.count)
                let lPackedCount = lPacked.count

                if lPacked.count < rPacked.count {
                    lPacked.append(contentsOf: [Storage](repeating: 0, count: rPacked.count - lPacked.count))
                }

                // Operate on lhs + rhs
                for index in 0..<minCount {
                    lPacked[index] = op(lPacked[index], rPacked[index])
                }

                if lPackedCount != rPacked.count {
                    if lPackedCount < rPacked.count {
                        // Operate on 0 + rhs
                        for index in lPackedCount..<rPacked.count {
                            lPacked[index] = op(0x0, rPacked[index])
                        }
                    } else {
                        // Operate on lhs + 0
                        for index in rPacked.count..<lPackedCount {
                            lPacked[index] = op(lPacked[index], 0x00)
                        }
                    }
                }

                lhs = .multiple(lPacked)
            }
        }

        @inlinable
        static func _unaryOp(value: Self, op: (Storage) -> Storage) -> Self {
            switch value {
            case .single(let v):
                return .single(op(v))

            case .multiple(let packed):
                return .multiple(packed.map(op))
            }
        }
    }
}

extension Bitmask: Equatable {
    @inlinable
    public static func == (lhs: Self, rhs: Self) -> Bool {
        _Storage.areEqual(lhs._storage, rhs._storage)
    }
}

extension Bitmask: Hashable { }

extension Bitmask: Sendable where Storage: Sendable { }
extension Bitmask._Storage: Sendable where Storage: Sendable { }

extension Bitmask: Encodable where Storage: Encodable {
    /// Encodes this bitmask into a given encoder.
    public func encode(to encoder: Encoder) throws {
        var container = encoder.unkeyedContainer()

        for index in 0..<storageLength {
            try container.encode(self[storageIndex: index])
        }
    }
}

extension Bitmask: Decodable where Storage: Decodable {
    /// Decodes a bitmask from a given decoder.
    public init(from decoder: Decoder) throws {
        var container = try decoder.unkeyedContainer()
        guard let count = container.count else {
            throw DecodingError.dataCorrupted(
                .init(codingPath: [], debugDescription: "Expected proper collection of \(Storage.self) values")
            )
        }

        self.init()

        self.ensureBitCount(count * Storage.bitWidth)

        for index in 0..<count {
            self[storageIndex: index] = try container.decode(Storage.self)
        }
    }
}

extension Bitmask: ExpressibleByIntegerLiteral {
    @inlinable
    public init(integerLiteral value: UInt64) {
        if UInt64.bitWidth == Storage.bitWidth {
            self.init(_storage: .single(Storage(value)))
        } else {
            self.init()

            let multiples = UInt64.bitWidth / Storage.bitWidth
            let mask: UInt64 = ~0b0 >> (UInt64.bitWidth - Storage.bitWidth)

            for index in 0...multiples {
                let bitIndex = index * Storage.bitWidth
                let bits = (value >> bitIndex) & mask

                self.setBits(offset: bitIndex, bits: Storage(bits))
            }

            self.compact()
        }
    }
}

public extension Bitmask {
    /// Returns the union of two bitmasks.
    @inlinable
    static func | (lhs: Self, rhs: Self) -> Self {
        _binaryOp(lhs, rhs, op: |)
    }

    /// Performs an in-place union of two bitmasks.
    @inlinable
    static func |= (lhs: inout Self, rhs: Self) {
        _binaryAssignOp(&lhs, rhs, op: |)
    }

    /// Returns the intersection of two bitmasks.
    @inlinable
    static func & (lhs: Self, rhs: Self) -> Self {
        _binaryOp(lhs, rhs, op: &)
    }

    /// Performs an in-place intersection of two bitmasks.
    @inlinable
    static func &= (lhs: inout Self, rhs: Self) {
        _binaryAssignOp(&lhs, rhs, op: &)
    }

    /// Returns the xor of two bitmasks.
    @inlinable
    static func ^ (lhs: Self, rhs: Self) -> Self {
        _binaryOp(lhs, rhs, op: ^)
    }

    /// Performs an in-place xor of two bitmasks.
    @inlinable
    static func ^= (lhs: inout Self, rhs: Self) {
        _binaryAssignOp(&lhs, rhs, op: ^)
    }

    /// Returns the inverse of a bitmask.
    @inlinable
    static prefix func ~ (value: Self) -> Self {
        _unaryOp(value, op: ~)
    }

    @inlinable
    static internal func _binaryOp(
        _ lhs: Self,
        _ rhs: Self,
        op: (Storage, Storage) -> Storage
    ) -> Self {
        Self(_storage: _Storage._binaryOp(lhs: lhs._storage, rhs: rhs._storage, op: op))
    }

    @inlinable
    static internal func _binaryAssignOp(
        _ lhs: inout Self,
        _ rhs: Self,
        op: (Storage, Storage) -> Storage
    ) {
        _Storage._binaryAssignOp(lhs: &lhs._storage, rhs: rhs._storage, op: op)
    }

    @inlinable
    static internal func _unaryOp(
        _ value: Self,
        op: (Storage) -> Storage
    ) -> Self {
        Self(_storage: _Storage._unaryOp(value: value._storage, op: op))
    }
}
