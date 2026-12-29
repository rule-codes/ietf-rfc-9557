extension IETF.RFC.`9557`.Suffix {

    @frozen public enum Error: Swift::Error, Equatable {

        case empty

        case malformedBrackets(_ value: String)

        case emptyTag

        case multipleTimeZones

        case timeZoneAfterTag(_ timeZone: String)

        case invalidKey(_ key: String)

        case invalidValue(_ value: String)

        case invalidTimeZoneName(_ name: String)

        case invalidTimeZoneOffset(_ offset: String)

        case duplicateKey(_ key: String)

        case criticalTagNotSupported(_ key: String)

        case criticalExperimentalTag(_ key: String)

        case experimentalTagInInterchange(_ key: String)
    }
}

extension IETF.RFC.`9557`.Suffix.Error {
    @usableFromInline
    init(_ error: IETF.RFC.`9557`.Suffix.Tag.Error) {
        switch error {
        case .emptyKey:
            self = .invalidKey("")

        case .invalidKey(let key):
            self = .invalidKey(key)

        case .emptyValues:
            self = .invalidValue("")

        case .invalidValue(let value):
            self = .invalidValue(value)

        case .experimentalKey(let key):
            self = .experimentalTagInInterchange(key)

        case .criticalTagNotSupported(let key):
            self = .criticalTagNotSupported(key)
        }
    }
}

extension IETF.RFC.`9557`.Suffix.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .empty:
            return "Suffix cannot be empty"

        case .malformedBrackets(let value):
            return "Malformed brackets in suffix: '\(value)'"

        case .emptyTag:
            return "Empty tag content in suffix"

        case .multipleTimeZones:
            return "Multiple time zones specified (only one allowed)"

        case .timeZoneAfterTag(let timeZone):
            return "Time zone '\(timeZone)' stands after a tag (it must come first)"

        case .invalidKey(let key):
            return "Invalid suffix key '\(key)': must be lowercase, start with letter/underscore"

        case .invalidValue(let value):
            return "Invalid suffix value '\(value)': must be alphanumeric"

        case .invalidTimeZoneName(let name):
            return "Invalid time zone name '\(name)'"

        case .invalidTimeZoneOffset(let offset):
            return "Invalid time zone offset '\(offset)': must be +HH:MM or -HH:MM"

        case .duplicateKey(let key):
            return "Tag key '\(key)' appears more than once"

        case .criticalTagNotSupported(let key):
            return "Critical tag '\(key)' is not supported"

        case .criticalExperimentalTag(let key):
            return "Critical experimental tag '\(key)' is not allowed"

        case .experimentalTagInInterchange(let key):
            return "Experimental tag '\(key)' not allowed in interchange"
        }
    }
}

extension IETF.RFC.`9557`.Suffix.Error: Swift.Hashable {}
