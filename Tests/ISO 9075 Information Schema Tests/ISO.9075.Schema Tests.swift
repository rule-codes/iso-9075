import ISO_9075_Information_Schema
import Testing

@Suite struct `ISO.9075.Schema Tests` {
    @Test func `tables keep the order of their names whatever order they are read in`() {
        let a = ISO.`9075`.Schema.Table(name: "b", columns: [])
        let b = ISO.`9075`.Schema.Table(name: "a", columns: [])
        #expect(ISO.`9075`.Schema(tables: [a, b]) == ISO.`9075`.Schema(tables: [b, a]))
        #expect(ISO.`9075`.Schema(tables: [a, b]).tables.map(\.name) == ["a", "b"])
    }

    @Test func `a schema prints a line per table and an indented line per column`() {
        let schema = ISO.`9075`.Schema(tables: [
            ISO.`9075`.Schema.Table(
                name: "apps",
                columns: [
                    ISO.`9075`.Schema.Column(name: "id", kind: .text, nullable: false),
                    ISO.`9075`.Schema.Column(name: "note", kind: .text, nullable: true),
                    ISO.`9075`.Schema.Column(name: "odd\"name", kind: nil, nullable: true),
                ]
            )
        ])
        #expect(schema.description == "TABLE \"apps\"\n  \"id\" TEXT NOT NULL\n  \"note\" TEXT\n  \"odd\"\"name\" UNKNOWN\n")
    }
}
