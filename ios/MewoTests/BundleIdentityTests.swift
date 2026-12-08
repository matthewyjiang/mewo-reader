import XCTest
@testable import Mewo

/// The App Store Connect record and TestFlight uploads are keyed to these IDs.
final class BundleIdentityTests: XCTestCase {
    func testAppBundleIdentifier() {
        XCTAssertEqual(Bundle.main.bundleIdentifier, "com.jianglabs.mewo")
    }

    func testTestBundleIdentifier() {
        XCTAssertEqual(Bundle(for: Self.self).bundleIdentifier, "com.jianglabs.mewo.tests")
    }

    /// Without this key every TestFlight build waits on the export compliance question.
    func testDeclaresNoNonExemptEncryption() {
        XCTAssertEqual(Bundle.main.object(forInfoDictionaryKey: "ITSAppUsesNonExemptEncryption") as? Bool, false)
    }
}
