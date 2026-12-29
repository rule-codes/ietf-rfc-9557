import IETF_RFC_9557
import Testing

@Suite
struct `IETF.RFC.9557.Suffix.Error Tests` {
    @Test(
        arguments: [
            ("", IETF.RFC.`9557`.Suffix.Error.empty),
            ("[]", .emptyTag),
            ("[!]", .emptyTag),
            ("[UTC", .malformedBrackets("[UTC")),
            ("[", .malformedBrackets("[")),
            ("[UTC][Europe/Paris]", .multipleTimeZones),
            ("[=]", .invalidKey("")),
            ("[=bar]", .invalidKey("")),
            ("[!=bar]", .invalidKey("")),
            ("[Foo=]", .invalidValue("")),
            ("[foo=-a]", .invalidValue("")),
            ("[foo=a=b]", .invalidValue("a=b")),
            ("[u-ca=foo@bar]", .invalidValue("foo@bar")),
            ("[..]", .invalidTimeZoneName("..")),
            ("[+24:00]", .invalidTimeZoneOffset("+24:00")),
            ("[\u{E9}=a]", .invalidKey("\u{E9}")),
        ]
    )
    func `a refused suffix gives its reason`(_ input: String, _ error: IETF.RFC.`9557`.Suffix.Error) {
        #expect(throws: error) {
            try IETF.RFC.`9557`.Suffix(input)
        }
    }

    @Test(
        arguments: [
            (IETF.RFC.`9557`.Suffix.Error.empty, "Suffix cannot be empty"),
            (.malformedBrackets("[a"), "Malformed brackets in suffix: '[a'"),
            (.emptyTag, "Empty tag content in suffix"),
            (.multipleTimeZones, "Multiple time zones specified (only one allowed)"),
            (.timeZoneAfterTag("UTC"), "Time zone 'UTC' stands after a tag (it must come first)"),
            (.invalidKey("A"), "Invalid suffix key 'A': must be lowercase, start with letter/underscore"),
            (.invalidValue("@"), "Invalid suffix value '@': must be alphanumeric"),
            (.invalidTimeZoneName(".."), "Invalid time zone name '..'"),
            (.invalidTimeZoneOffset("+1"), "Invalid time zone offset '+1': must be +HH:MM or -HH:MM"),
            (.duplicateKey("foo"), "Tag key 'foo' appears more than once"),
            (.criticalTagNotSupported("foo"), "Critical tag 'foo' is not supported"),
            (.criticalExperimentalTag("_foo"), "Critical experimental tag '_foo' is not allowed"),
            (.experimentalTagInInterchange("_foo"), "Experimental tag '_foo' not allowed in interchange"),
        ]
    )
    func `an error says what is wrong`(_ error: IETF.RFC.`9557`.Suffix.Error, _ text: String) {
        #expect(error.description == text)
    }
}
