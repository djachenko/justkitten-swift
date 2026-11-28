//
//  TraitorTests.swift
//  TraitorTests
//
//  Created by justin on 5/6/26.
//

import Testing
import Traitor

private enum Layout: Hashable {
    case compact
    case regular
    case large
}

@Suite struct TraitorTests {
    @Test(arguments: [Layout.compact, .regular, .large])
    private func emptyContainerReturnsNil(current: Layout) {
        let traitor = Traitor<Layout, String> { current }

        #expect(traitor.value == nil)
        #expect(*traitor == nil)
    }

    @Test func returnsRegisteredValue() {
        let current = Layout.compact

        let traitor = Traitor<Layout, String> { current }
        traitor.register(value: "small", for: .compact)
        traitor.register(value: "medium", for: .regular)

        #expect(traitor.value == "small")
    }

    @Test func reflectsEnvironmentChange() {
        var current = Layout.compact

        let traitor = Traitor<Layout, String> { current }
        traitor.register(value: "small", for: .compact)
        traitor.register(value: "medium", for: .regular)

        current = .regular
        #expect(traitor.value == "medium")
    }

    @Test func returnsNilForUnregisteredTrait() {
        var current = Layout.compact

        let traitor = Traitor<Layout, String> { current }
        traitor.register(value: "small", for: .compact)

        current = .large
        #expect(traitor.value == nil)
    }

    @Test func mapTransformsValues() {
        var current = Layout.compact

        let strings = Traitor<Layout, String> { current }
        strings.register(value: "42", for: .compact)
        strings.register(value: "7", for: .regular)

        let ints = strings.map { Int($0) ?? 0 }
        #expect(ints.value == 42)

        current = .regular
        #expect(ints.value == 7)
    }

    @Test func mappedTraitorReflectsEnvironmentChange() {
        var current = Layout.compact

        let strings = Traitor<Layout, String> { current }
        strings.register(value: "a", for: .compact)
        strings.register(value: "b", for: .regular)

        let mapped = strings.map { $0.uppercased() }
        #expect(mapped.value == "A")

        current = .regular
        #expect(mapped.value == "B")
    }

    @Test func prefixOperatorReturnsValue() {
        var current = Layout.compact

        let traitor = Traitor<Layout, String> { current }
        traitor.register(value: "hello", for: .compact)

        current = .compact
        #expect(*traitor == "hello")
    }

    @Test func registerOverwritesPreviousValue() {
        let current = Layout.compact

        let traitor = Traitor<Layout, String> { current }
        traitor.register(value: "first", for: .compact)
        traitor.register(value: "second", for: .compact)

        #expect(traitor.value == "second")
    }

    @Test func mappedContainerReturnsNilForUnregisteredTrait() {
        let traitor = Traitor<Layout, String> { .large }
        traitor.register(value: "small", for: .compact)

        let mapped = traitor.map { $0.count }

        #expect(mapped.value == nil)
        #expect(*mapped == nil)
    }

    @Test func mappingEmptyContainerDoesNotCallTransform() {
        let traitor = Traitor<Layout, String> { .compact }

        var calls = 0
        let mapped = traitor.map { value in
            calls += 1

            return value.count
        }

        #expect(calls == 0)
        #expect(mapped.value == nil)
    }

    @Test func sourceRegistrationsDoNotChangeMappedContainer() {
        var current = Layout.compact

        let source = Traitor<Layout, String> { current }
        source.register(value: "original", for: .compact)

        let mapped = source.map { $0.uppercased() }

        source.register(value: "replacement", for: .compact)
        source.register(value: "new", for: .regular)

        #expect(source.value == "replacement")
        #expect(mapped.value == "ORIGINAL")

        current = .regular
        #expect(source.value == "new")
        #expect(mapped.value == nil)
    }

    @Test func mappedRegistrationsDoNotChangeSourceContainer() {
        var current = Layout.compact

        let source = Traitor<Layout, String> { current }
        source.register(value: "original", for: .compact)

        let mapped = source.map { $0.uppercased() }
        mapped.register(value: "replacement", for: .compact)
        mapped.register(value: "new", for: .regular)

        #expect(mapped.value == "replacement")
        #expect(source.value == "original")

        current = .regular
        #expect(mapped.value == "new")
        #expect(source.value == nil)
    }

    @Test func mapTransformsAllValuesOnceWithoutRecomputingOnRead() {
        var current = Layout.compact

        let source = Traitor<Layout, String> { current }
        source.register(value: "a", for: .compact)
        source.register(value: "bb", for: .regular)

        var transformed: [String] = []

        let mapped = source.map { value in
            transformed.append(value)

            return value.count
        }

        #expect(transformed.sorted() == ["a", "bb"])
        #expect(mapped.value == 1)
        #expect(*mapped == 1)

        current = .regular
        #expect(mapped.value == 2)
        #expect(transformed.count == 2)
    }

    @Test func environmentIsEvaluatedOnEachReadOnly() {
        var calls = 0

        let source = Traitor<Layout, String> {
            calls += 1
            return .compact
        }
        source.register(value: "hello", for: .compact)

        let mapped = source.map { $0.count }
        #expect(calls == 0)

        #expect(source.value == "hello")
        #expect(calls == 1)

        #expect(*source == "hello")
        #expect(calls == 2)

        #expect(mapped.value == 5)
        #expect(calls == 3)
    }

    @Test func registeredNilIsDistinctFromUnregisteredTrait() {
        var current = Layout.compact

        let source = Traitor<Layout, String?> { current }
        source.register(value: nil, for: .compact)

        var calls = 0
        let mapped = source.map { value in
            calls += 1

            return value ?? "fallback"
        }

        if case .some(.none) = source.value {
            #expect(mapped.value == "fallback")
        } else {
            Issue.record("A registered nil must remain a stored optional value")
        }

        #expect(calls == 1)

        current = .regular
        #expect(source.value == nil)
        #expect(mapped.value == nil)
    }
}
