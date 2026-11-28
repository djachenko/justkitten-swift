public final class Traitor<Trait: Hashable, Value> {
    public var value: Value? {
        mapping[environment()]
    }

    private var mapping: [Trait: Value] = [:]
    private let environment: () -> Trait

    public init(environment: @escaping () -> Trait) {
        self.environment = environment
    }

    public func register(value: Value, for trait: Trait) {
        mapping[trait] = value
    }

    public func map<NewValue>(_ transform: (Value) -> NewValue) -> Traitor<Trait, NewValue> {
        let mapped = Traitor<Trait, NewValue>(environment: environment)
        mapping.forEach { mapped.register(value: transform($1), for: $0) }
        return mapped
    }
}

prefix operator *
public prefix func * <Trait, Value>(traitor: Traitor<Trait, Value>) -> Value? {
    traitor.value
}
