import Geometry

/// Represents an atomic change on a light up grid.
public enum LightUpMove: Sendable {
    /// A move where a subset of grid tiles are marked as a maker.
    case markAsMarker(_ gridTiles: GridTileView<LightUpGrid>)

    /// A move where a subset of grid tiles are marked as light.
    case markAsLight(_ gridTiles: GridTileView<LightUpGrid>)

    /// A move where a subset of grid tiles are marked as empty.
    case markAsEmpty(_ gridTiles: GridTileView<LightUpGrid>)

    /// Returns the list of affected tile coordinates that are referenced by this
    /// move.
    public var affectedTileCoordinates: [LightUpGrid.CoordinateType] {
        switch self {
        case .markAsMarker(let gridTiles),
            .markAsLight(let gridTiles),
            .markAsEmpty(let gridTiles):

            return gridTiles.coordinates
        }
    }

    /// Applies this move to a given grid, returning whether any tile was changed.
    public func apply(to grid: inout LightUpGrid) -> Bool {
        var changed = false

        switch self {
        case .markAsMarker(let tiles):
            for coord in tiles.coordinates {
                switch grid[coord].state {
                case .space(.empty):
                    grid[coord].state = .space(.marker)

                    changed = true

                default:
                    break
                }
            }

        case .markAsLight(let tiles):
            for coord in tiles.coordinates {
                switch grid[coord].state {
                case .space(.empty):
                    grid[coord].state = .space(.light)
                    grid.updateLitStatus(coord)

                    changed = true

                default:
                    break
                }
            }

        case .markAsEmpty(let tiles):
            for coord in tiles.coordinates {
                switch grid[coord].state {
                case .space(.empty):
                    break

                case .space(.light):
                    grid[coord].state = .space(.empty)
                    grid.updateLitStatus(coord)

                    changed = true

                case .space:
                    grid[coord].state = .space(.empty)

                    changed = true

                default:
                    break
                }
            }
        }

        return changed
    }
}
