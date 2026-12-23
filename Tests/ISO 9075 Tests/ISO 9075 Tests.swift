import Byte
import ISO_9075
import Testing
import Time

struct Positional: ISO.`9075`.`2`.Dialect {
    func placeholder(_ position: Ordinal) -> String { "?" }
}

struct Numbered: ISO.`9075`.`2`.Dialect {
    func placeholder(_ position: Ordinal) -> String { "$\(position)" }
}

enum `ISO 9075 Tests` {}

extension `ISO 9075 Tests` {
    @Suite struct `Rendering a fragment` {
        let fragment: ISO.`9075`.`2`.Fragment =
            "SELECT \(quote: "title") FROM \(ISO.`9075`.`2`.Identifier("reminders")) WHERE \(quote: "isCompleted") = \(.bool(true)) AND \(quote: "title") <> \(.text("Taxes"))"

        @Test func `values become placeholders in order, per the dialect`() throws {
            #expect(
                try Positional().render(fragment)
                    == ISO.`9075`.`2`.Rendering(
                        sql: #"SELECT "title" FROM "reminders" WHERE "isCompleted" = ? AND "title" <> ?"#,
                        values: [.bool(true), .text("Taxes")]
                    )
            )
            #expect(try Numbered().render(fragment).sql == #"SELECT "title" FROM "reminders" WHERE "isCompleted" = $1 AND "title" <> $2"#)
        }

        @Test func `inlining writes each value as a standard literal`() throws {
            #expect(try Positional().inline(fragment) == #"SELECT "title" FROM "reminders" WHERE "isCompleted" = TRUE AND "title" <> 'Taxes'"#)
        }

        @Test func `an invalid value cannot be inlined`() {
            #expect(throws: ISO.`9075`.`2`.Value.Failure("unencodable")) {
                try Positional().inline("SELECT \(.invalid(ISO.`9075`.`2`.Value.Failure("unencodable")))")
            }
        }

        @Test func `an invalid value cannot be rendered`() {
            #expect(throws: ISO.`9075`.`2`.Value.Failure("unencodable")) {
                try Positional().render("SELECT \(.invalid(ISO.`9075`.`2`.Value.Failure("unencodable")))")
            }
        }

        @Test func `an array holding an invalid value cannot be rendered`() {
            #expect(throws: ISO.`9075`.`2`.Value.Failure("unencodable")) {
                try Positional().render("SELECT \(.array([.int(1), .invalid(ISO.`9075`.`2`.Value.Failure("unencodable"))], of: .int))")
            }
        }

        @Test func `the dialect defaults are the standard's`() {
            #expect(Numbered().defaultPrimaryKey == "DEFAULT")
        }
    }
}

extension `ISO 9075 Tests` {
    @Suite struct `Delimited identifiers and literals` {
        @Test func `a delimiter inside an identifier is doubled`() {
            #expect(ISO.`9075`.`2`.Identifier(#"the "best" table"#).delimited == #""the ""best"" table""#)
        }

        @Test func `a quote inside a character literal is doubled`() {
            #expect(ISO.`9075`.`2`.Literal.character("it's") == "'it''s'")
        }

        @Test func `a binary literal is hexadecimal`() {
            #expect(ISO.`9075`.`2`.Literal.binary([Byte(0x00), Byte(0xAB), Byte(0x0F)]) == "X'00AB0F'")
        }

        @Test func `fragments join with a separator`() throws {
            let joined = [ISO.`9075`.`2`.Fragment("a"), "b", "c"].joined(separator: ", ")
            #expect(try Positional().render(joined).sql == "a, b, c")
        }
    }
}

extension `ISO 9075 Tests` {
    @Suite struct `Timestamp literals` {
        @Test func `the epoch is midnight, the first of January 1970`() throws {
            #expect(try ISO.`9075`.`2`.Literal.timestamp(Time.Instant(secondsSinceUnixEpoch: 0)) == "1970-01-01 00:00:00.000")
        }

        @Test func `a leap day keeps its milliseconds`() throws {
            #expect(try ISO.`9075`.`2`.Literal.timestamp(Time.Instant(secondsSinceUnixEpoch: 951_827_696, nanosecondFraction: 123_456_789)) == "2000-02-29 12:34:56.123")
        }

