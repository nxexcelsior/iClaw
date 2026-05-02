import Foundation
@testable import iClawCore

func test() async {
    let scheduler = PreFetchScheduler()
    let entry = PreFetchEntry(
        cacheKey: "Test",
        label: "Test",
        ttl: 60,
        toolName: "Test",
        fetch: { ToolIO(text: "Test") }
    )
    await scheduler.register(entry)
    let count = await scheduler.registrationCount
}
