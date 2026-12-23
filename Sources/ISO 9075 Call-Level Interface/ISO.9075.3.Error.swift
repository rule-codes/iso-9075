#if Interface
    extension ISO.`9075`.`3` {
        public enum Error: Swift::Error, Hashable, Sendable {
            case connection(String)
            case execution(String)
            case decoding(String)
            case transaction(String)
            case binding(ISO.`9075`.`2`.Value.Failure)
            case diagnostic(Diagnostic)
        }
    }

    extension ISO.`9075`.`3`.Error {
        public var state: ISO.`9075`.`3`.Diagnostic.State? {
            guard case .diagnostic(let diagnostic) = self else { return nil }
            return diagnostic.state
        }
    }
#endif
