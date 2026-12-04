extension ISO.`9075` {
    public protocol Reader: Sendable {
        associatedtype Connection: ISO.`9075`.Connection & ~Copyable & ~Escapable

        @_disfavoredOverload
        nonisolated(nonsending) func read<Value, Thrown: Swift::Error>(
            _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
        ) async throws(ISO.`9075`.Failure<Thrown>) -> sending Value
    }

    public protocol Database: Reader {
        @_disfavoredOverload
        nonisolated(nonsending) func write<Value, Thrown: Swift::Error>(
            _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
        ) async throws(ISO.`9075`.Failure<Thrown>) -> sending Value

        @_disfavoredOverload
        nonisolated(nonsending) func withRollback<Value, Thrown: Swift::Error>(
            _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
        ) async throws(ISO.`9075`.Failure<Thrown>) -> sending Value
    }
}

extension ISO.`9075`.Reader {
    nonisolated(nonsending) public func read<Value>(
        _ body: sending (borrowing Connection) throws(ISO.`9075`.Error) -> sending Value
    ) async throws(ISO.`9075`.Error) -> sending Value {
        do throws(ISO.`9075`.Failure<ISO.`9075`.Error>) {
            return try await reading(self, body)
        } catch {
            throw error.error
        }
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

    nonisolated(nonsending) public func execute(_ fragment: ISO.`9075`.Fragment) async throws(ISO.`9075`.Error) -> Int {
        try await write { (connection: borrowing Connection) throws(ISO.`9075`.Error) in try connection.execute(fragment) }
    }
}

nonisolated(nonsending) private func reading<Reader: ISO.`9075`.Reader, Value, Thrown: Swift::Error>(
    _ reader: Reader,
    _ body: sending (borrowing Reader.Connection) throws(Thrown) -> sending Value
) async throws(ISO.`9075`.Failure<Thrown>) -> sending Value {
    try await reader.read(body)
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
