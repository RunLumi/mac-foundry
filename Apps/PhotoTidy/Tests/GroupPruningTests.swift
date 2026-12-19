import Foundation
import XCTest
@testable import PhotoTidy

final class GroupPruningTests: XCTestCase {
    private func u(_ name: String) -> URL {
        URL(fileURLWithPath: "/synthetic/\(name).jpg")
    }

    func testRemovingOneOfThreeKeepsGroupWithTwo() {
        let groups: [(id: String, files: [URL])] = [
            (id: "g1", files: [u("a"), u("b"), u("c")]),
        ]
        let result = GroupPruning.remaining(groups, url: { $0 }, removing: [u("b")])
        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result.first?.id, "g1")
        XCTAssertEqual(result.first?.files, [u("a"), u("c")])
    }

    func testRemovingOneOfTwoDropsGroup() {
        let groups: [(id: String, files: [URL])] = [
            (id: "g1", files: [u("a"), u("b")]),
            (id: "g2", files: [u("c"), u("d")]),
        ]
        let result = GroupPruning.remaining(groups, url: { $0 }, removing: [u("a")])
        XCTAssertEqual(result.map(\.id), ["g2"])
        XCTAssertEqual(result.first?.files, [u("c"), u("d")])
    }

    func testUnknownURLLeavesGroupsUnchanged() {
        let groups: [(id: String, files: [URL])] = [
            (id: "g1", files: [u("a"), u("b")]),
            (id: "g2", files: [u("c"), u("d"), u("e")]),
        ]
        let result = GroupPruning.remaining(groups, url: { $0 }, removing: [u("nope")])
        XCTAssertEqual(result.map(\.id), ["g1", "g2"])
        XCTAssertEqual(result.map(\.files), [[u("a"), u("b")], [u("c"), u("d"), u("e")]])
    }

    func testSeveralRemovalsAcrossGroups() {
        let groups: [(id: String, files: [URL])] = [
            (id: "g1", files: [u("a"), u("b"), u("c")]),
            (id: "g2", files: [u("d"), u("e"), u("f")]),
            (id: "g3", files: [u("g"), u("h")]),
        ]
        let result = GroupPruning.remaining(
            groups,
            url: { $0 },
            removing: [u("a"), u("e"), u("g")]
        )
        // g1 keeps b,c; g2 keeps d,f; g3 drops below two files and is removed.
        XCTAssertEqual(result.map(\.id), ["g1", "g2"])
        XCTAssertEqual(result[0].files, [u("b"), u("c")])
        XCTAssertEqual(result[1].files, [u("d"), u("f")])
    }

    func testEmptyRemovedSetReturnsAllGroupsUnchanged() {
        let groups: [(id: String, files: [URL])] = [
            (id: "g1", files: [u("a"), u("b")]),
            (id: "g2", files: [u("c")]),
        ]
        let result = GroupPruning.remaining(groups, url: { $0 }, removing: [])
        XCTAssertEqual(result.map(\.id), ["g1", "g2"])
        XCTAssertEqual(result.map(\.files), [[u("a"), u("b")], [u("c")]])
    }

    func testOrderOfGroupsAndFilesIsPreserved() {
        let groups: [(id: String, files: [URL])] = [
            (id: "z", files: [u("3"), u("1"), u("2")]),
            (id: "a", files: [u("9"), u("8"), u("7")]),
        ]
        let result = GroupPruning.remaining(groups, url: { $0 }, removing: [u("1")])
        XCTAssertEqual(result.map(\.id), ["z", "a"])
        XCTAssertEqual(result[0].files, [u("3"), u("2")])
        XCTAssertEqual(result[1].files, [u("9"), u("8"), u("7")])
    }

    func testUsesCustomURLAccessor() {
        struct Item: Sendable, Equatable {
            let name: String
        }
        let groups: [(id: String, files: [Item])] = [
            (id: "g1", files: [Item(name: "a"), Item(name: "b"), Item(name: "c")]),
        ]
        let result = GroupPruning.remaining(
            groups,
            url: { URL(fileURLWithPath: "/synthetic/\($0.name).jpg") },
            removing: [u("c")]
        )
        XCTAssertEqual(result.first?.files, [Item(name: "a"), Item(name: "b")])
    }
}
