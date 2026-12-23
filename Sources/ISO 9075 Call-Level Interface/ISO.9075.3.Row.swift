#if Interface
    extension ISO.`9075`.`3` {
        public protocol Row: ~Escapable {
            var columns: [String] { get }
            func value(at index: Ordinal) throws(ISO.`9075`.`3`.Error) -> ISO.`9075`.`2`.Value
        }
    }

    extension ISO.`9075`.`3`.Row where Self: ~Escapable {
        public func value(named column: String) throws(ISO.`9075`.`3`.Error) -> ISO.`9075`.`2`.Value {
            guard let index = columns.firstIndex(of: column) else { throw .decoding("no column named \(column)") }
            return try value(at: Ordinal(UInt(index)))
        }
    }
#endif
