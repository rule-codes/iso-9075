#if Interface
    public import Cardinal

    extension ISO.`9075` {
        public protocol Database: Reader {
            @_disfavoredOverload
            nonisolated(nonsending) func write<Value, Thrown: Swift::Error>(
                _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
            ) async throws(ISO.`9075`.Failure<Thrown>) -> sending Value

            @_disfavoredOverload
            nonisolated(nonsending) func withRollback<Value, Thrown: Swift::Error>(
                _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
            ) async throws(ISO.`9075`.Failure<Thrown>) -> sending Value

            nonisolated(nonsending) func alter<Value, Thrown: Swift::Error>(
                _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
            ) async throws(ISO.`9075`.Failure<Thrown>) -> sending Value
        }
    }

    extension ISO.`9075`.Database {
        nonisolated(nonsending) public func alter<Value, Thrown: Swift::Error>(
            _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
        ) async throws(ISO.`9075`.Failure<Thrown>) -> sending Value {
            try await writing(self, body)
        }
    }

    extension ISO.`9075`.Database {
        nonisolated(nonsending) public func write<Value>(
            _ body: sending (borrowing Connection) throws(ISO.`9075`.Error) -> sending Value
        ) async throws(ISO.`9075`.Error) -> sending Value {
            do throws(ISO.`9075`.Failure<ISO.`9075`.Error>) {
                return try await writing(self, body)
            } catch {
                throw error.error
            }
        }

        nonisolated(nonsending) public func withRollback<Value>(
            _ body: sending (borrowing Connection) throws(ISO.`9075`.Error) -> sending Value
        ) async throws(ISO.`9075`.Error) -> sending Value {
            do throws(ISO.`9075`.Failure<ISO.`9075`.Error>) {
                return try await rollingBack(self, body)
            } catch {
                throw error.error
            }
        }

        nonisolated(nonsending) public func execute(_ fragment: ISO.`9075`.Fragment) async throws(ISO.`9075`.Error) -> Cardinal {
            try await write { (connection: borrowing Connection) throws(ISO.`9075`.Error) -> Cardinal in try connection.execute(fragment) }
        }

        @available(*, deprecated, message: "execute(_:) returns a Cardinal; where an Int is needed, convert it with Int(exactly:)")
        @_disfavoredOverload
        nonisolated(nonsending) public func execute(_ fragment: ISO.`9075`.Fragment) async throws(ISO.`9075`.Error) -> Int {
            try await write { (connection: borrowing Connection) throws(ISO.`9075`.Error) -> Int in try connection.execute(fragment) }
        }
    }

    nonisolated(nonsending) private func writing<Database: ISO.`9075`.Database, Value, Thrown: Swift::Error>(
        _ database: Database,
        _ body: sending (borrowing Database.Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.Failure<Thrown>) -> sending Value {
        try await database.write(body)
    }

    nonisolated(nonsending) private func rollingBack<Database: ISO.`9075`.Database, Value, Thrown: Swift::Error>(
        _ database: Database,
        _ body: sending (borrowing Database.Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.Failure<Thrown>) -> sending Value {
        try await database.withRollback(body)
    }
#endif
