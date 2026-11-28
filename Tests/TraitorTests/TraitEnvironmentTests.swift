import Testing
import Traitor

@Suite struct TraitEnvironmentTests {
    @Test(
        arguments: [DeviceTrait.Orientation.portrait, .landscape],
        [DeviceTrait.Screen.iPhone, .iPad]
    )
    func resolvesEachIOSCombination(orientation: DeviceTrait.Orientation, screen: DeviceTrait.Screen) {
        let traitor = Traitor<DeviceTrait, String>(orientation: { orientation }, screen: { screen })
        traitor.register(value: "portrait phone", for: .iOS(.portrait, .iPhone))
        traitor.register(value: "portrait pad", for: .iOS(.portrait, .iPad))
        traitor.register(value: "landscape phone", for: .iOS(.landscape, .iPhone))
        traitor.register(value: "landscape pad", for: .iOS(.landscape, .iPad))

        let expected: String
        switch (orientation, screen) {
        case (.portrait, .iPhone): expected = "portrait phone"
        case (.portrait, .iPad): expected = "portrait pad"
        case (.landscape, .iPhone): expected = "landscape phone"
        case (.landscape, .iPad): expected = "landscape pad"
        }
        #expect(traitor.value == expected)
        #expect(*traitor == expected)
    }

    @Test func readsOrientationAndScreenChanges() {
        var orientation = DeviceTrait.Orientation.portrait
        var screen = DeviceTrait.Screen.iPhone
        let traitor = Traitor<DeviceTrait, Int>(orientation: { orientation }, screen: { screen })
        traitor.register(value: 1, for: .iOS(.portrait, .iPhone))
        traitor.register(value: 2, for: .iOS(.portrait, .iPad))
        traitor.register(value: 3, for: .iOS(.landscape, .iPad))

        #expect(traitor.value == 1)
        screen = .iPad
        #expect(traitor.value == 2)
        orientation = .landscape
        #expect(traitor.value == 3)
        screen = .iPhone
        #expect(traitor.value == nil)
    }

    @Test func environmentCanSwitchBetweenPlatforms() {
        var current = DeviceTrait.tvOS
        let environment = TraitEnvironment { current }
        let traitor = Traitor<DeviceTrait, String>(environment: environment)
        traitor.register(value: "TV", for: .tvOS)
        traitor.register(value: "phone", for: .iOS(.portrait, .iPhone))

        #expect(traitor.value == "TV")
        current = .iOS(.portrait, .iPhone)
        #expect(traitor.value == "phone")
        current = .tvOS
        #expect(traitor.value == "TV")
    }

    @Test func environmentCanBeSharedAcrossContainersAndMap() {
        var current = DeviceTrait.iOS(.portrait, .iPhone)
        let environment = TraitEnvironment { current }
        let spacing = Traitor<DeviceTrait, Int>(environment: environment)
        let labels = Traitor<DeviceTrait, String>(environment: environment)
        spacing.register(value: 8, for: .iOS(.portrait, .iPhone))
        spacing.register(value: 16, for: .tvOS)
        labels.register(value: "phone", for: .iOS(.portrait, .iPhone))
        labels.register(value: "TV", for: .tvOS)
        let mapped = spacing.map { $0 * 2 }

        #expect(spacing.value == 8)
        #expect(labels.value == "phone")
        #expect(mapped.value == 16)
        current = .tvOS
        #expect(spacing.value == 16)
        #expect(labels.value == "TV")
        #expect(mapped.value == 32)
    }

    @Test func convenienceInitializerDoesNotReadStateUntilResolution() {
        var orientationReads = 0
        var screenReads = 0
        let traitor = Traitor<DeviceTrait, Int>(
            orientation: {
                orientationReads += 1
                return .portrait
            },
            screen: {
                screenReads += 1
                return .iPhone
            }
        )
        traitor.register(value: 8, for: .iOS(.portrait, .iPhone))
        let mapped = traitor.map { $0 * 2 }
        #expect(orientationReads == 0)
        #expect(screenReads == 0)

        #expect(traitor.value == 8)
        #expect(orientationReads == 1)
        #expect(screenReads == 1)
        #expect(mapped.value == 16)
        #expect(orientationReads == 2)
        #expect(screenReads == 2)
    }
}
