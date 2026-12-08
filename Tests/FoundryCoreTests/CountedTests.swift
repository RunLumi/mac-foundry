import Testing
@testable import FoundryCore

@Test func countedUsesSingularOnlyForOne() {
    #expect(counted(1, "page") == "1 page")
    #expect(counted(0, "page") == "0 pages")
    #expect(counted(12, "exhibit") == "12 exhibits")
    #expect(counted(1, "entry", "entries") == "1 entry")
    #expect(counted(3, "entry", "entries") == "3 entries")
    #expect(counted(1_250, "row") == "1,250 rows")
}
