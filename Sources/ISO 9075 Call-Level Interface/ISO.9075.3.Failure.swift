#if Interface
    extension ISO.`9075`.`3` {
        public enum Failure<Thrown: Swift::Error>: Swift::Error {
            case database(ISO.`9075`.`3`.Error)
            case body(Thrown)
        }
    }

    extension ISO.`9075`.`3`.Failure: Equatable where Thrown: Equatable {}

    extension ISO.`9075`.`3`.Failure: Hashable where Thrown: Hashable {}

    extension ISO.`9075`.`3`.Failure where Thrown == ISO.`9075`.`3`.Error {
        public var error: ISO.`9075`.`3`.Error {
            switch self {
            case .database(let error), .body(let error): error
            }
        }
    }
#endif
