import Byte
import IETF_RFC_4122
import Time

extension ISO.`9075`.`2`.Value {
    public struct Failure: Hashable, Swift.Error {
        public let description: String

        public init(_ description: String) {
            self.description = description
        }
    }
}

#if !hasFeature(Embedded)
    extension ISO.`9075`.`2`.Value.Failure {
        public init(_ error: some Swift.Error) {
            self.init(String(describing: error))
        }
    }
#endif
