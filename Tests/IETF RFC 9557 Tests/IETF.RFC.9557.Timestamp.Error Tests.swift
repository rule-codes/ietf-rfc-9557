import IETF_RFC_9557
import Testing

@Suite
struct `IETF.RFC.9557.Timestamp.Error Tests` {
    @Test(
        arguments: [
            ("", IETF.RFC.`9557`.Timestamp.Error.empty),
            ("yesterday", .invalidBase("yesterday")),
            ("yesterday[UTC]", .invalidBase("yesterday")),
            ("[UTC]", .invalidBase("")),
            ("2022-07-08T00:14:07Z[", .invalidSuffix(.malformedBrackets("["))),
            ("2022-07-08T00:14:07Z[]", .invalidSuffix(.emptyTag)),
            ("2022-07-08T00:14:07Z[UTC]x", .invalidSuffix(.malformedBrackets("[UTC]x"))),
        ]
    )
    func `a refused timestamp gives its reason`(_ input: String, _ error: IETF.RFC.`9557`.Timestamp.Error) {
        #expect(throws: error) {
            try IETF.RFC.`9557`.Timestamp(input)
        }
    }

    @Test(
        arguments: [
            (IETF.RFC.`9557`.Timestamp.Error.empty, "Timestamp cannot be empty"),
            (.invalidBase("now"), "Invalid RFC 3339 base timestamp: 'now'"),
            (.invalidSuffix(.emptyTag), "Invalid suffix: Empty tag content in suffix"),
        ]
    )
    func `an error says what is wrong`(_ error: IETF.RFC.`9557`.Timestamp.Error, _ text: String) {
        #expect(error.description == text)
    }
}
