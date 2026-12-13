#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import IETF_RFC_9557
    import Testing

    extension Allocations {
        static let unbracketed: [Byte] = [Byte(bitPattern: 1)]

        @Test
        func `IETF.RFC.9557.Suffix.init(ascii:) keeps the refused input in its error`() {
            Self.record("IETF.RFC.`9557`.Suffix.init(ascii:)", expected: 1) {
                do throws(IETF.RFC.`9557`.Suffix.Error) {
                    Benchmark.consume(try IETF.RFC.`9557`.Suffix(ascii: Self.unbracketed))
                } catch {}
            }
        }

        @Test
        func `IETF.RFC.9557.Suffix.init(rawValue:) keeps the refused input in its error`() {
            Self.record("IETF.RFC.`9557`.Suffix.init(rawValue:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`9557`.Suffix(rawValue: "a"))
            }
        }

        @Test
        func `IETF.RFC.9557.Timestamp.init(ascii:) carries the RFC 3339 parse and its error`() {
            Self.record("IETF.RFC.`9557`.Timestamp.init(ascii:)", expected: 3) {
                do throws(IETF.RFC.`9557`.Timestamp.Error) {
                    Benchmark.consume(try IETF.RFC.`9557`.Timestamp(ascii: Self.unbracketed))
                } catch {}
            }
        }

        @Test
        func `IETF.RFC.9557.Timestamp.init(rawValue:) carries the RFC 3339 parse and its error`() {
            Self.record("IETF.RFC.`9557`.Timestamp.init(rawValue:)", expected: 2) {
                Benchmark.consume(IETF.RFC.`9557`.Timestamp(rawValue: "a"))
            }
        }
    }
#endif
