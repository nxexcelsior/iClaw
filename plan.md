1. **Create `Tests/iClawTests/PreFetchSchedulerTests.swift`**
    - The file will import `XCTest` and `@testable import iClawCore`.
    - Create a test case class `PreFetchSchedulerTests: XCTestCase`.
    - Use `TestLocationSetup.install()` and `await ScratchpadCache.shared.reset()` in `setUp`.
    - Create a mock conforming to `PreFetchable`.
    - Test `registerTool(_:)` method to ensure it correctly appends `PreFetchEntry` items.
    - Test `register(_:)` method to ensure it directly appends a `PreFetchEntry`.
    - Verify `registrationCount` matches expectations after registration.
2. **Review and Update Tests Locally**
    - Review `PreFetchSchedulerTests.swift` and ensure there are no syntax or compilation issues.
    - Due to memory constraints where testing locally in Linux might not work (missing Swift toolchain), ensure code passes visual review carefully.
3. **Complete pre-commit steps**
    - Call `pre_commit_instructions` tool to complete pre-commit verifications, reviews, and reflections.
4. **Submit PR**
    - Call `submit` to push changes to a branch and submit the PR with required descriptions.
