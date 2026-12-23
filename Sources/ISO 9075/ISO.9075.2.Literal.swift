public import Byte
internal import ISO_8601_1
public import Time

extension ISO.`9075`.`2` {
    public enum Literal {}
}

extension ISO.`9075`.`2`.Literal {
    public static func timestamp(_ instant: Time.Instant) throws(ISO.`9075`.`2`.Value.Failure) -> String {
        let dateTime: ISO.`8601`.`1`.DateTime
        do throws(ISO.`8601`.`1`.DateTime.Error) {
            dateTime = try ISO.`8601`.`1`.DateTime(instant)
        } catch {
            throw ISO.`9075`.`2`.Value.Failure("the instant is out of the range of an ISO 8601 date and time")
        }
        var text = ""
        text.reserveCapacity(24)
        pad(dateTime.date.year, 4, into: &text)
        text += "-"
        pad(dateTime.date.month, 2, into: &text)
        text += "-"
        pad(dateTime.date.day, 2, into: &text)
        text += " "
        pad(dateTime.hour, 2, into: &text)
        text += ":"
        pad(dateTime.minute, 2, into: &text)
        text += ":"
        pad(dateTime.second, 2, into: &text)
        text += "."
        pad(dateTime.nanoseconds / 1_000_000, 3, into: &text)
        return text
    }

    public static func instant(_ text: some StringProtocol) throws(ISO.`9075`.`2`.Value.Failure) -> Time.Instant {
        let fields = text.split(omittingEmptySubsequences: false, whereSeparator: { " T-:.".contains($0) })
        guard fields.count == 6 || fields.count == 7,
            fields.allSatisfy({ !$0.isEmpty && $0.utf8.allSatisfy { (0x30...0x39).contains($0) } })
        else {
            throw ISO.`9075`.`2`.Value.Failure("\(text) is not a timestamp")
        }
        let values = fields.prefix(6).compactMap { Int($0) }
        guard values.count == 6,
            (0...23).contains(values[3]),
            (0...59).contains(values[4]),
            (0...59).contains(values[5])
        else {
            throw ISO.`9075`.`2`.Value.Failure("\(text) is not a timestamp")
        }
        let days: Int
        do throws(ISO.`8601`.`1`.CalendarDate.Error) {
            days = try ISO.`8601`.`1`.CalendarDate(year: values[0], month: values[1], day: values[2]).daysSinceUnixEpoch
        } catch {
            throw ISO.`9075`.`2`.Value.Failure("\(text) is not a calendar date")
        }
        let (daySeconds, dayOverflow) = Int64(days).multipliedReportingOverflow(by: 86_400)
        let (seconds, secondOverflow) = daySeconds.addingReportingOverflow(Int64(values[3] * 3_600 + values[4] * 60 + values[5]))
        guard !dayOverflow, !secondOverflow else {
            throw ISO.`9075`.`2`.Value.Failure("\(text) is out of range")
        }
        var fraction: Int32 = 0
        var place: Int32 = 100_000_000
        if fields.count == 7 {
            for digit in fields[6].utf8.prefix(9) {
                fraction += Int32(digit - 0x30) * place
                place /= 10
            }
        }
        return Time.Instant(_unchecked: (), secondsSinceUnixEpoch: seconds, nanosecondFraction: fraction)
    }

    private static func pad(_ value: some BinaryInteger, _ width: Int, into text: inout String) {
        let digits = String(value)
        for _ in 0..<max(0, width - digits.utf8.count) {
            text += "0"
        }
        text += digits
    }
}

extension ISO.`9075`.`2`.Literal {
    public static func character(_ text: String) -> String {
        ISO.`9075`.`2`.quoted(text, by: "'")
    }

    public static func binary(_ bytes: [Byte]) -> String {
        "X'"
            + bytes.map { byte in
                let hex = String(byte.underlying, radix: 16, uppercase: true)
                return hex.count == 1 ? "0" + hex : hex
            }.joined() + "'"
    }
}
