/// One step of an alignment between a reference sequence and a hypothesis.
public enum EditOperation: String, Hashable, Sendable, Codable {
    case match, substitution, insertion, deletion
}

/// An aligned pair: `reference` is nil for an insertion and `hypothesis` is nil for a deletion.
public struct AlignedPair<Element: Sendable>: Sendable {
    public let operation: EditOperation
    public let reference: Element?
    public let hypothesis: Element?

    public init(operation: EditOperation, reference: Element?, hypothesis: Element?) {
        self.operation = operation
        self.reference = reference
        self.hypothesis = hypothesis
    }
}

extension AlignedPair: Equatable where Element: Equatable {}
extension AlignedPair: Hashable where Element: Hashable {}

/// Levenshtein distance and alignment with unit costs for substitution, insertion and deletion.
public enum EditAlignment {
    /// The minimum number of edits that turn `reference` into `hypothesis`.
    public static func distance<Element>(
        _ reference: [Element], _ hypothesis: [Element], by areEqual: (Element, Element) -> Bool
    ) -> Int {
        var previous = Array(0...hypothesis.count)
        var current = previous
        for (row, item) in reference.enumerated() {
            current[0] = row + 1
            for (column, other) in hypothesis.enumerated() {
                let diagonal = previous[column] + (areEqual(item, other) ? 0 : 1)
                current[column + 1] = min(previous[column + 1] + 1, current[column] + 1, diagonal)
            }
            swap(&previous, &current)
        }
        return previous[hypothesis.count]
    }

    public static func distance<Element: Equatable>(_ reference: [Element], _ hypothesis: [Element]) -> Int {
        distance(reference, hypothesis, by: ==)
    }

    /// One minimum-cost alignment, in order. Where several exist, matches and substitutions are preferred
    /// to deletions, and deletions to insertions, reading from the end.
    public static func align<Element: Sendable>(
        _ reference: [Element], _ hypothesis: [Element], by areEqual: (Element, Element) -> Bool
    ) -> [AlignedPair<Element>] {
        let rows = reference.count
        let width = hypothesis.count + 1
        var cost = [Int](repeating: 0, count: (rows + 1) * width)
        for column in 0..<width {
            cost[column] = column
        }
        for row in stride(from: 1, through: rows, by: 1) {
            cost[row * width] = row
            for column in stride(from: 1, to: width, by: 1) {
                let diagonal = cost[(row - 1) * width + column - 1]
                    + (areEqual(reference[row - 1], hypothesis[column - 1]) ? 0 : 1)
                cost[row * width + column] = min(
                    cost[(row - 1) * width + column] + 1, cost[row * width + column - 1] + 1, diagonal)
            }
        }
        var pairs: [AlignedPair<Element>] = []
        var row = rows
        var column = width - 1
        while row > 0 || column > 0 {
            if row > 0 && column > 0 {
                let same = areEqual(reference[row - 1], hypothesis[column - 1])
                if cost[row * width + column] == cost[(row - 1) * width + column - 1] + (same ? 0 : 1) {
                    pairs.append(AlignedPair(
                        operation: same ? .match : .substitution,
                        reference: reference[row - 1], hypothesis: hypothesis[column - 1]))
                    row -= 1
                    column -= 1
                    continue
                }
            }
            if row > 0 && cost[row * width + column] == cost[(row - 1) * width + column] + 1 {
                pairs.append(AlignedPair(operation: .deletion, reference: reference[row - 1], hypothesis: nil))
                row -= 1
            } else {
                pairs.append(AlignedPair(operation: .insertion, reference: nil, hypothesis: hypothesis[column - 1]))
                column -= 1
            }
        }
        pairs.reverse()
        return pairs
    }

    public static func align<Element: Equatable & Sendable>(
        _ reference: [Element], _ hypothesis: [Element]
    ) -> [AlignedPair<Element>] {
        align(reference, hypothesis, by: ==)
    }
}