        @Test func `a timestamp literal reads back as its instant`() throws {
            let instant = try Time.Instant(secondsSinceUnixEpoch: 951_827_696, nanosecondFraction: 123_000_000)
            #expect(try ISO.`9075`.`2`.Literal.instant("2000-02-29 12:34:56.123") == instant)
            #expect(try ISO.`9075`.`2`.Literal.instant("2000-02-29T12:34:56.123") == instant)
            #expect(try ISO.`9075`.`2`.Literal.instant("1970-01-01 00:00:00") == Time.Instant(secondsSinceUnixEpoch: 0))
        }

        @Test func `text that is not a timestamp is refused`() {
            #expect(throws: ISO.`9075`.`2`.Value.Failure.self) { try ISO.`9075`.`2`.Literal.instant("yesterday") }
        }

        @Test(arguments: [
            "2000-02-29 24:00:00",
            "2000-02-29 23:60:00",
            "2000-02-29 23:59:60",
            "2000-02-29 -1:00:00",
            "+2000-02-29 12:34:56",
            "2000-02-29 +1:00:00",
            "2000-02-29 12:34:56.123 7",
            "2000-02-29 12:34",
            "2000-02-29 1\u{0662}:34:56",
            "2000-02-29 12:34:56.12x",
            "2000-02-29 99999999999999999:00:00",
            "99999999999999-01-01 00:00:00",
        ])
        func `a timestamp with an out-of-range, signed, non-digit or extra field is refused`(_ text: String) {
            #expect(throws: ISO.`9075`.`2`.Value.Failure.self) { try ISO.`9075`.`2`.Literal.instant(text) }
        }

        @Test func `the last second of a day and a nine-digit fraction read back`() throws {
            #expect(try ISO.`9075`.`2`.Literal.instant("1970-01-01 23:59:59.999999999") == Time.Instant(secondsSinceUnixEpoch: 86_399, nanosecondFraction: 999_999_999))
        }

        @Test func `an instant before the epoch counts back`() throws {
            #expect(try ISO.`9075`.`2`.Literal.timestamp(Time.Instant(secondsSinceUnixEpoch: -1)) == "1969-12-31 23:59:59.000")
        }
    }
}

extension `ISO 9075 Tests` {
    @Suite struct `Debug descriptions` {
        @Test func `a fragment describes itself with its values inlined`() {
            let fragment: ISO.`9075`.`2`.Fragment = "SELECT \(ISO.`9075`.`2`.Identifier("title")) WHERE \(quote: "id") = \(.int(1)) AND \(quote: "tags") = \(.array([.text("a"), .null], of: .text))"
            #expect(fragment.debugDescription == #"SELECT "title" WHERE "id" = 1 AND "tags" = ARRAY['a', NULL]"#)
        }
    }
}

struct Engine: ISO.`9075`.`2`.Dialect {
    func placeholder(_ position: Ordinal) -> String { "?" }
    var defaultPrimaryKey: String { "NULL" }
    var jsonBooleanOpen: String { "json(CASE " }
    var jsonBooleanClose: String { " WHEN 0 THEN 'false' WHEN 1 THEN 'true' END)" }
    var unboundedLimit: String { "-1" }
    var roundOpen: String { "CAST(" }
    var roundClose: String { " AS DOUBLE PRECISION)" }
    var roundOperandOpen: String { "CAST(" }
    var roundOperandClose: String { " AS NUMERIC)" }
    var roundPrecisionOpen: String { "CAST(" }
    var roundPrecisionClose: String { " AS INTEGER)" }
    var binaryLargeObject: String { "BYTEA" }
    var hold: String { "" }
}

extension `ISO 9075 Tests` {
    @Suite struct `Keywords` {
        let fragment: ISO.`9075`.`2`.Fragment = "VALUES (\(ISO.`9075`.`2`.Keyword.defaultPrimaryKey), \(.text("Taxes")))"

        @Test func `a dialect spells each keyword when it renders`() throws {
            #expect(try Engine().render(fragment).sql == "VALUES (NULL, ?)")
        }

        @Test func `the standard spelling is the default`() throws {
            #expect(try Positional().inline(fragment) == "VALUES (DEFAULT, 'Taxes')")
            #expect(fragment.debugDescription == "VALUES (DEFAULT, 'Taxes')")
        }
    }
}

extension `ISO 9075 Tests` {
    @Suite struct `JSON booleans` {
        let fragment: ISO.`9075`.`2`.Fragment = "\(ISO.`9075`.`2`.Keyword.jsonBooleanOpen)\(quote: "isDone")\(ISO.`9075`.`2`.Keyword.jsonBooleanClose)"

        @Test func `the standard passes a boolean through`() {
            #expect(fragment.debugDescription == #""isDone""#)
        }

