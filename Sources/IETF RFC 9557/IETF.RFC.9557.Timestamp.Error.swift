extension IETF.RFC.`9557`.Timestamp {

    @frozen public enum Error: Swift::Error, Equatable {

        case empty

        case invalidBase(_ value: String)

        case invalidSuffix(_ error: IETF.RFC.`9557`.Suffix.Error)
    }
}

extension IETF.RFC.`9557`.Timestamp.Error: CustomStringConvertible {
    public var description: String {
        switch self {
        case .empty:
            return "Timestamp cannot be empty"

        case .invalidBase(let value):
            return "Invalid RFC 3339 base timestamp: '\(value)'"

        case .invalidSuffix(let error):
            return "Invalid suffix: \(error)"
        }
    }
}

extension IETF.RFC.`9557`.Timestamp.Error: Swift.Hashable {}
