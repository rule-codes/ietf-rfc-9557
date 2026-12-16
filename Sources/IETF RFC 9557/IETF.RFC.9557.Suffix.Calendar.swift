extension IETF.RFC.`9557`.Suffix {

    @frozen public struct Calendar: Sendable, Codable, Hashable {

        public let identifier: String

        public let isCritical: Bool

        @usableFromInline
        init(__unchecked: Void, identifier: String, isCritical: Bool) {
            self.identifier = identifier
            self.isCritical = isCritical
        }
    }
}

extension IETF.RFC.`9557`.Suffix.Calendar {

    public init(_ identifier: String) throws(IETF.RFC.`9557`.Suffix.Error) {
        do throws(IETF.RFC.`9557`.Validation.Error) {
            try IETF.RFC.`9557`.Validation.validateSuffixValue(identifier)
        } catch {
            throw IETF.RFC.`9557`.Suffix.Error.invalidValue(identifier)
        }
        self.init(__unchecked: (), identifier: identifier, isCritical: false)
    }

    public static func critical(_ identifier: String) throws(IETF.RFC.`9557`.Suffix.Error) -> Self {
        let elective = try Self(identifier)
        return Self(__unchecked: (), identifier: elective.identifier, isCritical: true)
    }

    private enum CodingKeys: String, CodingKey {
        case identifier, isCritical
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let identifier = try container.decode(String.self, forKey: .identifier)
        let isCritical = try container.decode(Bool.self, forKey: .isCritical)
        do throws(IETF.RFC.`9557`.Validation.Error) {
            try IETF.RFC.`9557`.Validation.validateSuffixValue(identifier)
        } catch {
            throw DecodingError.dataCorruptedError(
                forKey: .identifier,
                in: container,
                debugDescription: "Calendar identifier is not ASCII-valid"
            )
        }
        self.init(__unchecked: (), identifier: identifier, isCritical: isCritical)
    }
}

extension IETF.RFC.`9557`.Suffix.Calendar: CustomStringConvertible {
    public var description: String {
        let prefix = isCritical ? "!" : ""
        return "\(prefix)\(identifier)"
    }
}
