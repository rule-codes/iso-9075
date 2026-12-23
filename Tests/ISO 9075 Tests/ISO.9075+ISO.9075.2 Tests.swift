import ISO_9075
import Testing

@Suite
struct `ISO.9075+ISO.9075.2 Tests` {

    @Test
    func `the old path names the type of part 2`() {
        #expect(ISO.`9075`.Fragment.self == ISO.`9075`.`2`.Fragment.self)
        #expect(ISO.`9075`.Value.self == ISO.`9075`.`2`.Value.self)
        #expect(ISO.`9075`.Value.Kind.self == ISO.`9075`.`2`.Value.Kind.self)
        #expect(ISO.`9075`.Rendering.self == ISO.`9075`.`2`.Rendering.self)
    }
}
