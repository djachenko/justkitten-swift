@testable import JustKitten
import Testing

private enum KeyError: Error {
    case invalid
}

@Test func sequenceKeyOperations() {
    let words = AnySequence(["bb", "a", "ccc"])

    #expect(words.min(by: \.count) == "a")
    #expect(words.max(by: \.count) == "ccc")
    #expect(words.sorted(by: \.count) == ["a", "bb", "ccc"])
    #expect(words.sorted(by: \.count, reverse: true) == ["ccc", "bb", "a"])
    let distinct = words.isDistinct(by: \.count)
    let duplicates = ["a", "b"].isDistinct(by: \.count)
    let empty = [String]().isDistinct(by: \.count)

    #expect(distinct)
    #expect(!duplicates)
    #expect(empty)
}

@Test func sequenceKeyErrorsPropagate() {
    let words = ["a", "bb"]
    let key: (String) throws -> Int = { _ in throw KeyError.invalid }

    #expect(throws: KeyError.self) { try words.min(by: key) }
    #expect(throws: KeyError.self) { try words.max(by: key) }
    #expect(throws: KeyError.self) { try words.sorted(by: key) }
    #expect(throws: KeyError.self) { try words.sorted(by: key, reverse: true) }
    #expect(throws: KeyError.self) { try words.isDistinct(by: key) }
}

@Test func distinctStopsAfterFirstDuplicate() throws {
    var visited: [Int] = []
    let distinct = try [1, 1, 2].isDistinct { value in
        visited.append(value)
        if value == 2 { throw KeyError.invalid }
        return value
    }

    #expect(!distinct)
    #expect(visited == [1, 1])
}

@Test func distinctHandlesSingleElementAndLateDuplicates() {
    let singleton = [42].isDistinct { $0 }
    let duplicateAtEnd = (Array(0..<100) + [0]).isDistinct { $0 }

    #expect(singleton)
    #expect(!duplicateAtEnd)
}

@Test func distinctUsesKeysRatherThanValueEquality() {
    struct Item: Equatable {
        let value: String
        let key: Int

        static func == (lhs: Item, rhs: Item) -> Bool {
            lhs.value == rhs.value
        }
    }

    let items = [Item(value: "same", key: 1), Item(value: "same", key: 2)]
    let distinct = items.isDistinct(by: \.key)

    #expect(items[0] == items[1])
    #expect(distinct)
}

@Test func distinctPropagatesErrorAfterSuccessfulKeys() {
    var visited: [Int] = []

    #expect(throws: KeyError.self) {
        try [1, 2, 3, 4].isDistinct { value in
            visited.append(value)
            if value == 3 { throw KeyError.invalid }
            return value
        }
    }
    #expect(visited == [1, 2, 3])
}

@Test(arguments: [
    ([1, 1, 2, 3], [1, 1]),
    ([1, 2, 1, 3], [1, 2, 1]),
    ([1, 2, 3, 1], [1, 2, 3, 1]),
])
func distinctStopsAtDuplicateInAnyPosition(values: [Int], expectedVisits: [Int]) {
    var visited: [Int] = []
    let distinct = values.isDistinct { value in
        visited.append(value)
        return value
    }

    #expect(!distinct)
    #expect(visited == expectedVisits)
}

@Test func keyOperationsSupportSinglePassSequence() {
    #expect(SinglePassSequence(["bb", "a", "ccc"]).min(by: \.count) == "a")
    #expect(SinglePassSequence(["bb", "a", "ccc"]).max(by: \.count) == "ccc")
    #expect(SinglePassSequence(["bb", "a", "ccc"]).sorted(by: \.count) == ["a", "bb", "ccc"])
    #expect(SinglePassSequence(["bb", "a", "ccc"]).sorted(by: \.count, reverse: true) == ["ccc", "bb", "a"])
    let distinct = SinglePassSequence(["bb", "a", "ccc"]).isDistinct(by: \.count)
    let duplicates = SinglePassSequence(["bb", "a", "cc"]).isDistinct(by: \.count)

    #expect(distinct)
    #expect(!duplicates)
}

private struct SinglePassSequence<Element>: Sequence, IteratorProtocol {
    private final class Cursor {
        var iterator: IndexingIterator<[Element]>

        init(_ elements: [Element]) {
            iterator = elements.makeIterator()
        }
    }

    private let cursor: Cursor

    init(_ elements: [Element]) {
        cursor = Cursor(elements)
    }

    func makeIterator() -> Self { self }

    mutating func next() -> Element? {
        cursor.iterator.next()
    }
}
