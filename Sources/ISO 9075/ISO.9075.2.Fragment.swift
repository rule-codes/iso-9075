extension ISO.`9075`.`2` {
    public struct Fragment: Hashable, Sendable {
        public var segments: [Segment]

        public init() {
            self.segments = []
        }

        public init(segments: [Segment]) {
            self.segments = segments
        }

        public init(_ sql: String) {
            self.segments = [.sql(sql)]
        }

        public init(quote name: String) {
            self.segments = [.sql(Identifier(name).delimited)]
        }
    }
}

extension ISO.`9075`.`2`.Fragment {
    public var isEmpty: Bool {
        segments.allSatisfy { segment in
            switch segment {
            case .sql(let sql): sql.isEmpty
            case .value, .identifier, .keyword: false
            }
        }
    }

    public mutating func append(_ other: Self) {
        segments.append(contentsOf: other.segments)
    }

    public static func += (lhs: inout Self, rhs: Self) {
        lhs.append(rhs)
    }

    public static func + (lhs: Self, rhs: Self) -> Self {
        Self(segments: lhs.segments + rhs.segments)
    }
}

extension [ISO.`9075`.`2`.Fragment] {
    public func joined(separator: ISO.`9075`.`2`.Fragment = ISO.`9075`.`2`.Fragment()) -> ISO.`9075`.`2`.Fragment {
        guard var joined = first else { return ISO.`9075`.`2`.Fragment() }
        for fragment in dropFirst() {
            joined.append(separator)
            joined.append(fragment)
        }
        return joined
    }
}

extension ISO.`9075`.`2`.Fragment: ExpressibleByStringInterpolation {
    public init(stringLiteral value: String) {
        self.init(value)
    }

    public init(stringInterpolation: StringInterpolation) {
        self.init(segments: stringInterpolation.flushed)
    }
}

extension ISO.`9075`.`2`.Fragment: CustomDebugStringConvertible {
    public var debugDescription: String {
        segments.map { segment in
            switch segment {
            case .sql(let sql): sql
            case .value(let value): Self.literal(value)
            case .identifier(let identifier): identifier.delimited
            case .keyword(let keyword): keyword.standard
            }
        }
        .joined()
    }
}

extension ISO.`9075`.`2`.Fragment {
    private static func literal(_ value: ISO.`9075`.`2`.Value) -> String {
        do throws(ISO.`9075`.`2`.Value.Failure) {
            return try value.literal
        } catch {
            return "<invalid: \(value)>"
        }
    }
}
