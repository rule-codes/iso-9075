extension ISO.`9075`.`2` {
    static func quoted(_ text: String, by quote: Character) -> String {
        var result = ""
        result.reserveCapacity(text.utf8.count + 2)
        write(text, quotedBy: quote, into: &result)
        return result
    }

    package static func write(_ text: String, quotedBy quote: Character, into result: inout String) {
        result.append(quote)
        for character in text {
            if character == quote {
                result.append(quote)
            }
            result.append(character)
        }
        result.append(quote)
    }
}
