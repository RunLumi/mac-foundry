import Foundation
import XCTest

final class QuietWebRuleTests: XCTestCase {
    private struct Pack {
        let name: String
        let ruleFile: String
        let expectedDomains: Set<String>
    }

    private var appRoot: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
    }

    func testBothRuleListsAreScopedStaticCSSHidingRules() throws {
        let packs = [
            Pack(
                name: "YouTube",
                ruleFile: "Blocker/Resources/blockerList.json",
                expectedDomains: ["youtube.com", "www.youtube.com", "m.youtube.com"]
            ),
            Pack(
                name: "Social shortcuts",
                ruleFile: "SocialBlocker/Resources/blockerList.json",
                expectedDomains: [
                    "instagram.com", "www.instagram.com",
                    "x.com", "www.x.com", "twitter.com", "www.twitter.com",
                    "reddit.com", "www.reddit.com"
                ]
            )
        ]

        for pack in packs {
            let file = appRoot.appendingPathComponent(pack.ruleFile)
            let data = try Data(contentsOf: file)
            let object = try JSONSerialization.jsonObject(with: data)
            let rules = try XCTUnwrap(object as? [[String: Any]], "\(pack.name) rules must be a JSON array of objects")
            XCTAssertFalse(rules.isEmpty, "\(pack.name) must contain at least one rule")

            var observedDomains = Set<String>()
            for (index, rule) in rules.enumerated() {
                XCTAssertEqual(Set(rule.keys), Set(["trigger", "action"]), "\(pack.name) rule \(index) has unexpected fields")

                let trigger = try XCTUnwrap(rule["trigger"] as? [String: Any])
                XCTAssertEqual(trigger["url-filter"] as? String, ".*", "\(pack.name) rule \(index) uses the broad URL pattern with domain scope")
                XCTAssertEqual(Set(trigger.keys), Set(["url-filter", "if-domain"]), "\(pack.name) rule \(index) must be domain-scoped")
                let domains = try XCTUnwrap(trigger["if-domain"] as? [String])
                XCTAssertFalse(domains.isEmpty)
                XCTAssertTrue(domains.allSatisfy { !$0.isEmpty && !$0.contains("*") })
                observedDomains.formUnion(domains)

                let action = try XCTUnwrap(rule["action"] as? [String: Any])
                XCTAssertEqual(Set(action.keys), Set(["type", "selector"]))
                XCTAssertEqual(action["type"] as? String, "css-display-none", "\(pack.name) must hide selected links/elements without blocking requests")
                let selector = try XCTUnwrap(action["selector"] as? String)
                XCTAssertFalse(selector.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                XCTAssertFalse(selector.contains("\n"))
            }

            XCTAssertEqual(observedDomains, pack.expectedDomains, "\(pack.name) domain scope changed; update the product contract and tests together")
        }
    }

    func testHostIdentifiersManifestsAndEntitlementsMatchTheTwoPacks() throws {
        let project = try String(contentsOf: appRoot.appendingPathComponent("project.yml"), encoding: .utf8)
        let hostSource = try String(contentsOf: appRoot.appendingPathComponent("Sources/RulePack.swift"), encoding: .utf8)
        let packs: [(identifier: String, infoPath: String, entitlementPath: String, resourcePath: String)] = [
            (
                "com.runlumi.quietweb.blocker",
                "Blocker/Info.plist",
                "Blocker/Blocker.entitlements",
                "Blocker/Resources/blockerList.json"
            ),
            (
                "com.runlumi.quietweb.socialblocker",
                "SocialBlocker/Info.plist",
                "SocialBlocker/Blocker.entitlements",
                "SocialBlocker/Resources/blockerList.json"
            )
        ]

        XCTAssertEqual(Set(packs.map(\.identifier)).count, packs.count)
        for pack in packs {
            XCTAssertTrue(project.contains(pack.identifier))
            XCTAssertTrue(hostSource.contains(pack.identifier))
            let resourceDirectory = pack.resourcePath.split(separator: "/").dropLast().joined(separator: "/")
            XCTAssertTrue(project.contains("path: \(resourceDirectory)"))
            XCTAssertTrue(FileManager.default.fileExists(atPath: appRoot.appendingPathComponent(pack.resourcePath).path))

            let info = try propertyList(at: pack.infoPath)
            let safariExtension = try XCTUnwrap(info["NSExtension"] as? [String: Any])
            XCTAssertEqual(safariExtension["NSExtensionPointIdentifier"] as? String, "com.apple.Safari.content-blocker")
            XCTAssertTrue((safariExtension["NSExtensionPrincipalClass"] as? String)?.hasSuffix(".RequestHandler") == true)

            let entitlements = try propertyList(at: pack.entitlementPath)
            XCTAssertEqual(entitlements["com.apple.security.app-sandbox"] as? Bool, true)
            XCTAssertNil(entitlements["com.apple.security.network.client"])
            XCTAssertNil(entitlements["com.apple.security.network.server"])
            XCTAssertNil(entitlements["com.apple.security.application-groups"])
        }

        let hostEntitlements = try propertyList(at: "App.entitlements")
        XCTAssertEqual(hostEntitlements["com.apple.security.app-sandbox"] as? Bool, true)
        // The host app sends anonymous usage statistics (TelemetryKit, ADR 0005), so it needs network.client.
        // The two content-blocker extensions above must stay without any network entitlement.
        XCTAssertEqual(hostEntitlements["com.apple.security.network.client"] as? Bool, true)
        XCTAssertNil(hostEntitlements["com.apple.security.network.server"])
        XCTAssertNil(hostEntitlements["com.apple.security.application-groups"])
    }

    private func propertyList(at path: String) throws -> [String: Any] {
        let data = try Data(contentsOf: appRoot.appendingPathComponent(path))
        let object = try PropertyListSerialization.propertyList(from: data, format: nil)
        return try XCTUnwrap(object as? [String: Any], "\(path) must be a dictionary plist")
    }
}
