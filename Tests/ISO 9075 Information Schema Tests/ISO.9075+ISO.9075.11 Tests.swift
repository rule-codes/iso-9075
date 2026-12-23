import ISO_9075_Information_Schema
import Testing

@Suite
struct `ISO.9075+ISO.9075.11 Tests` {

    @Test
    func `the old path names the type of part 11`() {
        #expect(ISO.`9075`.Schema.self == ISO.`9075`.`11`.Schema.self)
        #expect(ISO.`9075`.Schema.Table.self == ISO.`9075`.`11`.Schema.Table.self)
    }
}
