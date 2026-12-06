extension IETF.RFC.`9557`.Validation {

    public enum Error: Swift::Error, Sendable {
        case invalidSuffixKey
        case invalidSuffixValue
        case invalidTimeZoneName
        case invalidTimeZoneOffset
    }
}
