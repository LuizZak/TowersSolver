import Geometry

/// A Signpost tile
public struct Tile: Equatable, Sendable {
    /// Represents the orientation of the tile.
    public var orientation: Orientation

    /// A solution for this tile's signpost number.
    public var solution: Int?

    /// The coordinate of the tile that is explicitly connected to this tile, if any.
    public var connectedFrom: Coordinates?

    /// The coordinate of the tile this tile is explicitly connected to, if any.
    public var connectedTo: Coordinates?

    /// `true` if the tile is the start signpost for the grid it is contained within.
    public var isStartTile: Bool

    /// `true` if the tile is the end signpost for the grid it is contained within.
    public var isEndTile: Bool
}
