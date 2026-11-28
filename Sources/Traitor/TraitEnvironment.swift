//
//  TraitEnvironment.swift
//  Traitor
//
//  Created by justin on 28/11/26.
//

/// A device configuration used as a registration key in a `Traitor` container.
///
/// The caller supplies these traits; they are not detected from the operating system.
/// Use a custom `Hashable` trait type for configurations beyond iOS and tvOS.
public enum DeviceTrait: Hashable, Sendable {
    /// The two layout orientations supported by the built-in iOS trait.
    public enum Orientation: Hashable, Sendable {
        /// A portrait layout.
        case portrait
        /// A landscape layout.
        case landscape
    }

    /// The device families supported by the built-in iOS trait.
    public enum Screen: Hashable, Sendable {
        /// An iPad layout.
        case iPad
        /// An iPhone layout.
        case iPhone
    }

    /// A tvOS layout, without an orientation or screen variant.
    case tvOS
    /// An iOS layout keyed by its orientation and device family.
    case iOS(Orientation, Screen)
}

/// A reusable provider of the current device configuration.
///
/// Pass one environment to multiple `Traitor<DeviceTrait, Value>` containers
/// to resolve them against the same state. The closure is retained and evaluated
/// on each value read; the environment does not cache or observe its result.
public struct TraitEnvironment {
    /// Returns the device configuration at the time of a value read.
    public let currentTrait: () -> DeviceTrait

    /// Creates a provider without reading the current configuration.
    ///
    /// - Parameter currentTrait: A retained closure returning the current device trait.
    public init(currentTrait: @escaping () -> DeviceTrait) {
        self.currentTrait = currentTrait
    }
}

public extension Traitor where Trait == DeviceTrait {
    /// Creates an empty container using a shared device environment.
    ///
    /// - Parameter environment: Supplies the device trait on each value read.
    convenience init(environment: TraitEnvironment) {
        self.init(environment: environment.currentTrait)
    }

    /// Creates an empty container whose current trait is `.iOS(orientation, screen)`.
    ///
    /// Both closures are retained and called on each value read, including reads
    /// from mapped containers. No device state is read during initialization.
    ///
    /// - Parameters:
    ///   - orientation: Returns the current layout orientation.
    ///   - screen: Returns the current iOS device family.
    convenience init(
        orientation: @escaping () -> DeviceTrait.Orientation,
        screen: @escaping () -> DeviceTrait.Screen
    ) {
        self.init(environment: TraitEnvironment { .iOS(orientation(), screen()) })
    }
}
