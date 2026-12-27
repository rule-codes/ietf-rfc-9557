extension IETF.RFC.`9557`.Suffix {

    @frozen public struct Calendar: Hashable {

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

    @usableFromInline
    init?(_ tag: IETF.RFC.`9557`.Suffix.Tag) {
        guard let identifier = tag.values.first else { return nil }
        self.init(__unchecked: (), identifier: identifier, isCritical: tag.critical)
    }

    public static func critical(_ identifier: String) throws(IETF.RFC.`9557`.Suffix.Error) -> Self {
        let elective = try Self(identifier)
        return Self(__unchecked: (), identifier: elective.identifier, isCritical: true)
    }
}

extension IETF.RFC.`9557`.Suffix.Calendar: CustomStringConvertible {
    public var description: String {
        let prefix = isCritical ? "!" : ""
        return "\(prefix)\(identifier)"
    }
}
