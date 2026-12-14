import Foundation
import Commons

/// A solver step that evaluates all valid combinations of edges of a face and
/// finds required/invalid edges by comparing the permutations.
public class PermutationSolverStep: SolverStep {
    public func apply(to grid: LoopyGrid, _ delegate: SolverStepDelegate) -> LoopyGrid {
        let metadata = delegate.metadataForSolverStepClass(Self.self)

        var grid = grid

        let toDisable: ConcurrentValue<Set<LoopyGrid.EdgeId>> = .init(wrappedValue: [])
        let toMark: ConcurrentValue<Set<LoopyGrid.EdgeId>> = .init(wrappedValue: [])

        let queue = OperationQueue()

        for faceId in grid.faceIds {
            if grid.hintForFace(faceId) != nil && grid.isFaceSolved(faceId) {
                continue
            }

            // Skip face vertices that didn't change state
            let vertices = grid.vertices(forFace: faceId)
            if vertices.allSatisfy({ metadata.matchesStoredVertexState($0, from: grid) }) {
                continue
            }

            let concurrentGrid = GridWrapper(grid: grid)

            queue.addOperation {
                let faceEdges = Set(concurrentGrid.grid.edges(forFace: faceId))
                let permutations = concurrentGrid.grid.permuteSolutionsAsEdges(forFace: faceId)

                // Find edges that are present across all solutions
                let permanent = permutations.reduce(faceEdges) {
                    $0.intersection($1)
                }
                // Find edges that don't participate at all in any solution
                let notPresent = permutations.reduce(faceEdges) {
                    $0.subtracting($1)
                }

                toDisable.wrappedValue.formUnion(notPresent)
                toMark.wrappedValue.formUnion(permanent)
            }
        }

        queue.waitUntilAllOperationsAreFinished()

        // Cache work
        for faceId in grid.faceIds {
            if grid.hintForFace(faceId) != nil && grid.isFaceSolved(faceId) {
                continue
            }

            for vertex in grid.vertices(forFace: faceId) {
                metadata.storeVertexState(vertex, from: grid)
            }
        }

        grid.setEdges(state: .disabled, forEdges: toDisable.wrappedValue)
        grid.setEdges(state: .marked, forEdges: toMark.wrappedValue)

        return grid
    }
}

private class GridWrapper: @unchecked Sendable {
    let grid: LoopyGrid

    init(grid: LoopyGrid) {
        self.grid = grid
    }
}
