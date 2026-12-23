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

            func fetchEach<Value, Thrown: Swift::Error>(
                _ statement: Rendering,
                decode: (Row) throws(ISO.`9075`.Error) -> Value,
                body: (Value) throws(Thrown) -> ISO.`9075`.Iteration
            ) throws(ISO.`9075`.Failure<Thrown>)
        }
    }

    extension ISO.`9075`.Connection where Self: ~Copyable, Self: ~Escapable {
        public func fetchOne<Value>(
            _ statement: ISO.`9075`.Rendering,
            decode: (Row) throws(ISO.`9075`.Error) -> Value
        ) throws(ISO.`9075`.Error) -> Value? {
            try fetchAll(statement, decode: decode).first
        }

        public func fetchEach<Value, Thrown: Swift::Error>(
            _ statement: ISO.`9075`.Rendering,
            decode: (Row) throws(ISO.`9075`.Error) -> Value,
            body: (Value) throws(Thrown) -> ISO.`9075`.Iteration
        ) throws(ISO.`9075`.Failure<Thrown>) {
            let values: [Value]
            do throws(ISO.`9075`.Error) {
                values = try fetchAll(statement, decode: decode)
            } catch {
                throw .database(error)
            }
            for value in values {
                do throws(Thrown) {
                    if try body(value) == .stop { return }
                } catch {
                    throw .body(error)
                }
            }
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

        public func fetchEach<Value, Thrown: Swift::Error>(
            _ fragment: ISO.`9075`.Fragment,
            decode: (Row) throws(ISO.`9075`.Error) -> Value,
            body: (Value) throws(Thrown) -> ISO.`9075`.Iteration
        ) throws(ISO.`9075`.Failure<Thrown>) {
            let rendered: ISO.`9075`.Rendering
            do throws(ISO.`9075`.Error) {
                rendered = try rendering(fragment)
            } catch {
                throw .database(error)
            }
            try fetchEach(rendered, decode: decode, body: body)
        }
    }
#endif
