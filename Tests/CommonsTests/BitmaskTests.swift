import Foundation
import TestCommons
import Testing

@testable import Commons

@Suite(.serialized)
struct BitmaskTests {
    @Test
    func ephemeral() {
        let sut = Bitmask64()

        assertEqual(sut, value: 0b0)
    }

    @Test
    func initOnBitRange_range() {
        let sut: Bitmask64 = Bitmask64(onBitRange: 2..<7)

        assertEqual(sut, value: 0b00011_11100)
    }

    @Test
    func initOnBitRange_closedRange() {
        let sut: Bitmask64 = Bitmask64(onBitRange: 2...7)

        assertEqual(sut, value: 0b00111_11100)
    }

    @Test
    func initWithIntegerLiteral_8BitWithUInt64Bits() {
        let sut: Bitmask8 = 0b01010_00110_10101_11000_00100_11000_00001

        assertEqual(
            sut,
            value: [
                0b00000001,
                0b00010011,
                0b01011100,
                0b10001101,
                0b00000010,
            ]
        )
    }

    @Test
    func initWithIntegerLiteral_64BitWith64Bits() {
        let sut: Bitmask64 = 0b01010_00110_10101_11000_00100_11000_00001

        assertEqual(
            sut,
            value: [
                0b01010_00110_10101_11000_00100_11000_00001,
            ]
        )
    }

    @Test
    func initWithIntegerLiteral_64BitWith8Bits() {
        let bits: Bitmask8 = Bitmask8(bits: [
            0b00000001,
            0b00010011,
            0b01011100,
            0b10001101,
            0b00000010,
        ])
        let sut: Bitmask64 = Bitmask64(bits)

        assertEqual(
            sut,
            value: [
                0b01010_00110_10101_11000_00100_11000_00001,
            ]
        )
    }

    @Test
    func storageLength_emptyBitmask() {
        let sut = Bitmask64()

        #expect(sut.storageLength == 1)
    }

    @Test
    func bitWidth_emptyBitmask() {
        let sut = Bitmask64()

        #expect(sut.bitWidth == 64)
    }

    @Test
    func isAllZeroes() {
        #expect((0b0 as Bitmask64).isAllZeroes)
        #expect(Bitmask64(bits: [0, 0]).isAllZeroes)
        #expect(!(0b1 as Bitmask64).isAllZeroes)
        #expect(!(0b1010 as Bitmask64).isAllZeroes)
        #expect(!Bitmask64(bits: [0, 1, 0]).isAllZeroes)
    }

    @Test
    func isNonZero() {
        #expect(!(0b0 as Bitmask64).isNonZero)
        #expect(!Bitmask64(bits: [0, 0]).isNonZero)
        #expect((0b1 as Bitmask64).isNonZero)
        #expect((0b1010 as Bitmask64).isNonZero)
        #expect(Bitmask64(bits: [0, 1, 0]).isNonZero)
    }

    @Test
    func nonzeroBitCount() {
        let sut: Bitmask64 = 0b01010_00110_10101_11000_00100_11000_00001

        #expect(sut.nonzeroBitCount == 13)
    }

    @Test
    func isBitSet() {
        let sut: Bitmask64 = 0b1001

        #expect(sut.isBitSet(0))
        #expect(!sut.isBitSet(1))
        #expect(!sut.isBitSet(2))
        #expect(sut.isBitSet(3))
    }

    @Test
    func isBitRangeZero() {
        let sut: Bitmask64 = 0b1111_11000

        #expect(sut.isBitRangeZero(offset: 0, count: 3))
        #expect(!sut.isBitRangeZero(offset: 0, count: 4))
        #expect(!sut.isBitRangeZero(offset: 3, count: 6))
        #expect(sut.isBitRangeZero(offset: 9, count: 20))
    }

    @Test
    func setBit() {
        var sut: Bitmask64 = 0b010

        sut.setBit(2, state: true)
        sut.setBit(1, state: false)

        assertEqual(sut, value: 0b100)
    }

    @Test
    func setBitOn() {
        var sut: Bitmask64 = 0b010

        sut.setBitOn(1)
        sut.setBitOn(2)

        assertEqual(sut, value: 0b110)
    }

    @Test
    func setBitOff() {
        var sut: Bitmask64 = 0b101

        sut.setBitOff(1)
        sut.setBitOff(2)

        assertEqual(sut, value: 0b001)
    }

    @Test
    func setBitRangeOffsetCount_true() {
        var sut: Bitmask64 = 0b10010_00101

        sut.setBitRange(offset: 2, count: 6, state: true)

        assertEqual(sut, value: 0b10111_11101)
    }

    @Test
    func setBitRangeOffsetCount_false() {
        var sut: Bitmask64 = 0b10010_00101

        sut.setBitRange(offset: 2, count: 6, state: false)

        assertEqual(sut, value: 0b10000_00001)
    }

    @Test
    func setBitRange_range_true() {
        var sut: Bitmask64 = 0b10010_00101

        sut.setBitRange(2..<7, state: true)

        assertEqual(sut, value: 0b10011_11101)
    }

    @Test
    func setBitRange_range_false() {
        var sut: Bitmask64 = 0b10010_00101

        sut.setBitRange(2..<7, state: false)

        assertEqual(sut, value: 0b10000_00001)
    }

    @Test
    func setBitRange_closedRange_true() {
        var sut: Bitmask64 = 0b10010_00101

        sut.setBitRange(2...7, state: true)

        assertEqual(sut, value: 0b10111_11101)
    }

