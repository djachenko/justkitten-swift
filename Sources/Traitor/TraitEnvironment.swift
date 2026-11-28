/// The device traits supported by the built-in environment.
public enum DeviceTrait: Hashable, Sendable {
    public enum Orientation: Hashable, Sendable {
        case portrait
        case landscape
    }

    public enum Screen: Hashable, Sendable {
        case iPad
        case iPhone
    }

    case tvOS
    case iOS(Orientation, Screen)
}

/// Reads the current device trait from caller-provided state.
public struct TraitEnvironment {
    public let currentTrait: () -> DeviceTrait

    public init(currentTrait: @escaping () -> DeviceTrait) {
        self.currentTrait = currentTrait
    }
}

public extension Traitor where Trait == DeviceTrait {
    convenience init(environment: TraitEnvironment) {
        self.init(environment: environment.currentTrait)
    }

    convenience init(
        orientation: @escaping () -> DeviceTrait.Orientation,
        screen: @escaping () -> DeviceTrait.Screen
    ) {
        self.init(environment: TraitEnvironment { .iOS(orientation(), screen()) })
    }
}
