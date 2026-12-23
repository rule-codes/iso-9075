import Byte
import IETF_RFC_4122
import Time

extension ISO.`9075`.`2`.Value {
    public enum Kind: Hashable, Sendable {
        case bool
        case int
        case double
        case text
        case blob
        case timestamp
        case uuid
        case decimal
        case json
    }
}
