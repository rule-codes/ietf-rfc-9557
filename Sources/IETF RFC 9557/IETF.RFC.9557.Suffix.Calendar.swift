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
            for value in IETF.RFC.`9557`.Suffix.Tag.values(in: identifier.utf8.lazy.map(Byte.init(bitPattern:))) {
                try IETF.RFC.`9557`.Validation.validateSuffixValue(value)
            }
        } catch {
            throw IETF.RFC.`9557`.Suffix.Error.invalidValue(identifier)
        }
        self.init(__unchecked: (), identifier: identifier, isCritical: false)
    }

    @usableFromInline
    static func named(by tag: IETF.RFC.`9557`.Suffix.Tag) -> Self {
        Self(__unchecked: (), identifier: tag.values.joined(separator: "-"), isCritical: tag.critical)
    }

    @usableFromInline
    var critical: Self {
        Self(__unchecked: (), identifier: identifier, isCritical: true)
    }

    public static func critical(_ identifier: String) throws(IETF.RFC.`9557`.Suffix.Error) -> Self {
        try Self(identifier).critical
    }
}

extension IETF.RFC.`9557`.Suffix.Calendar: CustomStringConvertible {
    public var description: String {
        let prefix = isCritical ? "!" : ""
        return "\(prefix)\(identifier)"
    }
}