        @Test func `a dialect without booleans converts one`() throws {
            #expect(try Engine().render(fragment).sql == #"json(CASE "isDone" WHEN 0 THEN 'false' WHEN 1 THEN 'true' END)"#)
        }
    }
}

extension `ISO 9075 Tests` {
    @Suite struct `Unbounded limits` {
        let fragment: ISO.`9075`.`2`.Fragment = "LIMIT \(ISO.`9075`.`2`.Keyword.unboundedLimit) OFFSET \(.int(10))"

        @Test func `the standard spells an unbounded limit ALL`() throws {
            #expect(try Positional().render(fragment).sql == "LIMIT ALL OFFSET ?")
            #expect(fragment.debugDescription == "LIMIT ALL OFFSET 10")
        }

        @Test func `a dialect spells its own unbounded limit`() throws {
            #expect(try Engine().render(fragment).sql == "LIMIT -1 OFFSET ?")
        }
    }
}

extension `ISO 9075 Tests` {
    @Suite struct `Held rows` {
        let fragment: ISO.`9075`.`2`.Fragment = "SELECT \(quote: "id") FROM \(quote: "accounts")\(ISO.`9075`.`2`.Keyword.hold)"

        @Test func `the standard holds the rows of a select FOR UPDATE`() throws {
            #expect(try Positional().render(fragment).sql == #"SELECT "id" FROM "accounts" FOR UPDATE"#)
            #expect(fragment.debugDescription == #"SELECT "id" FROM "accounts" FOR UPDATE"#)
        }

        @Test func `a dialect whose write transaction holds every row spells nothing`() throws {
            #expect(try Engine().render(fragment).sql == #"SELECT "id" FROM "accounts""#)
        }
    }
}

extension `ISO 9075 Tests` {
    @Suite struct `Binary large objects` {
        let fragment: ISO.`9075`.`2`.Fragment = "CREATE TABLE \(quote: "files") (\(quote: "bytes") \(ISO.`9075`.`2`.Keyword.binaryLargeObject))"

        @Test func `the standard spells the type BLOB`() throws {
            #expect(try Positional().render(fragment).sql == #"CREATE TABLE "files" ("bytes" BLOB)"#)
        }

        @Test func `a dialect spells its own binary large object type`() throws {
            #expect(try Engine().render(fragment).sql == #"CREATE TABLE "files" ("bytes" BYTEA)"#)
        }
    }
}

extension `ISO 9075 Tests` {
    @Suite struct `Identity columns` {
        @Test func `the standard spells a column the engine numbers as a generated identity`() throws {
            let fragment: ISO.`9075`.`2`.Fragment = "CREATE TABLE \(quote: "rows") (\(quote: "number") \(ISO.`9075`.`2`.Keyword.identity) PRIMARY KEY)"
            #expect(try Positional().render(fragment).sql == #"CREATE TABLE "rows" ("number" BIGINT GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY)"#)
        }
    }
}

extension `ISO 9075 Tests` {
    @Suite struct `Rounding` {
        let fragment: ISO.`9075`.`2`.Fragment =
            "\(ISO.`9075`.`2`.Keyword.roundOpen)round(\(ISO.`9075`.`2`.Keyword.roundOperandOpen)\(quote: "value")\(ISO.`9075`.`2`.Keyword.roundOperandClose), \(ISO.`9075`.`2`.Keyword.roundPrecisionOpen)\(.int(2))\(ISO.`9075`.`2`.Keyword.roundPrecisionClose))\(ISO.`9075`.`2`.Keyword.roundClose)"

        @Test func `the standard rounds the operand as it is`() throws {
            #expect(try Positional().render(fragment).sql == #"round("value", ?)"#)
        }

        @Test func `a dialect converts the operand, the precision and the result`() throws {
            #expect(try Engine().render(fragment).sql == #"CAST(round(CAST("value" AS NUMERIC), CAST(? AS INTEGER)) AS DOUBLE PRECISION)"#)
        }
    }
}

extension `ISO 9075 Tests` {
    @Suite struct `Arrays` {
        @Test func `an array carries its element kind`() {
            #expect(ISO.`9075`.`2`.Value.array([], of: .int) != ISO.`9075`.`2`.Value.array([], of: .text))
        }

        @Test func `an empty array is an empty standard literal`() throws {
            #expect(try ISO.`9075`.`2`.Value.array([], of: .int).literal == "ARRAY[]")
        }
    }
}

extension `ISO 9075 Tests` {
    @Suite struct `Composing fragments` {
        let condition: ISO.`9075`.`2`.Fragment = "\(quote: "id") = \(.int(1))"

