#if Interface
    public import Cardinal

    extension ISO.`9075` {
        public protocol Connection: ~Copyable, ~Escapable {
            associatedtype Dialect: ISO.`9075`.Dialect
            associatedtype Row: ISO.`9075`.Row & ~Escapable

            var dialect: Dialect { get }

            func execute(_ statement: Rendering) throws(ISO.`9075`.Error) -> Cardinal

            func fetchAll<Value>(
                _ statement: Rendering,
                decode: (Row) throws(ISO.`9075`.Error) -> Value
            ) throws(ISO.`9075`.Error) -> [Value]

            func fetchOne<Value>(
                _ statement: Rendering,
                decode: (Row) throws(ISO.`9075`.Error) -> Value
            ) throws(ISO.`9075`.Error) -> Value?
        }
    }

    extension ISO.`9075`.Connection where Self: ~Copyable, Self: ~Escapable {
        public func fetchOne<Value>(
            _ statement: ISO.`9075`.Rendering,
            decode: (Row) throws(ISO.`9075`.Error) -> Value
        ) throws(ISO.`9075`.Error) -> Value? {
            try fetchAll(statement, decode: decode).first
        }
    }

    extension ISO.`9075`.Connection where Self: ~Copyable, Self: ~Escapable {
        public func execute(_ fragment: ISO.`9075`.Fragment) throws(ISO.`9075`.Error) -> Cardinal {
            try execute(rendering(fragment))
        }

        public func fetchAll<Value>(
            _ fragment: ISO.`9075`.Fragment,
            decode: (Row) throws(ISO.`9075`.Error) -> Value
        ) throws(ISO.`9075`.Error) -> [Value] {
            try fetchAll(rendering(fragment), decode: decode)
        }

        private func rendering(_ fragment: ISO.`9075`.Fragment) throws(ISO.`9075`.Error) -> ISO.`9075`.Rendering {
            do throws(ISO.`9075`.Value.Failure) {
                return try dialect.render(fragment)
            } catch {
                throw .binding(error)
            }
        }

        public func fetchOne<Value>(
            _ fragment: ISO.`9075`.Fragment,
            decode: (Row) throws(ISO.`9075`.Error) -> Value
        ) throws(ISO.`9075`.Error) -> Value? {
            try fetchOne(rendering(fragment), decode: decode)
        }
    }
#endif
