public import ASCII

extension IETF.RFC.`9557` {

    @frozen public enum Validation {}
}

extension IETF.RFC.`9557`.Validation {

    public static func validateSuffixKey(_ key: String) throws(Error) {
        try validateSuffixKey(key.utf8.lazy.map(Byte.init(bitPattern:)))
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
        try validateSuffixValue(value.utf8.lazy.map(Byte.init(bitPattern:)))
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
        try validateTimeZoneName(name.utf8.lazy.map(Byte.init(bitPattern:)))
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
        try validateTimeZoneOffset(offset.utf8.lazy.map(Byte.init(bitPattern:)))
    }

    @inlinable
    public static func validateTimeZoneOffset<Bytes: Swift::Collection>(
        _ bytes: Bytes
    ) throws(Error)
    where Bytes.Element == Byte {
        var position = 0
        var hour = 0
        var minute = 0
        for byte in bytes {
            let code: ASCII.Code
            do throws(ASCII.Code.Error) {
                code = try ASCII.Code(byte)
            } catch {
                throw Error.invalidTimeZoneOffset
            }
            switch position {
            case 0:
                guard code == ASCII.Code.plus || code == ASCII.Code.hyphen else {
                    throw Error.invalidTimeZoneOffset
                }

            case 3:
                guard code == ASCII.Code.colon else {
                    throw Error.invalidTimeZoneOffset
                }

            case 1, 2, 4, 5:
                guard let digit = ASCII.Decimal.value(code) else {
                    throw Error.invalidTimeZoneOffset
                }
                if position < 3 {
                    hour = hour &* 10 &+ Int(digit)
                } else {
                    minute = minute &* 10 &+ Int(digit)
                }

            default:
                throw Error.invalidTimeZoneOffset
            }
            position &+= 1
        }
        guard position == 6 else {
            throw Error.invalidTimeZoneOffset
        }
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
