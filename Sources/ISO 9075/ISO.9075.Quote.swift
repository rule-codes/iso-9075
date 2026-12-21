extension ISO.`9075` {
    static func quoted(_ text: String, by quote: Character) -> String {
        var result = String(quote)
        result.reserveCapacity(text.utf8.count + 2)
        for character in text {
            if character == quote {
                result.append(quote)
            }
            result.append(character)
        }
        result.append(quote)
        return result
    }
}
