import IETF_RFC_9557
import Testing

@Suite
struct `Test262 Tests` {
    @Test
    func `the strings read as a date-time-ext`() throws {
        let read = try Test262.cases().map(\.string).filter { IETF.RFC.`9557`.Timestamp(rawValue: $0) != nil }
        #expect(
            read == [
                "2019-10-01T09:00:00Z[UTC]",
                "1976-11-18T12:34:56.987654321+00:00[UTC]",
                "1976-11-18T12:34:56.987654321+00:00[!UTC]",
                "1976-11-18T12:34:56.987654321-02:30[America/St_Johns]",
                "1970-01-01T12:34:56.987654321+00:00[Europe/London]",
                "1970-01-01T12:34:56.987654321+00:00[!Asia/Seoul]",
                "1970-01-01T12:34:56.987654321+00:00[+01:00]",
                "1970-01-01T12:34:56.987654321+00:00[!-08:00]",
                "1970-01-01T00:00:00.1234567891Z[UTC]",
                "1970-01-01T00:00:00.1234567890Z[UTC]",
                "1976-11-18T15:23:30.1-08:00[-08:00]",
                "1976-11-18T15:23:30.12-08:00[-08:00]",
                "1976-11-18T15:23:30.123-08:00[-08:00]",
                "1976-11-18T15:23:30.1234-08:00[-08:00]",
                "1976-11-18T15:23:30.12345-08:00[-08:00]",
                "1976-11-18T15:23:30.123456-08:00[-08:00]",
                "1976-11-18T15:23:30.1234567-08:00[-08:00]",
                "1976-11-18T15:23:30.12345678-08:00[-08:00]",
                "1976-11-18T15:23:30.123456789-08:00[-08:00]",
            ]
        )
    }

    @Test
    func `the suffixes refused`() throws {
        var seen: Set<String> = []
        let suffixes = try Test262.cases()
            .map { String($0.string.drop { $0 != "[" }) }
            .filter { seen.insert($0).inserted }
        let refused = suffixes.filter { IETF.RFC.`9557`.Suffix(rawValue: $0) == nil }

        #expect(suffixes.count == 105)
        #expect(
            refused == [
                "[U-CA=iso8601]",
                "[u-CA=iso8601]",
                "[FOO=bar]",
                "[!foo=bar]",
                "[UTC][!foo=bar]",
                "[u-ca=iso8601][!foo=bar]",
                "[UTC][!foo=bar][u-ca=iso8601]",
                "[foo=bar][!_foo-bar0=Dont-Ignore-This-99999999999]",
                "[UTC]junk",
                "[UTC][u-ca=iso8601]junk",
                "[UTC][UTC]",
                "[!UTC][UTC]",
                "[UTC][!UTC]",
                "[UTC][u-ca=iso8601][UTC]",
                "[UTC][foo=bar][UTC]",
                "[foo=bar][_foo-bar0=Ignore-This-999999999999]",
                "[?]",
                "[Bad/IANA/00]",
                "[UTC][U-CA=iso8601]",
                "[UTC][u-CA=iso8601]",
                "[UTC][FOO=bar]",
                "[UTC][u-ca=iso8601][!foo=bar]",
                "[−02:00]",
                "[-12:12:59.9]",
                "[-12:12:59]",
                "[-121259]",
                "[+15:59:00]",
                "[-170100]",
                "[UTC][foo=bar][_foo-bar0=Ignore-This-999999999999]",
                "[-08:00]junk",
                "[+01]",
                "[-01]",
            ]
        )
    }

    @Test
    func `every string whose verdict differs from Temporal's has a reason`() throws {
        let cases = try Test262.cases()
        let differing =
            cases
            .filter { (IETF.RFC.`9557`.Timestamp(rawValue: $0.string) != nil) != $0.isReadByTemporal }
            .map(\.string)
        let explained = try Test262.differences().flatMap(\.strings)

        #expect(cases.count == 461)
        #expect(differing.count == 289)
        #expect(differing.sorted() == explained.sorted())
    }
}
