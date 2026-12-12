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
