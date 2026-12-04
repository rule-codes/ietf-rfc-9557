extension IETF.RFC.`9557`.Validation {

    public enum Error: Swift::Error, Sendable {
        case invalidSuffixKey
        case invalidSuffixValue
        case invalidTimeZoneName
        case invalidTimeZoneOffset
    }

    @available(*, deprecated, renamed: "Error")
    public typealias ValidationError = IETF.RFC.`9557`.Validation.Error
}
