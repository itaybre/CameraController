import XCTest
@testable import CameraController

final class ProfileManagerTests: XCTestCase {
    private func isolatedDefaults() throws -> UserDefaults {
        let suite = "ProfileManagerTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        addTeardownBlock { defaults.removePersistentDomain(forName: suite) }
        return defaults
    }

    func testUpdatingZoomToZeroAppliesToOriginalSelectionAndSurvivesReload() throws {
        let defaults = try isolatedDefaults()
        let manager = ProfileManager(defaults: defaults)
        manager.saveProfile("Desk", settings(zoom: 10))
        let selection = try XCTUnwrap(manager.profiles.first)

        manager.updateProfile(selection, settings(zoom: 0))

        XCTAssertEqual(manager.settings(for: selection)?.zoom, 0)
        let reloaded = ProfileManager(defaults: defaults)
        XCTAssertEqual(reloaded.settings(for: selection)?.zoom, 0)
    }

    func testRepeatedUpdatesPreserveOtherProfilesAndOrder() throws {
        let defaults = try isolatedDefaults()
        let manager = ProfileManager(defaults: defaults)
        manager.saveProfile("Wide", settings(zoom: 5))
        manager.saveProfile("Desk", settings(zoom: 10))
        let selection = try XCTUnwrap(manager.profiles.last)

        manager.updateProfile(selection, settings(zoom: 0))
        manager.updateProfile(selection, settings(zoom: 15))

        let reloaded = ProfileManager(defaults: defaults)
        XCTAssertEqual(reloaded.profiles.map(\.name), ["Wide", "Desk"])
        XCTAssertEqual(reloaded.profiles.map { $0.settings?.zoom }, [5, 15])
    }

    private func settings(zoom: Float) -> DeviceSettings {
        DeviceSettings(exposureMode: 1, exposureTime: 1, gain: 1, brightness: 1,
                       contrast: 1, saturation: 1, sharpness: 1, whiteBalanceAuto: true,
                       whiteBalance: 1, powerline: 1, backlightCompensation: 1,
                       zoom: zoom, pan: 0, tilt: 0, focusAuto: true, focus: 1)
    }
}
