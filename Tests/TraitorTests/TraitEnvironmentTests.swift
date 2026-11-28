//
//  TraitEnvironmentTests.swift
//  TraitorTests
//
//  Created by justin on 28/11/26.
//

import Testing
import Traitor

@Suite struct TraitEnvironmentTests {
    @Test(arguments: DeviceRegistration.ios)
    func resolvesEachIOSCombination(registration: DeviceRegistration) {
        guard case let .iOS(orientation, screen) = registration.trait else {
            Issue.record("Expected an iOS fixture")

            return
        }

        let fixture = DeviceEnvironmentFixture()
        fixture.orientation = orientation
        fixture.screen = screen

        let traitor = fixture.makeIOSContainer()

        #expect(traitor.value == registration.value)
        #expect(*traitor == registration.value)
    }

    @Test func readsOrientationAndScreenChanges() {
        let fixture = DeviceEnvironmentFixture()

        let traitor = fixture.makeIOSContainer(
            registrations: DeviceRegistration.ios.filter {
                $0.trait != .iOS(.landscape, .iPhone)
            }
        )
        #expect(traitor.value == 1)

        fixture.screen = .iPad
        #expect(traitor.value == 2)

        fixture.orientation = .landscape
        #expect(traitor.value == 3)

        fixture.screen = .iPhone
        #expect(traitor.value == nil)
    }

    @Test func environmentCanSwitchBetweenPlatforms() {
        let fixture = DeviceEnvironmentFixture()
        fixture.currentTrait = .tvOS

        let traitor = fixture.makeSharedContainer()
        #expect(traitor.value == 5)

        fixture.currentTrait = .iOS(.portrait, .iPhone)
        #expect(traitor.value == 1)

        fixture.currentTrait = .tvOS
        #expect(traitor.value == 5)
    }

    @Test func environmentCanBeSharedAcrossContainersAndMap() {
        let fixture = DeviceEnvironmentFixture()
        let spacing = fixture.makeSharedContainer()

        let labels = Traitor<DeviceTrait, String>(environment: fixture.environment)
        labels.register(value: "phone", for: .iOS(.portrait, .iPhone))
        labels.register(value: "TV", for: .tvOS)

        let mapped = spacing.map { $0 * 2 }

        #expect(spacing.value == 1)
        #expect(labels.value == "phone")
        #expect(mapped.value == 2)

        fixture.currentTrait = .tvOS
        #expect(spacing.value == 5)
        #expect(labels.value == "TV")
        #expect(mapped.value == 10)
    }

    @Test func convenienceInitializerDoesNotReadStateUntilResolution() {
        let fixture = DeviceEnvironmentFixture()
        let traitor = fixture.makeIOSContainer()
        let mapped = traitor.map { $0 * 2 }

        #expect(fixture.orientationReads == 0)
        #expect(fixture.screenReads == 0)

        #expect(traitor.value == 1)
        #expect(fixture.orientationReads == 1)
        #expect(fixture.screenReads == 1)
        #expect(mapped.value == 2)
        #expect(fixture.orientationReads == 2)
        #expect(fixture.screenReads == 2)
    }
}
