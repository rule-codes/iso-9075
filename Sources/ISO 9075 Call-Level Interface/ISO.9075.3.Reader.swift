#if Interface
    extension ISO.`9075`.`3` {
        public protocol Reader: Sendable {
            associatedtype Connection: ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable

            @_disfavoredOverload
            nonisolated(nonsending) func read<Value, Thrown: Swift::Error>(
                _ body: sending (borrowing Connection) throws(Thrown) -> sending Value
            ) async throws(ISO.`9075`.`3`.Failure<Thrown>) -> sending Value
        }
    }

    extension ISO.`9075`.`3`.Reader {
        nonisolated(nonsending) public func read<Value>(
            _ body: sending (borrowing Connection) throws(ISO.`9075`.`3`.Error) -> sending Value
        ) async throws(ISO.`9075`.`3`.Error) -> sending Value {
            do throws(ISO.`9075`.`3`.Failure<ISO.`9075`.`3`.Error>) {
                return try await reading(self, body)
            } catch {
                throw error.error
            }
        }
    }

    nonisolated(nonsending) private func reading<Reader: ISO.`9075`.`3`.Reader, Value, Thrown: Swift::Error>(
        _ reader: Reader,
        _ body: sending (borrowing Reader.Connection) throws(Thrown) -> sending Value
    ) async throws(ISO.`9075`.`3`.Failure<Thrown>) -> sending Value {
        try await reader.read(body)
    }
#endif
