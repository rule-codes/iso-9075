extension ISO.`9075`.`2`.Fragment {
    public enum Segment: Hashable, Sendable {
        case sql(String)
        case value(ISO.`9075`.`2`.Value)
        case identifier(ISO.`9075`.`2`.Identifier)
        case keyword(ISO.`9075`.`2`.Keyword)
    }
}
