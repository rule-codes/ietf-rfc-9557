import IETF_RFC_9557
import Testing

@Suite
struct `IETF.RFC.9557.Suffix.Tag.Error Tests` {
    @Test(
        arguments: [
            ("", IETF.RFC.`9557`.Suffix.Tag.Error.emptyKey),
            ("[", .emptyKey),
            ("]", .emptyKey),
            ("[]", .emptyKey),
            ("[!]", .emptyKey),
            ("[foo]", .emptyKey),
            ("[=a]", .emptyKey),
            ("[foo=]", .invalidValue("")),
            ("[foo=a--b]", .invalidValue("")),
            ("[Foo=a]", .invalidKey("Foo")),
            ("[foo=\u{E9}]", .invalidKey("[foo=\u{E9}]")),
            ("[_foo=a]", .experimentalKey("_foo")),
            ("[!foo=a]", .criticalTagNotSupported("foo")),
        ]
    )
    func `a refused tag gives its reason`(_ input: String, _ error: IETF.RFC.`9557`.Suffix.Tag.Error) {
        #expect(throws: error) {
            try IETF.RFC.`9557`.Suffix.Tag(input)
        }
    }

    @Test(
        arguments: [
            ("", ["a"], IETF.RFC.`9557`.Suffix.Tag.Error.emptyKey),
            ("Foo", ["a"], .invalidKey("Foo")),
            ("foo", [], .emptyValues),
            ("foo", ["a", ""], .invalidValue("")),
            ("foo", ["a", "b-c"], .invalidValue("b-c")),
        ]
    )
    func `a tag is not built from parts it cannot write`(
        _ key: String,
        _ values: [String],
        _ error: IETF.RFC.`9557`.Suffix.Tag.Error
    ) {
        #expect(throws: error) {
            try IETF.RFC.`9557`.Suffix.Tag(key: key, values: values, critical: false)
        }
    }

    @Test(
        arguments: [
            (IETF.RFC.`9557`.Suffix.Tag.Error.emptyKey, "Tag key cannot be empty"),
            (.invalidKey("A"), "Invalid tag key 'A'"),
            (.emptyValues, "Tag must have at least one value"),
            (.invalidValue("@"), "Invalid tag value '@'"),
            (.experimentalKey("_foo"), "Experimental tag key '_foo' not allowed in interchange"),
            (.criticalTagNotSupported("foo"), "Critical tag 'foo' is not supported"),
        ]
    )
    func `an error says what is wrong`(_ error: IETF.RFC.`9557`.Suffix.Tag.Error, _ text: String) {
        #expect(error.description == text)
    }
}