    @Test
    func setBitRange_closedRange_false() {
        var sut: Bitmask64 = 0b10010_00101

        sut.setBitRange(2...7, state: false)

        assertEqual(sut, value: 0b10000_00001)
    }

    @Test
    func setBitRange_largeRange() {
        var sut: Bitmask64 = 0b10010_00101

        sut.setBitRange(0...1024, state: true)

        assertEqual(sut, value: [
            0xFFFF_FFFF_FFFF_FFFF,
            0xFFFF_FFFF_FFFF_FFFF,
            0xFFFF_FFFF_FFFF_FFFF,
            0xFFFF_FFFF_FFFF_FFFF,
            0xFFFF_FFFF_FFFF_FFFF,
            0xFFFF_FFFF_FFFF_FFFF,
            0xFFFF_FFFF_FFFF_FFFF,
            0xFFFF_FFFF_FFFF_FFFF,
            0xFFFF_FFFF_FFFF_FFFF,
            0xFFFF_FFFF_FFFF_FFFF,
            0xFFFF_FFFF_FFFF_FFFF,
            0xFFFF_FFFF_FFFF_FFFF,
            0xFFFF_FFFF_FFFF_FFFF,
            0xFFFF_FFFF_FFFF_FFFF,
            0xFFFF_FFFF_FFFF_FFFF,
            0xFFFF_FFFF_FFFF_FFFF,
            0x0000_0000_0000_0001,
        ])
    }

    @Test
    func setAllBits_true() {
        var sut: Bitmask64 = 0b10010_00101

        sut.setAllBits(state: true)

        assertEqual(sut, value: UInt64.max)
    }

    @Test
    func setAllBits_false() {
        var sut: Bitmask64 = 0b10010_00101

        sut.setAllBits(state: false)

        assertEqual(sut, value: 0b0)
    }

    @Test
    func withStorage() {
        let sut: Bitmask64 = 0b10010_00101

        let result = extractStorage(sut)

        #expect(result == [0b10010_00101])
    }

