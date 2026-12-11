extension IETF.RFC.`9557`.Validation {

    @frozen public enum Error: Swift::Error, Sendable {
        case invalidSuffixKey
        case invalidSuffixValue
        case invalidTimeZoneName
        case invalidTimeZoneOffset
    }
}
