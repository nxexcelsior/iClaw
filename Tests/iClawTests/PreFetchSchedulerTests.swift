import XCTest
@testable import iClawCore

final class PreFetchSchedulerTests: XCTestCase {

    struct MockPreFetchableTool: PreFetchable {
        func preFetchEntries() async -> [PreFetchEntry] {
            return [
                PreFetchEntry(
                    cacheKey: "mock:1",
                    label: "Mock Entry 1",
                    ttl: 3600,
                    toolName: "MockTool",
                    fetch: {
                        return ToolIO(text: "Mock Data 1")
                    }
                ),
                PreFetchEntry(
                    cacheKey: "mock:2",
                    label: "Mock Entry 2",
                    ttl: 1800,
                    toolName: "MockTool",
                    fetch: {
                        return ToolIO(text: "Mock Data 2")
                    }
                )
            ]
        }
    }

    func testRegisterTool() async {
        let scheduler = PreFetchScheduler()
        let tool = MockPreFetchableTool()

        // Initial state should be 0
        var count = await scheduler.registrationCount
        XCTAssertEqual(count, 0)

        // Register the tool
        await scheduler.registerTool(tool)

        // The mock tool returns 2 entries, so the count should be 2
        count = await scheduler.registrationCount
        XCTAssertEqual(count, 2)
    }

    func testRegisterEntry() async {
        let scheduler = PreFetchScheduler()

        let entry = PreFetchEntry(
            cacheKey: "mock:single",
            label: "Mock Single Entry",
            ttl: 60,
            toolName: "MockTool",
            fetch: {
                return ToolIO(text: "Single Data")
            }
        )

        // Initial state should be 0
        var count = await scheduler.registrationCount
        XCTAssertEqual(count, 0)

        // Register the single entry
        await scheduler.register(entry)

        // The count should be 1
        count = await scheduler.registrationCount
        XCTAssertEqual(count, 1)
    }
}
