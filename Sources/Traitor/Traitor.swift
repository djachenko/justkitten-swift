//
//  Traitor.swift
//  Traitor
//
//  Created by justin on 5/6/26.
//

/// Stores values keyed by a trait and selects one using the current environment.
///
/// The environment is evaluated on each read. Registering or mapping values does
/// not read it. Instances are mutable and must be accessed from one isolation domain.
public final class Traitor<Trait: Hashable, Value> {
    /// The value registered for the current trait, or `nil` when no value is registered.
    ///
    /// If `Value` is optional, a registered `nil` is returned as `.some(.none)`;
    /// an unregistered trait returns `.none`.
    public var value: Value? {
        mapping[environment()]
    }

    private var mapping: [Trait: Value] = [:]
    private let environment: () -> Trait

    /// Creates an empty container.
    ///
    /// - Parameter environment: Returns the trait used to select a value on each read.
    ///   The closure is retained and is not called during initialization.
    public init(environment: @escaping () -> Trait) {
        self.environment = environment
    }

    /// Stores a value for a trait, replacing any previous registration for that trait.
    ///
    /// - Parameters:
    ///   - value: The value to store, including `nil` when `Value` is optional.
    ///   - trait: The key under which to store the value.
    public func register(value: Value, for trait: Trait) {
        mapping[trait] = value
    }

    /// Transforms the currently registered values into a new container.
    ///
    /// The transform runs once per registration immediately, in unspecified order.
    /// Both containers retain the same environment closure. Later registrations
    /// are independent; reference-type values may still share their underlying objects.
    ///
    /// - Parameter transform: Converts each stored value to the new value type.
    /// - Returns: A container holding the transformed registrations.
    public func map<NewValue>(_ transform: (Value) -> NewValue) -> Traitor<Trait, NewValue> {
        let mapped = Traitor<Trait, NewValue>(environment: environment)
        mapping.forEach {
            mapped.register(value: transform($1), for: $0)
        }

        return mapped
    }
}

prefix operator *
/// Reads the container's current value, evaluating its environment once.
///
/// - Parameter traitor: The container to resolve.
/// - Returns: The registered value, or `nil` for an unregistered trait.
public prefix func * <Trait, Value>(traitor: Traitor<Trait, Value>) -> Value? {
    traitor.value
}
