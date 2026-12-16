extension ISO.`9075` {
    public enum Keyword: Hashable, Sendable {
        case defaultPrimaryKey
        case jsonBooleanOpen
        case jsonBooleanClose
        case unboundedLimit
        case roundOpen
        case roundClose
        case roundOperandOpen
        case roundOperandClose
        case roundPrecisionOpen
        case roundPrecisionClose
        case binaryLargeObject
        case caseInsensitiveLike
        case caseFoldOpen
        case caseFoldClose
    }
}

extension ISO.`9075`.Keyword {
    public var standard: String {
        switch self {
        case .defaultPrimaryKey: "DEFAULT"
        case .unboundedLimit: "ALL"
        case .binaryLargeObject: "BLOB"
        case .caseInsensitiveLike: "LIKE"
        case .caseFoldOpen: "LOWER("
        case .caseFoldClose: ")"

        case .jsonBooleanOpen, .jsonBooleanClose, .roundOpen, .roundClose, .roundOperandOpen, .roundOperandClose,
            .roundPrecisionOpen, .roundPrecisionClose:
            ""
        }
    }
}
