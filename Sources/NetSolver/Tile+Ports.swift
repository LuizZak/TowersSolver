extension Tile {
    /// Returns all available ports that are common across the given orientations
    /// for this tile's kind.
    func commonAvailablePorts(orientations: Set<Tile.Orientation>) -> Set<EdgePort> {
        var result: Set<EdgePort> = Set(EdgePort.allCases)

        for orientation in orientations {
            Tile.intersectingPortsForTile(kind: kind, orientation: orientation, from: &result)
        }

        return result
    }

    /// Returns all unavailable ports that are common across the given orientations
    /// for this tile's kind.
    func commonUnavailablePorts(orientations: Set<Tile.Orientation>) -> Set<EdgePort> {
        var result: Set<EdgePort> = Set(EdgePort.allCases)

        for orientation in orientations {
            Tile.subtractingPortsForTile(kind: kind, orientation: orientation, from: &result)
        }

        return result
    }
}

extension Tile {
    /// Returns the set of edge ports that are available for a given combination
    /// of tile kind and orientation.
    static func portsForTile(kind: Tile.Kind, orientation: Tile.Orientation) -> Set<EdgePort> {
        return _cachedPortsForTile[kind.rawValue][orientation.rawValue]
    }

    /// Returns the set of edge ports that are available for a given combination
    /// of tile kind and orientation.
    fileprivate static func _uncachedPortsForTile(kind: Tile.Kind, orientation: Tile.Orientation) -> Set<EdgePort> {
        let edgePort = orientation.asEdgePort

        switch kind {
        // I piece
        case .I:
            return [edgePort, edgePort.opposite]

        // L piece
        case .L:
            return [edgePort, edgePort.rightRotated]

        // T piece
        case .T:
            return [edgePort.leftRotated, edgePort, edgePort.rightRotated]

        // End piece
        case .endPoint:
            return [edgePort]
        }
    }

    /// Intersects the set of edge ports that are available from a given combination
    /// of tile kind and orientation from a given set.
    fileprivate static func intersectingPortsForTile(kind: Tile.Kind, orientation: Tile.Orientation, from result: inout Set<EdgePort>) {
        let edgePort = orientation.asEdgePort

        switch kind {
        // I piece
        case .I:
            result.remove(edgePort.leftRotated)
            result.remove(edgePort.rightRotated)

        // L piece
        case .L:
            result.remove(edgePort.leftRotated)
            result.remove(edgePort.opposite)

        // T piece
        case .T:
            result.remove(edgePort.opposite)

        // End piece
        case .endPoint:
            result.remove(edgePort.leftRotated)
            result.remove(edgePort.opposite)
            result.remove(edgePort.rightRotated)
        }
    }

    /// Subtracts the set of edge ports that are available from a given combination
    /// of tile kind and orientation from a given set.
    fileprivate static func subtractingPortsForTile(kind: Tile.Kind, orientation: Tile.Orientation, from result: inout Set<EdgePort>) {
        let edgePort = orientation.asEdgePort

        switch kind {
        // I piece
        case .I:
            result.remove(edgePort)
            result.remove(edgePort.opposite)

        // L piece
        case .L:
            result.remove(edgePort)
            result.remove(edgePort.rightRotated)

        // T piece
        case .T:
            result.remove(edgePort.leftRotated)
            result.remove(edgePort)
            result.remove(edgePort.rightRotated)

        // End piece
        case .endPoint:
            result.remove(edgePort)
        }
    }

    /// Returns a tile with a kind and orientation that matches the input ports.
    /// If the array of ports contains either zero, or greater than three indices
    /// the result is nil.
    static func fromPorts(_ ports: Set<EdgePort>) -> Tile? {
        // Sort incoming ports to simplify switching over the values
        let normalizedPorts = ports.sorted()

        let kind: Tile.Kind
        let orientation: Tile.Orientation

        switch normalizedPorts.count {
        // End-points
        case 1:
            kind = .endPoint
            orientation = normalizedPorts[0].asOrientation

        // Corners and straight tile
        case 2:
            switch (normalizedPorts[0], normalizedPorts[1]) {
            // Corners
            case (.top, .right), (.right, .top):
                kind = .L
                orientation = .north

            case (.right, .bottom), (.bottom, .right):
                kind = .L
                orientation = .east

            case (.bottom, .left), (.left, .bottom):
                kind = .L
                orientation = .south

            case (.left, .top), (.top, .left):
                kind = .L
                orientation = .west

            // Straight pieces
            case (.top, .bottom), (.bottom, .top):
                kind = .I
                orientation = .north

            case (.right, .left), (.left, .right):
                kind = .I
                orientation = .east

            default:
                return nil
            }

        // Triple tile
        case 3:
            kind = .T

            switch (normalizedPorts[0], normalizedPorts[1], normalizedPorts[2]) {
            case (.top, .right, .left):
                orientation = .north

            case (.top, .right, .bottom):
                orientation = .east

            case (.right, .bottom, .left):
                orientation = .south

            case (.top, .bottom, .left):
                orientation = .west

            default:
                return nil
            }

        default:
            return nil
        }

        return Tile(kind: kind, orientation: orientation)
    }
}

private let _cachedPortsForTile: [[Set<EdgePort>]] = {
    var result: [[Set<EdgePort>]] = []

    for kind in Tile.Kind.allCases {
        var inner: [Set<EdgePort>] = []

        for orientation in Tile.Orientation.allCases {
            inner.append(Tile._uncachedPortsForTile(kind: kind, orientation: orientation))
        }

        result.append(inner)
    }

    return result
}()
