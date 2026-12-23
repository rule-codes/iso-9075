import ISO_9075_Information_Schema
import Testing

@Suite struct `ISO.9075.Schema Tests` {
    @Test func `tables keep the order of their names whatever order they are read in`() {
        let a = ISO.`9075`.`11`.Schema.Table(name: "b", columns: [])
        let b = ISO.`9075`.`11`.Schema.Table(name: "a", columns: [])
        #expect(ISO.`9075`.`11`.Schema(tables: [a, b]) == ISO.`9075`.`11`.Schema(tables: [b, a]))
        #expect(ISO.`9075`.`11`.Schema(tables: [a, b]).tables.map(\.name) == ["a", "b"])
    }

    @Test func `rows of columns gather into their tables, each in the order of its rows`() {
        let z = ISO.`9075`.`11`.Schema.Column(name: "z", kind: .int, nullable: false)
        let a = ISO.`9075`.`11`.Schema.Column(name: "a", kind: .text, nullable: true)
        let schema = ISO.`9075`.`11`.Schema(columns: [(table: "b", column: z), (table: "a", column: a), (table: "b", column: a)])
        #expect(
            schema
                == ISO.`9075`.`11`.Schema(tables: [
                    ISO.`9075`.`11`.Schema.Table(name: "a", columns: [a]), ISO.`9075`.`11`.Schema.Table(name: "b", columns: [z, a]),
                ])
        )
    }

    @Test func `a schema prints a line per table and an indented line per column`() {
        let schema = ISO.`9075`.`11`.Schema(tables: [
            ISO.`9075`.`11`.Schema.Table(
                name: "apps",
                columns: [
                    ISO.`9075`.`11`.Schema.Column(name: "id", kind: .text, nullable: false),
                    ISO.`9075`.`11`.Schema.Column(name: "note", kind: .text, nullable: true),
                    ISO.`9075`.`11`.Schema.Column(name: "odd\"name", kind: nil, nullable: true),
                ]
            )
        ])
        #expect(schema.description == "TABLE \"apps\"\n  \"id\" TEXT NOT NULL\n  \"note\" TEXT\n  \"odd\"\"name\" UNKNOWN\n")
    }

    @Test func `a table alone prints without the line ending a schema adds`() {
        let id = ISO.`9075`.`11`.Schema.Column(name: "id", kind: .text, nullable: false)
        #expect(ISO.`9075`.`11`.Schema.Table(name: "apps", columns: [id]).description == "TABLE \"apps\"\n  \"id\" TEXT NOT NULL")
    }

    @Test func `tables are printed one after another, and no table is one empty line`() {
        let tables = ["b", "a"].map { ISO.`9075`.`11`.Schema.Table(name: $0, columns: []) }
        #expect(ISO.`9075`.`11`.Schema(tables: tables).description == "TABLE \"a\"\nTABLE \"b\"\n")
        #expect(ISO.`9075`.`11`.Schema(tables: []).description == "\n")
    }

    @Test(
        arguments: [
            (.bool, "BOOL"), (.int, "INT"), (.double, "DOUBLE"), (.text, "TEXT"), (.blob, "BLOB"), (.timestamp, "TIMESTAMP"),
            (.uuid, "UUID"), (.decimal, "DECIMAL"), (.json, "JSON"), (nil, "UNKNOWN"),
        ] as [(ISO.`9075`.`2`.Value.Kind?, String)]
    )
    func `a column prints the name of its kind`(_ kind: ISO.`9075`.`2`.Value.Kind?, _ text: String) {
        #expect(ISO.`9075`.`11`.Schema.Column(name: "c", kind: kind, nullable: true).description == "\"c\" \(text)")
    }
}
