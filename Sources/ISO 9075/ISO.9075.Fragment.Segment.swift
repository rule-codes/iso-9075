extension ISO.`9075`.Fragment {
    public enum Segment: Hashable, Sendable {
        case sql(String)
        case value(ISO.`9075`.Value)
        case identifier(ISO.`9075`.Identifier)
        case keyword(ISO.`9075`.Keyword)
    }
}
