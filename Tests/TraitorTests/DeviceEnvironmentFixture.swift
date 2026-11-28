//
//  DeviceEnvironmentFixture.swift
//  TraitorTests
//
//  Created by justin on 28/11/26.
//

import Traitor

struct DeviceRegistration: Sendable {
    let trait: DeviceTrait
    let value: Int

    static let ios: [Self] = [
        Self(trait: .iOS(.portrait, .iPhone), value: 1),
        Self(trait: .iOS(.portrait, .iPad), value: 2),
        Self(trait: .iOS(.landscape, .iPad), value: 3),
        Self(trait: .iOS(.landscape, .iPhone), value: 4),
    ]
}

final class DeviceEnvironmentFixture {
    var orientation = DeviceTrait.Orientation.portrait
    var screen = DeviceTrait.Screen.iPhone
    var currentTrait = DeviceTrait.iOS(.portrait, .iPhone)

    private(set) var orientationReads = 0
    private(set) var screenReads = 0

    var environment: TraitEnvironment {
        TraitEnvironment { self.currentTrait }
    }

    func makeIOSContainer(
        registrations: [DeviceRegistration] = DeviceRegistration.ios
    ) -> Traitor<DeviceTrait, Int> {
        let container = Traitor<DeviceTrait, Int>(
            orientation: {
                self.orientationReads += 1
                return self.orientation
            },
            screen: {
                self.screenReads += 1
                return self.screen
            }
        )

        registrations.forEach {
            container.register(value: $0.value, for: $0.trait)
        }

        return container
    }

    func makeSharedContainer() -> Traitor<DeviceTrait, Int> {
        let container = Traitor<DeviceTrait, Int>(environment: environment)

        DeviceRegistration.ios.forEach {
            container.register(value: $0.value, for: $0.trait)
        }
        container.register(value: 5, for: .tvOS)

        return container
    }
}
