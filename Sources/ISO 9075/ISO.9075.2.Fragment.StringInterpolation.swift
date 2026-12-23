extension ISO.`9075`.`2`.Fragment {
    public struct StringInterpolation: StringInterpolationProtocol {
        private var segments: [ISO.`9075`.`2`.Fragment.Segment] = []
        private var buffer = ""

        public init(literalCapacity: Int, interpolationCount: Int) {
            segments.reserveCapacity(interpolationCount + 1)
            buffer.reserveCapacity(literalCapacity)
        }
    }
}

extension ISO.`9075`.`2`.Fragment.StringInterpolation {
    var flushed: [ISO.`9075`.`2`.Fragment.Segment] {
        buffer.isEmpty ? segments : segments + [.sql(buffer)]
    }

    public mutating func appendLiteral(_ literal: String) {
        buffer.append(literal)
    }

    public mutating func appendSegment(_ segment: ISO.`9075`.`2`.Fragment.Segment) {
        switch segment {
        case .sql(let sql):
            buffer.append(sql)

        case .value, .identifier, .keyword:
            if !buffer.isEmpty {
                segments.append(.sql(buffer))
                buffer.removeAll(keepingCapacity: true)
            }
            segments.append(segment)
        }
    }

    public mutating func appendInterpolation(raw sql: String) {
        appendLiteral(sql)
    }

    public mutating func appendInterpolation(raw sql: some LosslessStringConvertible) {
        appendLiteral(sql.description)
    }

    public mutating func appendInterpolation(quote name: String) {
        appendLiteral(ISO.`9075`.`2`.Identifier(name).delimited)
    }

    public mutating func appendInterpolation(text: String) {
        appendLiteral(ISO.`9075`.`2`.quoted(text, by: "'"))
    }

    public mutating func appendInterpolation(_ value: ISO.`9075`.`2`.Value) {
        appendSegment(.value(value))
    }

    public mutating func appendInterpolation(_ identifier: ISO.`9075`.`2`.Identifier) {
        appendSegment(.identifier(identifier))
    }

    public mutating func appendInterpolation(_ keyword: ISO.`9075`.`2`.Keyword) {
        appendSegment(.keyword(keyword))
    }

    public mutating func appendInterpolation(_ fragment: ISO.`9075`.`2`.Fragment) {
        for segment in fragment.segments {
            appendSegment(segment)
        }
    }
}

extension ISO.`9075`.`2`.Fragment.StringInterpolation: Swift.Sendable {}
extension ISO.`9075`.`2`.Fragment.StringInterpolation: Swift.Equatable {}
extension ISO.`9075`.`2`.Fragment.StringInterpolation: Swift.Hashable {}