        @Test func `raw text is written as it is, and quoted text as a character literal`() throws {
            let fragment: ISO.`9075`.`2`.Fragment = "SELECT \(raw: "count(*)"), \(raw: 3), \(text: "it's")"
            #expect(try Positional().render(fragment) == ISO.`9075`.`2`.Rendering(sql: "SELECT count(*), 3, 'it''s'", values: []))
        }

        @Test func `a fragment inside a fragment keeps its values bound, in order`() throws {
            let fragment: ISO.`9075`.`2`.Fragment = "SELECT \(.text("a")) WHERE \(condition) AND \(condition)"
            #expect(
                try Numbered().render(fragment)
                    == ISO.`9075`.`2`.Rendering(sql: #"SELECT $1 WHERE "id" = $2 AND "id" = $3"#, values: [.text("a"), .int(1), .int(1)])
            )
        }

        @Test func `adding two fragments renders one after the other`() throws {
            var fragment = ISO.`9075`.`2`.Fragment(quote: "a") + " WHERE "
            fragment += condition
            #expect(try Positional().render(fragment) == ISO.`9075`.`2`.Rendering(sql: #""a" WHERE "id" = ?"#, values: [.int(1)]))
        }

        @Test func `a fragment is empty when it has no text, value, identifier or keyword`() {
            #expect(ISO.`9075`.`2`.Fragment().isEmpty)
            #expect((ISO.`9075`.`2`.Fragment("") + "").isEmpty)
            #expect(!condition.isEmpty)
            #expect(!ISO.`9075`.`2`.Fragment(segments: [.value(.null)]).isEmpty)
            #expect([ISO.`9075`.`2`.Fragment]().joined(separator: ", ").isEmpty)
        }
    }
}

extension `ISO 9075 Tests` {
    @Suite struct `Standard spellings` {
        @Test(
            arguments: [
                ("\(ISO.`9075`.`2`.Keyword.jsonBooleanOpen)a\(ISO.`9075`.`2`.Keyword.jsonBooleanClose)", "a"),
                ("a \(ISO.`9075`.`2`.Keyword.caseInsensitiveLike) b", "a LIKE b"),
                ("\(ISO.`9075`.`2`.Keyword.caseFoldOpen)a\(ISO.`9075`.`2`.Keyword.caseFoldClose)", "LOWER(a)"),
                ("\(ISO.`9075`.`2`.Keyword.dayStartOpen)a\(ISO.`9075`.`2`.Keyword.dayStartClose)", "CAST(CAST(a AS DATE) AS TIMESTAMP)"),
                (
                    "\(ISO.`9075`.`2`.Keyword.dayAddOpen)a\(ISO.`9075`.`2`.Keyword.dayAddSeparator)7\(ISO.`9075`.`2`.Keyword.dayAddClose)",
                    "(a + 7 * INTERVAL '1' DAY)"
                ),
            ] as [(ISO.`9075`.`2`.Fragment, String)]
        )
        func `a dialect that spells nothing of its own writes the standard's expression`(_ fragment: ISO.`9075`.`2`.Fragment, _ sql: String) throws {
            #expect(try Positional().render(fragment).sql == sql)
        }
    }
}

extension `ISO 9075 Tests` {
    @Suite struct `Values as literals` {
        @Test(
            arguments: [
                (.null, "NULL"),
                (.bool(false), "FALSE"),
                (.int(-7), "-7"),
                (.double(1.5), "1.5"),
                (.decimal("12.50"), "12.50"),
                (.text("it's"), "'it''s'"),
                (.blob([Byte(0xAB)]), "X'AB'"),
                (.json([Byte](utf8: #"{"a":"it's"}"#)), #"'{"a":"it''s"}'"#),
                (.timestamp(Time.Instant(secondsSinceUnixEpoch: 0)), "TIMESTAMP '1970-01-01 00:00:00.000'"),
                (.array([.int(1), .bool(true)], of: .int), "ARRAY[1, TRUE]"),
            ] as [(ISO.`9075`.`2`.Value, String)]
        )
        func `each kind of value has its standard literal`(_ value: ISO.`9075`.`2`.Value, _ literal: String) throws {
            #expect(try value.literal == literal)
        }

        @Test func `a failure made from an error says what the error says`() {
            struct Refusal: Swift.Error, CustomStringConvertible { let description = "no such encoding" }
            #expect(ISO.`9075`.`2`.Value.Failure(Refusal()).description == "no such encoding")
        }
    }
}
