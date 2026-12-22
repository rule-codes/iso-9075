extension ISO.`9075` {
    public protocol Dialect: Sendable {
        func placeholder(_ position: Ordinal) -> String
        func literal(_ value: Value) throws(Value.Failure) -> String
        var defaultPrimaryKey: String { get }
        var jsonBooleanOpen: String { get }
        var jsonBooleanClose: String { get }
        var unboundedLimit: String { get }
        var roundOpen: String { get }
        var roundClose: String { get }
        var roundOperandOpen: String { get }
        var roundOperandClose: String { get }
        var roundPrecisionOpen: String { get }
        var roundPrecisionClose: String { get }
        var binaryLargeObject: String { get }
        var caseInsensitiveLike: String { get }
        var caseFoldOpen: String { get }
        var caseFoldClose: String { get }
        var identity: String { get }
        var dayStartOpen: String { get }
        var dayStartClose: String { get }
        var dayAddOpen: String { get }
        var dayAddSeparator: String { get }
        var dayAddClose: String { get }
        var hold: String { get }
    }

}

extension ISO.`9075`.Dialect {
    public var defaultPrimaryKey: String { ISO.`9075`.Keyword.defaultPrimaryKey.standard }

    public var jsonBooleanOpen: String { ISO.`9075`.Keyword.jsonBooleanOpen.standard }

    public var jsonBooleanClose: String { ISO.`9075`.Keyword.jsonBooleanClose.standard }

    public var unboundedLimit: String { ISO.`9075`.Keyword.unboundedLimit.standard }

    public var roundOpen: String { ISO.`9075`.Keyword.roundOpen.standard }

    public var roundClose: String { ISO.`9075`.Keyword.roundClose.standard }

    public var roundOperandOpen: String { ISO.`9075`.Keyword.roundOperandOpen.standard }

    public var roundOperandClose: String { ISO.`9075`.Keyword.roundOperandClose.standard }

    public var roundPrecisionOpen: String { ISO.`9075`.Keyword.roundPrecisionOpen.standard }

    public var roundPrecisionClose: String { ISO.`9075`.Keyword.roundPrecisionClose.standard }

    public var binaryLargeObject: String { ISO.`9075`.Keyword.binaryLargeObject.standard }

    public var caseInsensitiveLike: String { ISO.`9075`.Keyword.caseInsensitiveLike.standard }

    public var caseFoldOpen: String { ISO.`9075`.Keyword.caseFoldOpen.standard }

    public var caseFoldClose: String { ISO.`9075`.Keyword.caseFoldClose.standard }

    public var identity: String { ISO.`9075`.Keyword.identity.standard }

    public var dayStartOpen: String { ISO.`9075`.Keyword.dayStartOpen.standard }

    public var dayStartClose: String { ISO.`9075`.Keyword.dayStartClose.standard }

    public var dayAddOpen: String { ISO.`9075`.Keyword.dayAddOpen.standard }

    public var dayAddSeparator: String { ISO.`9075`.Keyword.dayAddSeparator.standard }

    public var dayAddClose: String { ISO.`9075`.Keyword.dayAddClose.standard }

    public var hold: String { ISO.`9075`.Keyword.hold.standard }

    public func spelling(_ keyword: ISO.`9075`.Keyword) -> String {
        switch keyword {
        case .defaultPrimaryKey: defaultPrimaryKey
        case .jsonBooleanOpen: jsonBooleanOpen
        case .jsonBooleanClose: jsonBooleanClose
        case .unboundedLimit: unboundedLimit
        case .roundOpen: roundOpen
        case .roundClose: roundClose
        case .roundOperandOpen: roundOperandOpen
        case .roundOperandClose: roundOperandClose
        case .roundPrecisionOpen: roundPrecisionOpen
        case .roundPrecisionClose: roundPrecisionClose
        case .binaryLargeObject: binaryLargeObject
        case .caseInsensitiveLike: caseInsensitiveLike
        case .caseFoldOpen: caseFoldOpen
        case .caseFoldClose: caseFoldClose
        case .identity: identity
        case .dayStartOpen: dayStartOpen
        case .dayStartClose: dayStartClose
        case .dayAddOpen: dayAddOpen
        case .dayAddSeparator: dayAddSeparator
        case .dayAddClose: dayAddClose
        case .hold: hold
        }
    }

    public func literal(_ value: ISO.`9075`.Value) throws(ISO.`9075`.Value.Failure) -> String {
        try value.literal
    }

    public func render(_ fragment: ISO.`9075`.Fragment) throws(ISO.`9075`.Value.Failure) -> ISO.`9075`.Rendering {
        var sql = ""
        var values: [ISO.`9075`.Value] = []
        for segment in fragment.segments {
            switch segment {
            case .sql(let text):
                sql.append(text)

            case .identifier(let identifier):
                sql.append(identifier.delimited)

            case .value(let value):
                values.append(try value.bindable)
                sql.append(placeholder(Ordinal(UInt(values.count))))

            case .keyword(let keyword):
                sql.append(spelling(keyword))
            }
        }
        return ISO.`9075`.Rendering(sql: sql, values: values)
    }

    public func inline(_ fragment: ISO.`9075`.Fragment) throws(ISO.`9075`.Value.Failure) -> String {
        var sql = ""
        for segment in fragment.segments {
            switch segment {
            case .sql(let text): sql.append(text)
            case .identifier(let identifier): sql.append(identifier.delimited)
            case .value(let value): sql.append(try literal(value))
            case .keyword(let keyword): sql.append(spelling(keyword))
            }
        }
        return sql
    }
}
