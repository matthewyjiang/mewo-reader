import UIKit
import XCTest

/// App Store Connect rejects a build whose icon entries name files the bundle lacks (ITMS-90032),
/// and wants a 120x120 iPhone PNG for each alternate icon (ITMS-90890).
final class AppIconTests: XCTestCase {
    private var icons: [String: Any] {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleIcons") as? [String: Any] ?? [:]
    }

    /// MewoModeStore switches to this name.
    func testDeclaresTeddyAlternateIcon() {
        let alternates = icons["CFBundleAlternateIcons"] as? [String: Any] ?? [:]
        XCTAssertNotNil(alternates["Teddy"], "alternate icons: \(alternates.keys.sorted())")
    }

    func testEveryIconFileShipsAniPhonePNG() throws {
        let primary = icons["CFBundlePrimaryIcon"] as? [String: Any] ?? [:]
        let alternates = icons["CFBundleAlternateIcons"] as? [String: [String: Any]] ?? [:]
        let entries = [("primary", primary)] + alternates.sorted { $0.key < $1.key }.map { ($0.key, $0.value) }
        let bundle = Bundle.main.bundlePath
        let files = try FileManager.default.contentsOfDirectory(atPath: bundle)

        for (icon, entry) in entries {
            let names = entry["CFBundleIconFiles"] as? [String] ?? []
            XCTAssertFalse(names.isEmpty, "\(icon) lists no CFBundleIconFiles")
            for name in names {
                XCTAssertTrue(
                    files.contains { $0.hasPrefix(name) && $0.hasSuffix(".png") },
                    "\(icon): no PNG for \(name) in the app bundle"
                )
                let image = UIImage(contentsOfFile: "\(bundle)/\(name)60x60@2x.png")?.cgImage
                XCTAssertEqual(image?.width, 120, "\(icon): \(name)60x60@2x.png")
                XCTAssertEqual(image?.height, 120, "\(icon): \(name)60x60@2x.png")
            }
        }
    }
}