    @Test
    func forEachOnBitIndex() {
        let sut: Bitmask64 = 0b11101_00011_10000_11110_00000_00111_11110
        var indices: [Int] = []

        sut.forEachOnBitIndex { index in
            indices.append(index)
        }

        #expect(indices == [
            1, 2, 3, 4, 5, 6, 7, 16, 17, 18, 19, 24, 25, 26, 30, 32, 33, 34
        ])
    }

    @Test
    func forEachOnBitIndex_copyBitmasks() {
        let sut: Bitmask64 = 0b11101_00011_10000_11110_00000_00111_11110
        var copy = Bitmask64()

        sut.forEachOnBitIndex { index in
            copy.setBitOn(index)
        }

        #expect(sut == copy)
    }

    @Test
    func andOperator() {
        let bitmask1: Bitmask64 = 0b10010_00101
        let bitmask2: Bitmask64 = 0b01010_11001

        let result = bitmask1 & bitmask2

        assertEqual(result, value: 0b00010_00001)
    }

    @Test
    func orOperator() {
        let bitmask1: Bitmask64 = 0b10010_00101
        let bitmask2: Bitmask64 = 0b01010_11001

        let result = bitmask1 | bitmask2

        assertEqual(result, value: 0b11010_11101)
    }

    @Test
    func xOrOperator() {
        let bitmask1: Bitmask64 = 0b10010_00101
        let bitmask2: Bitmask64 = 0b01010_11001

        let result = bitmask1 ^ bitmask2

        assertEqual(result, value: 0b11000_11100)
    }

    @Test
    func negateOperator() {
        let bitmask: Bitmask64 = 0b10010_00101

        let result = ~bitmask

        assertEqual(
            result,
            value: 0b1111_11111_11111_11111_11111_11111_11111_11111_11111_11111_11111_01101_11010
        )
    }

    // MARK: Past 64 bits

    @Test
    func initOnBitRange_range_past64Bits() {
        let sut = Bitmask64(onBitRange: 32..<80)

        assertEqual(
            sut,
            value: [0b1111_11111_11111_11111_11111_11111_11100_00000_00000_00000_00000_00000_00000, 0b1_11111_11111_11111]
        )
    }

    @Test
    func initOnBitRange_closedRange_past64Bits() {
        let sut = Bitmask64(onBitRange: 32...80)

        assertEqual(
            sut,
            value: [0b1111_11111_11111_11111_11111_11111_11100_00000_00000_00000_00000_00000_00000, 0b11_11111_11111_11111]
        )
    }

    @Test
    func initWithBits_past64Bits() {
        let sut = Bitmask64(bits: [0b01011, 0b11001_0000])

        assertEqual(
            sut,
            value: [0b01011, 0b11001_0000]
        )
    }

    @Test
    func initWithBitmask_64BitsInto8Bits() throws {
        let sut = Bitmask64(bits: [
            0xDEADBEEFBADF00D0,
        ])

        let result = Bitmask8(sut)

        assertEqual(
            result,
            value: [
                0xD0,
                0x00,
                0xDF,
                0xBA,
                0xEF,
                0xBE,
                0xAD,
                0xDE,
            ]
        )
    }

    @Test
    func initWithBitmask_8BitsInto64Bits() throws {
        let sut = Bitmask8(bits: [
            0xD0,
            0x00,
            0xDF,
            0xBA,
            0xEF,
            0xBE,
            0xAD,
            0xDE,
        ])

        let result = Bitmask64(sut)

        assertEqual(
            result,
            value: [
                0xDEADBEEFBADF00D0,
            ]
        )
    }

    @Test
    func initWithBitmask_8BitsInto64Bits_partial() throws {
        let sut = Bitmask8(bits: [
            0xD0,
            0x00,
            0xDF,
            0xBA,
            0xEF,
            0xBE,
            0xAD,
            0xDE,
            0xD0,
            0x00,
            0xDF,
            0xBA,
        ])

        let result = Bitmask64(sut)

        assertEqual(
            result,
            value: [
                0xDEADBEEFBADF00D0,
                0xBADF00D0,
            ]
        )
    }

    @Test
    func initWithBitmask_8BitsInto64Bits_partial_small() throws {
        let sut = Bitmask8(bits: [
            0xD0,
            0x00,
            0xDF,
            0xBA,
        ])

        let result = Bitmask64(sut)

        assertEqual(
            result,
            value: [
                0xBADF00D0,
            ]
        )
    }

    @Test
    func initWithBitmask_8BitsInto64Bits_empty() throws {
        let sut = Bitmask8()

        let result = Bitmask64(sut)

        assertEqual(
            result,
            value: [
                0b0,
            ]
        )
    }

    @Test
    func codable() throws {
        let sut = Bitmask64(bits: [
            0xDEADBEEF,
            0xBADF00D,
            0xF00DBAD,
            0xABEEACEE,
            0xBADDCAFE,
            0xBEEFBABE,
            0xB0BBAC0FFEE,
            0x8BADF00D,
        ])
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()

        let data = try encoder.encode(sut)
        let result = try decoder.decode(Bitmask64.self, from: data)

        #expect(result == sut)
    }

    @Test
    func storageLength_past64Bits() {
        var sut = Bitmask64()
        sut.setBit(180, state: true)

        #expect(sut.storageLength == 3)
    }

    @Test
    func bitWidth_past64Bits() {
        var sut = Bitmask64()
        sut.setBit(180, state: true)

        #expect(sut.bitWidth == 192)
    }

    @Test
    func isAllZeroes_past64Bits() {
        #expect(Bitmask64(bits: [0b0, 0b0]).isAllZeroes)
        #expect(!Bitmask64(bits: [0b1011, 0b0]).isAllZeroes)
        #expect(!Bitmask64(bits: [0b0, 0b1011]).isAllZeroes)
    }

    @Test
    func isNonZero_past64Bits() {
        #expect(!Bitmask64(bits: [0b0, 0b0]).isNonZero)
        #expect(Bitmask64(bits: [0b1011, 0b0]).isNonZero)
        #expect(Bitmask64(bits: [0b0, 0b1011]).isNonZero)
    }

    @Test
    func nonzeroBitCount_past64Bits() {
        #expect(Bitmask64(onBitRange: 32..<80).nonzeroBitCount == 48)
    }

    @Test
    func equatable_scalars() {
        let bitmask1 = Bitmask64(0)
        let bitmask2 = Bitmask64(1)

        #expect(bitmask1 == bitmask1)
        #expect(bitmask2 == bitmask2)
        #expect(bitmask1 != bitmask2)
        #expect(bitmask2 != bitmask1)
    }

    @Test
    func equatable_storageArray() {
        let bitmask1 = Bitmask64(bits: [1, 0])
        let bitmask2 = Bitmask64(bits: [0, 1])

        #expect(bitmask1 == bitmask1)
        #expect(bitmask2 == bitmask2)
        #expect(bitmask1 != bitmask2)
        #expect(bitmask2 != bitmask1)
    }

    @Test
    func equatable_scalars_storageArray() {
        let bitmask1 = Bitmask64(1)
        let bitmask2 = Bitmask64(bits: [1, 0])

        #expect(bitmask1 == bitmask2)
        #expect(bitmask2 == bitmask1)
    }

    @Test
    func equatable_past64Bits_unequalLengthStorage() {
        let bitmask1 = Bitmask64(bits: [
            0b10110,
            0b0,
            0b0,
        ])
        let bitmask2 = Bitmask64(bits: [
            0b10110,
        ])

        #expect(bitmask1 == bitmask2)
        #expect(bitmask2 == bitmask1)
    }

    @Test
    func hashable_emptyArrayStorage_equalsZeroBitmask() {
        let bitmask1 = Bitmask64(_storage: .multiple([]))
        let bitmask2 = Bitmask64(_storage: .single(0))

        #expect(bitmask1.hashValue == bitmask2.hashValue)
    }

    @Test
    func hashable_zeroArrayStorage_equalsZeroBitmask() {
        let bitmask1 = Bitmask64(_storage: .multiple([0, 0]))
        let bitmask2 = Bitmask64(_storage: .single(0))

        #expect(bitmask1.hashValue == bitmask2.hashValue)
    }

    @Test
    func hashable_arrayStorage_firstIsNonZero() {
        let bitmask1 = Bitmask64(_storage: .multiple([1, 0]))
        let bitmask2 = Bitmask64(_storage: .single(1))

        #expect(bitmask1.hashValue == bitmask2.hashValue)
    }

    @Test
    func hashable_past64Bits_unequalLengthStorage() {
        let bitmask1 = Bitmask64(_storage: .multiple([
            0b10110,
            0b0,
            0b0,
        ]))
        let bitmask2 = Bitmask64(_storage: .multiple([
            0b10110,
        ]))

        #expect(bitmask1.hashValue == bitmask2.hashValue)
    }

    @Test
    func hashable_past64Bits_unequalLengthStorage_leadingZeroes() {
        let bitmask1 = Bitmask64(_storage: .multiple([
            0b0,
            0b0,
            0b10110,
        ]))
        let bitmask2 = Bitmask64(_storage: .multiple([
            0b10110,
        ]))

        #expect(bitmask1.hashValue != bitmask2.hashValue)
    }

    @Test
    func compact_past64Bits() {
        var bitmask1 = Bitmask64(_storage: .multiple([
            0b10110,
            0b0,
            0b1,
        ]))
        var bitmask2 = Bitmask64(_storage: .multiple([
            0b10110,
            0b0,
            0b0,
        ]))

        bitmask1.compact()
        bitmask2.compact()

        assertEqual(bitmask1, value: [
            0b10110,
            0b0,
            0b1,
        ])
        assertEqual(bitmask2, value: [
            0b10110,
        ])
    }

    @Test
    func compacted_past64Bits() {
        let bitmask1 = Bitmask64(bits: [
            0b10110,
            0b0,
            0b1,
        ])
        let bitmask2 = Bitmask64(bits: [
            0b10110,
            0b0,
            0b0,
        ])

        assertEqual(bitmask1.compacted(), value: [
            0b10110,
            0b0,
            0b1,
        ])
        assertEqual(bitmask2.compacted(), value: [
            0b10110,
        ])
    }

    @Test
    func isBitSet_past64Bits() {
        var sut: Bitmask64 = 0b1001
        sut.setBit(128, state: true)

        #expect(sut.isBitSet(0))
        #expect(!sut.isBitSet(1))
        #expect(!sut.isBitSet(2))
        #expect(sut.isBitSet(3))
        #expect(!sut.isBitSet(127))
        #expect(sut.isBitSet(128))
        #expect(!sut.isBitSet(129))
    }

    @Test
    func isBitRangeZero_past64Bits() {
        var sut: Bitmask64 = 0b01010_11001
        sut.setBit(190, state: true)

        #expect(!sut.isBitRangeZero(offset: 0, count: 1))
        #expect(sut.isBitRangeZero(offset: 1, count: 2))
        #expect(sut.isBitRangeZero(offset: 10, count: 120))
        #expect(!sut.isBitRangeZero(offset: 63, count: 128))
    }

    @Test
    func extractBits_singleStorageCell() {
        let sut: Bitmask64 = 0b01010_11001

        assertEqual(
            sut.extractBits(offset: 0),
            bits: 0b01010_11001
        )
    }

    @Test
    func extractBits_singleStorageCell_offset() {
        let sut: Bitmask64 = 0b01010_11001

        assertEqual(
            sut.extractBits(offset: 1),
            bits: 0b00101_01100
        )
    }

    @Test
    func extractBits_past64Bits_aligned() {
        let sut: Bitmask64 = Bitmask64(bits: [
            0b01010_11001,
            ~UInt64() ^ 0b11011_00000_11101,
        ])

        assertEqual(
            sut.extractBits(offset: 0),
            bits: 0b01010_11001
        )
        assertEqual(
            sut.extractBits(offset: 64),
            bits: ~UInt64() ^ 0b11011_00000_11101
        )
    }

    @Test
    func extractBits_past64Bits_unaligned_by_1bit() {
        let bits0: UInt64 = 0b01010_11001 | (0b10101_010101 << 32)
        let bits1: UInt64 = UInt64.max
        let sut: Bitmask64 = Bitmask64(bits: [
            bits0,
            bits1,
        ])

        assertEqual(
            sut.extractBits(offset: 1),
            bits: (bits0 >> 1) | (bits1 << 63)
        )
    }

    @Test
    func extractBits_past64Bits_unaligned_by_4bits() {
        let bits0: UInt64 = 0b01010_11001 | (0b10101_010101 << 32)
        let bits1: UInt64 = UInt64.max
        let sut: Bitmask64 = Bitmask64(bits: [
            bits0,
            bits1,
        ])

        assertEqual(
            sut.extractBits(offset: 4),
            bits: (bits0 >> 4) | (bits1 << 60)
        )
    }

    @Test
    func extractBits_past64Bits_unaligned() {
        let bits0: UInt64 = 0b01010_11001 | (0b10101_010101 << 32)
        let bits1: UInt64 = ~UInt64() ^ 0b11011_00000_11101
        let sut: Bitmask64 = Bitmask64(bits: [
            bits0,
            bits1,
        ])

        assertEqual(
            sut.extractBits(offset: 32),
            bits: (bits0 >> 32) | (bits1 << 32)
        )
    }

    @Test
    func extractBits_past64Bits_pastEnd() {
        let sut: Bitmask64 = 0b01010_11001

        assertEqual(
            sut.extractBits(offset: 128),
            bits: 0b0
        )
    }

    @Test
    func setBits_past64Bits_aligned() {
        let bits: UInt64 = 0b01010_11001 | (0b10101_010101 << 32)
        var sut: Bitmask64 = Bitmask64()

        sut.setBits(offset: 0, bits: bits)
        sut.setBits(offset: 64, bits: bits)

        assertEqual(
            sut,
            value: [
                bits,
                bits,
            ]
        )
    }

    @Test
    func setBits_past64Bits_unaligned() {
        let bits0: UInt64 = 0b01010_11001 | (0b10101_010101 << 32)
        let bits1: UInt64 = ~UInt64() ^ 0b11011_00000_11101
        let bits = (bits0 >> 32) | (bits1 << 32)
        var sut: Bitmask64 = Bitmask64()

        sut.setBits(offset: 24, bits: bits)

        #expect(sut.nonzeroBitCount == bits.nonzeroBitCount)
        assertEqual(
            sut,
            value: [
                bits << 24,
                bits >> 40,
            ]
        )
    }

    @Test
    func setBits_past64Bits_negativeOffset() {
        let bits0: UInt64 = 0b01010_11001 | (0b10101_010101 << 32)
        let bits1: UInt64 = ~UInt64() ^ 0b11011_00000_11101
        let bits = (bits0 >> 32) | (bits1 << 32)
        var sut: Bitmask64 = Bitmask64()

        sut.setBits(offset: -24, bits: bits)

        assertEqual(
            sut,
            value: [
                bits >> 24,
            ]
        )
    }

    @Test
    func setBits_past64Bits_negativeOffset_overwriting() {
        let bits0: UInt64 = 0b01010_11001 | (0b10101_010101 << 32)
        let bits1: UInt64 = ~UInt64() ^ 0b11011_00000_11101
        let bits = (bits0 >> 32) | (bits1 << 32)
        var sut: Bitmask64 = Bitmask64(bits: [
            ~UInt64()
        ])

        sut.setBits(offset: -24, bits: bits)

        assertEqual(
            sut,
            value: [
                0b1111_11111_11111_11111_11111_11111_11111_11111_11001_00111_11000_10000_00000,
            ]
        )
    }

    @Test
    func setBit_past64Bits() {
        var sut: Bitmask64 = 0b110

        sut.setBit(64, state: true)
        sut.setBit(1, state: false)

        assertEqual(sut, value: [0b100, 0b1])
    }

    @Test
    func setBitOn_past64Bits() {
        var sut: Bitmask64 = 0b100

        sut.setBitOn(64)
        sut.setBitOn(1)

        assertEqual(sut, value: [0b110, 0b1])
    }

    @Test
    func setBitOff_past64Bits_past64Bits() {
        var sut: Bitmask64 = 0b101

        sut.setBitOff(64)
        sut.setBitOff(2)

        assertEqual(sut, value: [0b001, 0b0])
    }

    @Test
    func setBitRangeOffsetCount_true_past64Bits() {
        var sut: Bitmask64 = 0b10010_00101

        sut.setBitRange(offset: 8, count: 64, state: true)

        assertEqual(
            sut,
            value: [
                0b1111_11111_11111_11111_11111_11111_11111_11111_11111_11111_11111_11010_00101,
                0b111_11111
            ]
        )
    }

    @Test
    func setBitRangeOffsetCount_false_past64Bits() {
        var sut: Bitmask64 = 0b10010_00101

        sut.setBitRange(offset: 8, count: 64, state: false)

        assertEqual(sut, value: [0b00010_00101, 0b0])
    }

    @Test
    func setBitRange_range_true_past64Bits() {
        var sut: Bitmask64 = 0b10010_00101

        sut.setBitRange(8..<72, state: true)

        assertEqual(
            sut,
            value: [
                0b1111_11111_11111_11111_11111_11111_11111_11111_11111_11111_11111_11010_00101,
                0b111_11111
            ]
        )
    }

    @Test
    func setBitRange_range_false_past64Bits() {
        var sut: Bitmask64 = 0b10010_00101

        sut.setBitRange(8..<72, state: false)

        assertEqual(sut, value: [0b00010_00101, 0b0])
    }

    @Test
    func setBitRange_closedRange_true_past64Bits() {
        var sut: Bitmask64 = 0b10010_00101

        sut.setBitRange(8...72, state: true)

        assertEqual(
            sut,
            value: [
                0b1111_11111_11111_11111_11111_11111_11111_11111_11111_11111_11111_11010_00101,
                0b1111_11111
            ]
        )
    }

    @Test
    func setBitRange_closedRange_false_past64Bits() {
        var sut: Bitmask64 = 0b10010_00101

        sut.setBitRange(8...72, state: false)

        assertEqual(sut, value: [0b00010_00101, 0b0])
    }

    @Test
    func setAllBits_true_past64Bits() {
        var sut: Bitmask64 = Bitmask64(onBitRange: 32...80)

        sut.setAllBits(state: true)

        assertEqual(sut, value: [UInt64.max, UInt64.max])
    }

    @Test
    func setAllBits_false_past64Bits() {
        var sut: Bitmask64 = Bitmask64(onBitRange: 32...80)

        sut.setAllBits(state: false)

        assertEqual(sut, value: [0b0, 0b0])
    }

    @Test
    func shiftingBitsLeft_past64Bits() {
        let sut: Bitmask64 = 0b10000_10001

        let result = sut.shiftingBitsLeft(count: 59)

        assertEqual(
            result,
            value: [
                0b1000_10000_00000_00000_00000_00000_00000_00000_00000_00000_00000_00000_00000,
                0b10000,
            ]
        )
    }

    @Test
    func shiftBitsLeft_past64Bits() {
        var sut: Bitmask64 = 0b10000_10001

        sut.shiftBitsLeft(count: 59)

        assertEqual(
            sut,
            value: [
                0b1000_10000_00000_00000_00000_00000_00000_00000_00000_00000_00000_00000_00000,
                0b10000,
            ]
        )
    }

    @Test
    func shiftBitsLeft_past64Bits_64BitMultiple() {
        var sut: Bitmask64 = 0b10000_10001

        sut.shiftBitsLeft(count: 192)

        assertEqual(
            sut,
            value: [
                0b0,
                0b0,
                0b0,
                0b10000_10001,
            ]
        )
    }

    @Test
    func shiftingBitsRight_past64Bits() {
        let sut: Bitmask64 = Bitmask64(bits: [
            0b1000_10000_00000_00000_00000_00000_00000_01110_00000_00000_01100_10000_00001,
            0b10000,
        ])

        let result = sut.shiftingBitsRight(count: 59)

        assertEqual(
            result,
            value: [
                0b10000_10001,
            ]
        )
    }

    @Test
    func shiftBitsRight_past64Bits() {
        var sut: Bitmask64 = Bitmask64(bits: [
            0b1000_10000_00000_00000_00000_00000_00000_01110_00000_00000_01100_10000_00001,
            0b10000,
        ])

        sut.shiftBitsRight(count: 59)

        assertEqual(
            sut,
            value: [
                0b10000_10001,
            ]
        )
    }

    @Test
    func shiftBitsRight_past64Bits_64BitMultiple() {
        var sut: Bitmask64 = Bitmask64(bits: [
            0b0,
            0b0,
            0b0,
            0b10000_10001,
        ])

        sut.shiftBitsRight(count: 192)

        assertEqual(
            sut,
            value: [
                0b10000_10001,
            ]
        )
    }

    @Test
    func withStorage_past64Bits() {
        var sut: Bitmask64 = 0b10010_00101
        sut.setBitRange(offset: 8, count: 64, state: true)

        let result = extractStorage(sut)

        #expect(
            result == [
                0b1111_11111_11111_11111_11111_11111_11111_11111_11111_11111_11111_11010_00101,
                0b111_11111,
            ]
        )
    }

    @Test
    func forEachOnBitIndex_past64Bits() {
        let sut = Bitmask64(bits: [
            0b11101_00011_10000_11110_00000_00111_11110,
            0b11110_01001_00101_00100_11101_11110_00111,
        ])
        var indices: [Int] = []

        sut.forEachOnBitIndex { index in
            indices.append(index)
        }

        #expect(indices == [
            1, 2, 3, 4, 5, 6, 7, 16, 17, 18, 19, 24, 25, 26, 30, 32, 33, 34, 64,
            65, 66, 70, 71, 72, 73, 74, 76, 77, 78, 81, 84, 86, 89, 92, 95, 96,
            97, 98,
        ])
    }

    @Test
    func forEachOnBitIndex_copyBitmasks_past64Bits() {
        let sut = Bitmask64(bits: [
            0b11101_00011_10000_11110_00000_00111_11110,
            0b11110_01001_00101_00100_11101_11110_00111,
        ])
        var copy = Bitmask64()

        sut.forEachOnBitIndex { index in
            copy.setBitOn(index)
        }

        #expect(sut == copy)
    }

    @Test
    func andOperator_past64Bits() {
        let bitmask1 = Bitmask64(bits: [0b10010_00101, 0b00101_10010])
        let bitmask2 = Bitmask64(bits: [0b01010_11001, 0b11001_01010])

        let result = bitmask1 & bitmask2

        assertEqual(result, value: [0b00010_00001, 0b0001_00010])
    }

    @Test
    func andOperator_inPlace_past64Bits() {
        var bitmask1 = Bitmask64(bits: [0b10010_00101, 0b00101_10010])
        let bitmask2 = Bitmask64(bits: [0b01010_11001, 0b11001_01010])

        bitmask1 &= bitmask2

        assertEqual(bitmask1, value: [0b00010_00001, 0b0001_00010])
    }

    @Test
    func orOperator_past64Bits() {
        let bitmask1 = Bitmask64(bits: [0b10010_00101, 0b00101_10010])
        let bitmask2 = Bitmask64(bits: [0b01010_11001, 0b11001_01010])

        let result = bitmask1 | bitmask2

        assertEqual(result, value: [0b11010_11101, 0b11101_11010])
    }

    @Test
    func orOperator_inPlace_past64Bits() {
        var bitmask1 = Bitmask64(bits: [0b10010_00101, 0b00101_10010])
        let bitmask2 = Bitmask64(bits: [0b01010_11001, 0b11001_01010])

        bitmask1 |= bitmask2

        assertEqual(bitmask1, value: [0b11010_11101, 0b11101_11010])
    }

    @Test
    func xOrOperator_past64Bits() {
        let bitmask1 = Bitmask64(bits: [0b10010_00101, 0b00101_10010])
        let bitmask2 = Bitmask64(bits: [0b01010_11001, 0b11001_01010])

        let result = bitmask1 ^ bitmask2

        assertEqual(result, value: [0b11000_11100, 0b11100_11000])
    }

    @Test
    func xOrOperator_past64Bits_unequalLength() {
        let bitmask1 = Bitmask64(bits: [0b10010_00101, 0b00101_10010, 0b10010_00101])
        let bitmask2 = Bitmask64(bits: [0b01010_11001, 0b11001_01010])

        let result = bitmask1 ^ bitmask2

        assertEqual(result, value: [0b11000_11100, 0b11100_11000, 0b10010_00101])
    }

    @Test
    func xOrOperator_past64Bits_unequalLength_singleAndArray() {
        let bitmask1 = Bitmask64(bits: [0b10010_00101, 0b00101_10010, 0b10010_00101])
        let bitmask2 = Bitmask64(bits: [0b01010_11001])

        assertEqual(bitmask1 ^ bitmask2, value: [0b11000_11100, 0b00101_10010, 0b10010_00101])
        assertEqual(bitmask2 ^ bitmask1, value: [0b11000_11100, 0b00101_10010, 0b10010_00101])
    }

    @Test
    func xOrOperator_inPlace_past64Bits() {
        var bitmask1 = Bitmask64(bits: [0b10010_00101, 0b00101_10010])
        let bitmask2 = Bitmask64(bits: [0b01010_11001, 0b11001_01010])

        bitmask1 ^= bitmask2

        assertEqual(bitmask1, value: [0b11000_11100, 0b11100_11000])
    }

    @Test
    func negateOperator_past64Bits() {
        let bitmask = Bitmask64(bits: [0b10010_00101, 0b00101_10010])

        let result = ~bitmask

        assertEqual(
            result,
            value: [
                0b1111_11111_11111_11111_11111_11111_11111_11111_11111_11111_11111_01101_11010,
                0b1111_11111_11111_11111_11111_11111_11111_11111_11111_11111_11111_11010_01101,
            ]
        )
    }

    @Test
    func xorSwap() {
        let bitmask1 = Bitmask64(bits: [
            0xBADF00D,
            0xF00DBAD,
        ])
        let bitmask2 = Bitmask64(bits: [
            0x1234567,
            0xAABBCC,
        ])

        var bit1 = bitmask1
        var bit2 = bitmask2

        bit1 ^= bit2
        bit2 ^= bit1
        bit1 ^= bit2

        assertEqual(bit2, bitmask: bitmask1)
        assertEqual(bit1, bitmask: bitmask2)
    }

    @Test
    func xorSwap_unequalLength() {
        let bitmask1 = Bitmask64(bits: [
            0xBADF00D,
            0xF00DBAD,
        ])
        let bitmask2 = Bitmask64(bits: [
            0x1234567,
        ])

        var bit1 = bitmask1
        var bit2 = bitmask2

        bit1 ^= bit2
        bit2 ^= bit1
        bit1 ^= bit2

        assertEqual(bit2, bitmask: bitmask1)
        assertEqual(bit1, bitmask: bitmask2)
    }

    @Test
    func xorSwap_unequalLength_arrayBacking() {
        let bitmask1 = Bitmask64(_storage: .multiple([
            0xBADF00D,
            0xF00DBAD,
        ]))
        let bitmask2 = Bitmask64(_storage: .multiple([
            0x1234567,
        ]))

        var bit1 = bitmask1
        var bit2 = bitmask2

        bit1 ^= bit2
        bit2 ^= bit1
        bit1 ^= bit2

        assertEqual(bit2, bitmask: bitmask1)
        assertEqual(bit1, bitmask: bitmask2)
    }

    @Test
    func xorSwap_unequalLength_arrayBacking_zeroLengthArray() {
        let bitmask1 = Bitmask64(_storage: .multiple([
            0xBADF00D,
            0xF00DBAD,
        ]))
        let bitmask2 = Bitmask64(_storage: .multiple([]))

        var bit1 = bitmask1
        var bit2 = bitmask2

        bit1 ^= bit2
        bit2 ^= bit1
        bit1 ^= bit2

        assertEqual(bit2, bitmask: bitmask1)
        assertEqual(bit1, bitmask: bitmask2)
    }

    @Test
    func xorSwap_unequalLength_arrayBacking_zeroLengthArray_swapped() {
        let bitmask1 = Bitmask64(_storage: .multiple([]))
        let bitmask2 = Bitmask64(_storage: .multiple([
            0xBADF00D,
            0xF00DBAD,
        ]))

        var bit1 = bitmask1
        var bit2 = bitmask2

        bit1 ^= bit2
        bit2 ^= bit1
        bit1 ^= bit2

        assertEqual(bit2, bitmask: bitmask1)
        assertEqual(bit1, bitmask: bitmask2)
    }

    @Test
    func withContiguousStorageIfAvailable_past64Bits() {
        let sut = Bitmask64(bits: [
            0xBADF00D,
            0xF00DBAD,
        ])

        let result = sut._storage.withContiguousStorageIfAvailable { ptr -> Bool in
            #expect(ptr.count == 2)

            assertEqual(ptr[0], bits: 0xBADF00D)
            assertEqual(ptr[1], bits: 0xF00DBAD)

            return true
        }

        #expect(result == true)
    }

    // MARK: - Performance Tests

    @Test
    func performance_64BitsTo8BitsBitmask() {
        let sut = Bitmask64(bits: [
            0xDEADBEEFBADF00D0,
        ])

        measure(releaseOnly: true) {
            let iterations = 10_000

            for _ in 0..<iterations {
                let _ = Bitmask8(sut)
            }
        }
    }

    @Test
    func performance_8BitsTo64BitsBitmask() {
        let sut = Bitmask8(bits: [
            0xD0,
            0x00,
            0xDF,
            0xBA,
            0xEF,
            0xBE,
            0xAD,
            0xDE,
        ])

        measure(releaseOnly: true) {
            let iterations = 10_000

            for _ in 0..<iterations {
                let _ = Bitmask64(sut)
            }
        }
    }

    @Test
    func performance_8BitsTo64BitsBitmask_partial() {
        let sut = Bitmask8(bits: [
            0xD0,
            0x00,
            0xDF,
            0xBA,
            0xEF,
            0xBE,
            0xAD,
            0xDE,
            // 8 bytes above
            0xD0,
            0x00,
            0xDF,
            0xBA,
        ])

        measure(releaseOnly: true) {
            let iterations = 10_000

            for _ in 0..<iterations {
                let _ = Bitmask64(sut)
            }
        }
    }

    @Test
    func performance_setBitRange() {
        measure(releaseOnly: true) {
            let iterations = 10_000

            for _ in 0..<iterations {
                var sut: Bitmask64 = 0b10010_00101

                sut.setBitRange(0...1024, state: true)
            }
        }
    }

    @Test
    func performance_xorSwap() {
        let bitmask1 = Bitmask64(bits: [
            0xDEADBEEF,
            0xBADF00D,
            0xF00DBAD,
            0xABEEACEE,
            0xBADDCAFE,
            0xBEEFBABE,
            0xB0BBAC0FFEE,
            0x8BADF00D,
        ])
        let bitmask2 = Bitmask64(bits: [
            0x1234567890,
            0x9876543210,
            0xAABBCCDDEE,
            0xEEDDCCBBAA,
            0x0A1B2C3D4E,
            0x4E3D2C1B0A,
            0x1122334455,
            0x5544332211,
        ])

        measure(releaseOnly: true) {
            let iterations = 100_000

            for _ in 0..<iterations {
                var bit1 = bitmask1
                var bit2 = bitmask2

                bit1 ^= bit2
                bit2 ^= bit1
                bit1 ^= bit2
            }
        }
    }

    @Test
    func performance_xorSwap_unequalLength_singleAndArray() {
        let bitmask1 = Bitmask64(bits: [
            0xDEADBEEF,
            0xBADF00D,
            0xF00DBAD,
            0xABEEACEE,
            0xBADDCAFE,
            0xBEEFBABE,
            0xB0BBAC0FFEE,
            0x8BADF00D,
        ])
        let bitmask2 = Bitmask64(bits: [
            0x1234567890,
        ])

        measure(releaseOnly: true) {
            let iterations = 100_000

            for _ in 0..<iterations {
                var bit1 = bitmask1
                var bit2 = bitmask2

                bit1 ^= bit2
                bit2 ^= bit1
                bit1 ^= bit2
            }
        }
    }

    @Test
    func performance_xorSwap_unequalLength_arrayAndArray() {
        let bitmask1 = Bitmask64(bits: [
            0xDEADBEEF,
            0xBADF00D,
            0xF00DBAD,
            0xABEEACEE,
            0xBADDCAFE,
            0xBEEFBABE,
            0xB0BBAC0FFEE,
            0x8BADF00D,
        ])
        let bitmask2 = Bitmask64(bits: [
            0x1234567890,
            0x9876543210,
        ])

        measure(releaseOnly: true) {
            let iterations = 100_000

            for _ in 0..<iterations {
                var bit1 = bitmask1
                var bit2 = bitmask2

                bit1 ^= bit2
                bit2 ^= bit1
                bit1 ^= bit2
            }
        }
    }

    func performance_bitwiseShiftLeftXOrOr_past64Bits() {
        let fixedMask: Bitmask64 = 0b10101

        measure(releaseOnly: true) {
            var bitmask = Bitmask64()

            let iterations = 10_000

            for index in 0..<iterations {
                let mask = Bitmask64(bits: [
                    0b1111_11111_11111_11111_11111_11111_11111_11111_11111_11111_11111_01101_11010,
                    0b1111_11111_11111_11111_11111_11111_01101_11101_11111_11111_11111_11111_10110,
                ])

                bitmask = bitmask | (fixedMask ^ mask.shiftingBitsLeft(count: index))
            }
        }
    }

    // MARK: - Test utils

    private func assertEqual<Storage>(_ actual: Bitmask<Storage>, bitmask: Bitmask<Storage>, sourceLocation: SourceLocation = #_sourceLocation) {
        let storage1 = extractStorage(actual)
        let storage2 = extractStorage(bitmask)

        #expect(
            actual == bitmask,
            "\(formatStorage(storage1)) != \(formatStorage(storage2))",
            sourceLocation: sourceLocation
        )
    }

    private func assertEqual<Storage>(_ bitmask: Bitmask<Storage>, value: [Storage], sourceLocation: SourceLocation = #_sourceLocation) {
        let storage = extractStorage(bitmask)

        #expect(
            storage == value,
            "\(formatStorage(storage)) != \(formatStorage(value))",
            sourceLocation: sourceLocation
        )
    }

    private func assertEqual<Storage>(_ bitmask: Bitmask<Storage>, value: Storage, sourceLocation: SourceLocation = #_sourceLocation) {
        let storage = extractStorage(bitmask)
        let expected = [value]

        #expect(
            storage == expected,
            "\(formatStorage(storage)) != \(formatStorage(expected))",
            sourceLocation: sourceLocation
        )
    }

    private func assertEqual<Storage: FixedWidthInteger>(_ actual: Storage, bits: Storage, sourceLocation: SourceLocation = #_sourceLocation) {
        let storage = [actual]
        let expected = [bits]

        #expect(
            actual == bits,
            "\(formatStorage(storage)) != \(formatStorage(expected))",
            sourceLocation: sourceLocation
        )
    }

    private func extractStorage<Storage>(_ bitmask: Bitmask<Storage>) -> [Storage] {
        var result: [Storage] = []

        bitmask.withStorage {
            result.append($0)
        }

        return result
    }

    private func formatStorage<Storage: FixedWidthInteger>(_ storage: [Storage], separator: Int = 8) -> String {
        var result: [String] = []

        for binary in storage {
            var binaryString = String(binary, radix: 2)

            // Underscore every five digits
            binaryString = String(binaryString.reversed())

            for sep in stride(from: 0, to: binaryString.count, by: separator).dropFirst().reversed() {
                binaryString.insert(
                    "_",
                    at: binaryString.index(binaryString.startIndex, offsetBy: sep)
                )
            }

            binaryString = String(binaryString.reversed())

            // Prepend '0b' binary qualifier
            result.append("0b\(binaryString)")
        }

        return "[" + result.joined(separator: ", ") + "]"
    }
}
