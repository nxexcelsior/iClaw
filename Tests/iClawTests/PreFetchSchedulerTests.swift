import XCTest
@testable import iClawCore

private struct MockPreFetchTool: PreFetchable {
    func preFetchEntries() async -> [PreFetchEntry] {
        return [
            PreFetchEntry(
                cacheKey: "Test:test",
                label: "Test PreFetch",
                ttl: 60,
                toolName: "TestTool",
                fetch: { ToolIO(text: "Test", status: .ok) }
            )
        ]
    }
}

final class PreFetchSchedulerTests: XCTestCase {
    func testRegisterTool() async throws {
        let scheduler = PreFetchScheduler()
        await scheduler.registerTool(MockPreFetchTool())
        let count = await scheduler.registrationCount
        XCTAssertEqual(count, 1)
    }

    func testRegisterSingleEntry() async throws {
        let scheduler = PreFetchScheduler()
        let entry = PreFetchEntry(
            cacheKey: "Test:single",
            label: "Single PreFetch",
            ttl: 60,
            toolName: "SingleTool",
            fetch: { ToolIO(text: "Single", status: .ok) }
        )
        await scheduler.register(entry)
        let count = await scheduler.registrationCount
        XCTAssertEqual(count, 1)
    }
}
