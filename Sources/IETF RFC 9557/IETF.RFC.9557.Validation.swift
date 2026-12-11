public import ASCII

extension IETF.RFC.`9557` {

    @frozen public enum Validation {}
}

extension IETF.RFC.`9557`.Validation {

    public static func validateSuffixKey(_ key: String) throws(Error) {
        try validateSuffixKey([Byte](utf8: key))
    }

    @inlinable
    public static func validateSuffixKey<Bytes: Swift::Collection>(
        _ bytes: Bytes
    ) throws(Error)
    where Bytes.Element == Byte {
        guard let first = bytes.first else {
            throw Error.invalidSuffixKey
        }

        let firstCode: ASCII.Code
        do throws(ASCII.Code.Error) {
            firstCode = try ASCII.Code(first)
        } catch {
            throw Error.invalidSuffixKey
        }
        guard firstCode.isLowercase || firstCode == ASCII.Code.underline else {
            throw Error.invalidSuffixKey
        }

        for byte in bytes {
            let code: ASCII.Code
            do throws(ASCII.Code.Error) {
                code = try ASCII.Code(byte)
            } catch {
                throw Error.invalidSuffixKey
            }
            let valid =
                code.isLowercase || code.isDigit || code == ASCII.Code.hyphen
                || code == ASCII.Code.underline
            guard valid else {
                throw Error.invalidSuffixKey
            }
        }
    }

    @_transparent
    public static func isExperimentalKey(_ key: String) -> Bool {
        key.hasPrefix("_")
    }

    @_transparent
    public static func isExperimentalKey<Bytes: Swift::Collection>(_ bytes: Bytes) -> Bool
    where Bytes.Element == Byte {
        bytes.first.map { $0 == ASCII.Code.underline.byte } ?? false
    }
}

extension IETF.RFC.`9557`.Validation {

    public static func validateSuffixValue(_ value: String) throws(Error) {
        try validateSuffixValue([Byte](utf8: value))
    }

    @inlinable
    public static func validateSuffixValue<Bytes: Swift::Collection>(
        _ bytes: Bytes
    ) throws(Error)
    where Bytes.Element == Byte {
        guard !bytes.isEmpty else {
            throw Error.invalidSuffixValue
        }

        for byte in bytes {
            let code: ASCII.Code
            do throws(ASCII.Code.Error) {
                code = try ASCII.Code(byte)
            } catch {
                throw Error.invalidSuffixValue
            }
            guard code.isLetter || code.isDigit else {
                throw Error.invalidSuffixValue
            }
        }
    }
}

extension IETF.RFC.`9557`.Validation {

    public static func validateTimeZoneName(_ name: String) throws(Error) {
        try validateTimeZoneName([Byte](utf8: name))
    }

    @inlinable
    public static func validateTimeZoneName<Bytes: Swift::Collection>(
        _ bytes: Bytes
    ) throws(Error)
    where Bytes.Element == Byte {
        guard !bytes.isEmpty else {
            throw Error.invalidTimeZoneName
        }

        var partLength = 0
        var allDots = true

        for index in bytes.indices {
            let byte = bytes[index]
            let code: ASCII.Code
            do throws(ASCII.Code.Error) {
                code = try ASCII.Code(byte)
            } catch {
                throw Error.invalidTimeZoneName
            }

            if code == ASCII.Code.solidus {

                guard partLength > 0 else {
                    throw Error.invalidTimeZoneName
                }
                if allDots && partLength > 0 && partLength <= 2 {
                    throw Error.invalidTimeZoneName
                }
                partLength = 0
                allDots = true
            } else {
                if partLength == 0,
                    !(code.isLetter || code == ASCII.Code.period || code == ASCII.Code.underline)
                {
                    throw Error.invalidTimeZoneName
                }
                partLength += 1
                if code != ASCII.Code.period {
                    allDots = false
                }

                let valid =
                    code.isLetter || code.isDigit || code == ASCII.Code.period
                    || code == ASCII.Code.underline || code == ASCII.Code.hyphen
                    || code == ASCII.Code.plus
                guard valid else {
                    throw Error.invalidTimeZoneName
                }
            }
        }

        guard partLength > 0 else {
            throw Error.invalidTimeZoneName
        }
        if allDots && partLength <= 2 {
            throw Error.invalidTimeZoneName
        }
    }
}

extension IETF.RFC.`9557`.Validation {

    public static func validateTimeZoneOffset(_ offset: String) throws(Error) {
        try validateTimeZoneOffset([Byte](utf8: offset))
    }

    @inlinable
    public static func validateTimeZoneOffset<Bytes: Swift::Collection>(
        _ bytes: Bytes
    ) throws(Error)
    where Bytes.Element == Byte {
        let codes: [ASCII.Code]
        do throws(ASCII.Code.Error) {
            codes = try bytes.map { byte throws(ASCII.Code.Error) in try ASCII.Code(byte) }
        } catch {
            throw Error.invalidTimeZoneOffset
        }
        guard codes.count == 6,
            codes[0] == ASCII.Code.plus || codes[0] == ASCII.Code.hyphen,
            codes[3] == ASCII.Code.colon,
            let hourTens = ASCII.Decimal.value(codes[1]), let hourOnes = ASCII.Decimal.value(codes[2]),
            let minuteTens = ASCII.Decimal.value(codes[4]), let minuteOnes = ASCII.Decimal.value(codes[5])
        else {
            throw Error.invalidTimeZoneOffset
        }
        let hour = hourTens &* 10 &+ hourOnes
        let minute = minuteTens &* 10 &+ minuteOnes
        guard hour <= 23, minute <= 59 else {
            throw Error.invalidTimeZoneOffset
        }
    }
}

extension IETF.RFC.`9557`.Validation {

    public static let registeredKeys: Set<String> = ["u-ca"]

    @_transparent
    public static func isRegisteredKey(_ key: String) -> Bool {
        registeredKeys.contains(key)
    }
}
