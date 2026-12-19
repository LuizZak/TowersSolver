import Commons
import Geometry
import MiniLexer

/// Generator for Net game grids.
public class NetGridGenerator {
    public let columns: Int
    public let rows: Int

    internal(set) public var grid: Grid

    /// Loads a grid from a game ID with the regex format `(\d+)x(\d+)(w?):(.+)`
    public convenience init(gameId: String) throws {
        let parsed = try ParsedGame(string: gameId)

        try self.init(parsedGame: parsed)
    }

    public init(columns: Int, rows: Int, wrapping: Bool = false) {
        self.columns = columns
        self.rows = rows

        grid = Grid(columns: columns, rows: rows, wrapping: wrapping)
    }

    init(parsedGame: ParsedGame) throws {
        columns = parsedGame.width
        rows = parsedGame.height

        grid = Grid(columns: columns, rows: rows, wrapping: parsedGame.wrapping)

        try loadFromGameID(parsedGame.field)
    }

    public func loadFromGameID(_ state: String) throws {
        var lexer = Lexer(input: state)

        for y in 0..<rows {
            for x in 0..<columns {
                let current = try lexer.next()

                let char = ascii(for: current)

                let charInt: Int

                switch char {
                // Tiles
                case ascii(for: "0")...ascii(for: "9"):
                    charInt = char - ascii(for: "0")

                case ascii(for: "a")...ascii(for: "f"):
                    charInt = char - ascii(for: "a") + 10

                case ascii(for: "A")...ascii(for: "F"):
                    charInt = char - ascii(for: "A") + 10

                default:
                    charInt = 0
                }

                // Barriers
                while !lexer.isEof(), try lexer.peek() == "h" || lexer.peek() == "v" {
                    switch try lexer.peek() {
                    case "h":
                        grid[barriers: Coordinates(column: x, row: y)].insert(.bottom)

                    case "v":
                        grid[barriers: Coordinates(column: x, row: y)].insert(.right)

                    default:
                        break
                    }

                    try lexer.advance()
                }

                if let tile = NetGridGenerator.tileFromEncoded(charInt) {
                    grid[column: x, row: y] = tile
                }
            }
        }
    }

    struct ParsedGame {
        var width: Int
        var height: Int
        var wrapping: Bool
        var field: String

        /// Initializes a parsed game from a game ID with the regex format
        /// `(\d+)x(\d+)(w?):(.+)`
        init(string: String) throws {
            var lexer = Lexer(input: string)

            // Width x Height
            width = try lexer.consumeInt("Expected width integer value")
            try lexer.advance(expectingCurrent: "x")
            height = try lexer.consumeInt("Expected height integer value")

            // Wrapping flag
            if lexer.advanceIf(equals: "w") {
                wrapping = true
            } else {
                wrapping = false
            }

            // Separator
            try lexer.advance(expectingCurrent: ":")

            // Game string
            field = String(lexer.consumeRemaining())
        }
    }
}

extension NetGridGenerator {
    static func tileFromEncoded(_ value: Int) -> Tile? {
        let edgePorts = edgePortsFromEncoded(value)
        guard !edgePorts.isEmpty && edgePorts.count < 4 else {
            return nil
        }

        guard var tile = Tile.fromPorts(edgePorts) else {
            return nil
        }

        if value & EncodedTileConstants.lockedBitCode != 0 {
            tile.isLocked = true
        }

        return tile
    }

    static func edgePortsFromEncoded(_ value: Int) -> Set<EdgePort> {
        var ports: Set<EdgePort> = []

        if value & EncodedTileConstants.rightBitCode != 0 {
            ports.insert(.right)
        }
        if value & EncodedTileConstants.upBitCode != 0 {
            ports.insert(.top)
        }
        if value & EncodedTileConstants.leftBitCode != 0 {
            ports.insert(.left)
        }
        if value & EncodedTileConstants.downBitCode != 0 {
            ports.insert(.bottom)
        }

        return ports
    }
}

/// Constants for tile decoding
enum EncodedTileConstants {
    static let rightBitCode = 0x01
    static let upBitCode = 0x02
    static let leftBitCode = 0x04
    static let downBitCode = 0x08
    static let lockedBitCode = 0x10
}

private func ascii(for char: UnicodeScalar) -> Int {
    return Int(char.value)
}
