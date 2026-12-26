import ISO_9075
import Testing

@Suite
struct `ISO.9075 Tests` {
    @Test
    func `the family's namespace is named by its number`() {
        #expect("\(ISO.`9075`.self)" == "`9075`")
    }
}
