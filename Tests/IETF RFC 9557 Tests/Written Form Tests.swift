import IETF_RFC_9557
import Testing

enum `IETF.RFC.9557 Written Form Tests` {}

extension `IETF.RFC.9557 Written Form Tests` {
    @Suite
    struct Test {
        @Test
        func `a timestamp round trips through its raw value`() throws {
            let input = "2022-07-08T00:14:07Z[!Europe/Paris][!u-ca=hebrew][foo=a-b]"
            let timestamp = try #require(IETF.RFC.`9557`.Timestamp(rawValue: input))
            #expect(timestamp.rawValue == input)
            #expect(timestamp.description == input)

            var codes: [ASCII.Code] = []
            IETF.RFC.`9557`.Timestamp.serialize(timestamp, into: &codes)
            #expect(codes.map(\.byte) == [Byte](utf8: input))

            #expect(IETF.RFC.`9557`.Timestamp(rawValue: "yesterday") == nil)
        }

        @Test
        func `a suffix round trips through its raw value`() throws {
            let input = "[+08:45][u-ca=hebrew][foo=bar]"
            let suffix = try #require(IETF.RFC.`9557`.Suffix(rawValue: input))
            #expect(suffix.rawValue == input)
            #expect(suffix.description == input)
            #expect(suffix.timeZone?.description == "+08:45")
            #expect(suffix.calendar?.description == "hebrew")
            #expect(!suffix.hasCriticalComponents)
            #expect(IETF.RFC.`9557`.Suffix(rawValue: "foo") == nil)
        }

        @Test
        func `a critical time zone and calendar are described with a flag`() throws {
            let suffix = try IETF.RFC.`9557`.Suffix("[!Europe/Paris][!u-ca=hebrew]")
            #expect(suffix.timeZone?.description == "!Europe/Paris")
            #expect(suffix.calendar?.description == "!hebrew")
        }

        @Test
        func `a tag round trips through its raw value`() throws {
            let input = "[!u-ca=hebrew]"
            let tag = try #require(IETF.RFC.`9557`.Suffix.Tag(rawValue: input))
            #expect(tag.key == "u-ca")
            #expect(tag.values == ["hebrew"])
            #expect(tag.critical)
            #expect(tag.rawValue == input)
            #expect(tag.description == input)

            var bytes: [Byte] = []
            IETF.RFC.`9557`.Suffix.Tag.serialize(tag, into: &bytes)
            #expect(bytes == [Byte](utf8: input))

            #expect(try IETF.RFC.`9557`.Suffix.Tag("foo=a-b").values == ["a", "b"])
            #expect(IETF.RFC.`9557`.Suffix.Tag(rawValue: "[foo]") == nil)
        }

        @Test(
            arguments: [
                "2022-07-08T00:14:07Z",
                "2022-07-08T00:14:07Z[Europe/Paris][u-ca=hebrew][foo=a]",
                "2022-07-08T00:14:07Z[!+08:45][!u-ca=hebrew][foo=a-b-c][bar=d]",
            ]
        )
        func `a timestamp is written the same as codes and as bytes`(_ input: String) throws {
            let timestamp = try IETF.RFC.`9557`.Timestamp(input)

            var codes: [ASCII.Code] = []
            IETF.RFC.`9557`.Timestamp.serialize(timestamp, into: &codes)
            #expect(codes.map(\.byte) == [Byte](utf8: input))

            var bytes: [Byte] = []
            IETF.RFC.`9557`.Timestamp.serialize(timestamp, into: &bytes)
            #expect(bytes == [Byte](utf8: input))
        }

        @Test(arguments: ["[foo=a]", "[foo=a-b-c]", "[!u-ca=hebrew]"])
        func `a tag is written the same as codes and as bytes`(_ input: String) throws {
            let tag = try IETF.RFC.`9557`.Suffix.Tag(input)

            var codes: [ASCII.Code] = []
            IETF.RFC.`9557`.Suffix.Tag.serialize(tag, into: &codes)
            #expect(codes.map(\.byte) == [Byte](utf8: input))

            var bytes: [Byte] = []
            IETF.RFC.`9557`.Suffix.Tag.serialize(tag, into: &bytes)
            #expect(bytes == [Byte](utf8: input))
        }

        @Test(
            arguments: [
                ("[Foo=bar]", IETF.RFC.`9557`.Suffix.Error.invalidKey("Foo")),
                ("[foo=a-]", .invalidValue("")),
                ("[!knort=blargel]", .criticalTagNotSupported("knort")),
                ("[!_foo=bar]", .criticalExperimentalTag("_foo")),
                ("[_foo=bar]", .experimentalTagInInterchange("_foo")),
            ]
        )
        func `a refused tag says why`(_ input: String, _ error: IETF.RFC.`9557`.Suffix.Error) {
            #expect(throws: error) {
                try IETF.RFC.`9557`.Suffix(input)
            }
        }
    }
}
