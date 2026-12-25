#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import ASCII
    import Byte
    import Calendar
    import Calendar_Gregorian
    import IETF_RFC_3339
    import IETF_RFC_9557
    import Testing

    extension Allocations {
        static let unbracketed: [Byte] = [Byte(bitPattern: 1)]

        static func dateTime() throws -> IETF.RFC.`3339`.DateTime {
            try IETF.RFC.`3339`.DateTime(
                time: Calendar.Moment<Calendar.Gregorian.Date>(
                    date: Calendar.Gregorian.Year.Month(year: Calendar.Gregorian.Year(rawValue: 2026), month: .january).first
                )
            )
        }

        static func tag() throws -> IETF.RFC.`9557`.Suffix.Tag {
            try IETF.RFC.`9557`.Suffix.Tag(key: "a", values: ["a", "b"], critical: false)
        }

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

        @Test
        func `IETF.RFC.9557.Timestamp.init(_:) carries the RFC 3339 parse and its error`() {
            Self.record("IETF.RFC.`9557`.Timestamp.init(_:)", expected: 2) {
                do throws(IETF.RFC.`9557`.Timestamp.Error) {
                    Benchmark.consume(try IETF.RFC.`9557`.Timestamp("a"))
                } catch {}
            }
        }

        @Test
        func `IETF.RFC.9557.Suffix.init(_:) keeps the refused input in its error`() {
            Self.record("IETF.RFC.`9557`.Suffix.init(_:)", expected: 1) {
                do throws(IETF.RFC.`9557`.Suffix.Error) {
                    Benchmark.consume(try IETF.RFC.`9557`.Suffix("a"))
                } catch {}
            }
        }

        @Test
        func `IETF.RFC.9557.Timestamp.serialize(_:into:) writes ascii codes into a buffer with room`() throws {
            let timestamp = IETF.RFC.`9557`.Timestamp(base: try Self.dateTime())
            var buffer: [ASCII.Code] = []
            buffer.reserveCapacity(64)
            Self.record(
                "IETF.RFC.`9557`.Timestamp.serialize(_: IETF.RFC.`9557`.Timestamp, into: inout Buffer) where Buffer.Element == ASCII.Code, Buffer: RangeReplaceableCollection",
                expected: 0
            ) {
                IETF.RFC.`9557`.Timestamp.serialize(timestamp, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }

        @Test
        func `IETF.RFC.9557.Timestamp.serialize(_:into:) writes bytes into a buffer with room`() throws {
            let timestamp = IETF.RFC.`9557`.Timestamp(base: try Self.dateTime())
            var buffer: [Byte] = []
            buffer.reserveCapacity(64)
            Self.record(
                "IETF.RFC.`9557`.Timestamp.serialize(_: IETF.RFC.`9557`.Timestamp, into: inout Buffer) where Buffer.Element == Byte, Buffer: RangeReplaceableCollection",
                expected: 0
            ) {
                IETF.RFC.`9557`.Timestamp.serialize(timestamp, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }

        @Test
        func `IETF.RFC.9557.Suffix.Tag.serialize(_:into:) writes ascii codes into a buffer with room`() throws {
            let tag = try Self.tag()
            var buffer: [ASCII.Code] = []
            buffer.reserveCapacity(64)
            Self.record(
                "IETF.RFC.`9557`.Suffix.Tag.serialize(_: IETF.RFC.`9557`.Suffix.Tag, into: inout Buffer) where Buffer.Element == ASCII.Code, Buffer: RangeReplaceableCollection",
                expected: 0
            ) {
                IETF.RFC.`9557`.Suffix.Tag.serialize(tag, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }

        @Test
        func `IETF.RFC.9557.Suffix.Tag.serialize(_:into:) writes bytes into a buffer with room`() throws {
            let tag = try Self.tag()
            var buffer: [Byte] = []
            buffer.reserveCapacity(64)
            Self.record(
                "IETF.RFC.`9557`.Suffix.Tag.serialize(_: IETF.RFC.`9557`.Suffix.Tag, into: inout Buffer) where Buffer.Element == Byte, Buffer: RangeReplaceableCollection",
                expected: 0
            ) {
                IETF.RFC.`9557`.Suffix.Tag.serialize(tag, into: &buffer)
                Benchmark.consume(buffer.count)
            }
        }

        @Test
        func `IETF.RFC.9557.Suffix.Tag.rawValue makes at most one allocation`() throws {
            let tag = try Self.tag()
            Self.record("IETF.RFC.`9557`.Suffix.Tag.rawValue", expected: 1) {
                Benchmark.consume(tag.rawValue)
            }
        }

        @Test
        func `IETF.RFC.9557.Suffix.Tag.description makes at most one allocation`() throws {
            let tag = try Self.tag()
            Self.record("IETF.RFC.`9557`.Suffix.Tag.description", expected: 1) {
                Benchmark.consume(tag.description)
            }
        }
    }
#endif
