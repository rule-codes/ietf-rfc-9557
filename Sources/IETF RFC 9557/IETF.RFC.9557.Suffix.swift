public import ASCII
public import Binary

extension IETF.RFC.`9557` {

    @frozen public struct Suffix {

        public let timeZone: TimeZone?

        public let calendar: Calendar?

        public let tags: [Suffix.Tag]

        @usableFromInline
        init(__unchecked: Void, timeZone: TimeZone?, calendar: Calendar?, tags: [Suffix.Tag]) {
            self.timeZone = timeZone
            self.calendar = calendar
            self.tags = tags
        }
    }
}

extension IETF.RFC.`9557`.Suffix {

    public init(
        timeZone: IETF.RFC.`9557`.TimeZone? = nil,
        calendar: Calendar? = nil,
        tags: [Tag] = []
    ) throws(Error) {
        if let timeZone {
            try Self.validate(timeZone)
        }
        for index in tags.indices {
            let key = tags[index].key
            guard key != "u-ca", !tags[..<index].contains(where: { $0.key == key }) else {
                throw Error.duplicateKey(key)
            }
        }
        self.init(__unchecked: (), timeZone: timeZone, calendar: calendar, tags: tags)
    }

    private static func validate(_ timeZone: IETF.RFC.`9557`.TimeZone) throws(Error) {
        switch timeZone {
        case .offset(let offset, _):
            do throws(IETF.RFC.`9557`.Validation.Error) {
                try IETF.RFC.`9557`.Validation.validateTimeZoneOffset(offset)
            } catch {
                throw Error.invalidTimeZoneOffset(offset)
            }

        case .iana(let name, _):
            do throws(IETF.RFC.`9557`.Validation.Error) {
                try IETF.RFC.`9557`.Validation.validateTimeZoneName(name)
            } catch {
                throw Error.invalidTimeZoneName(name)
            }
        }
    }
}

extension IETF.RFC.`9557`.Suffix: Hashable {}

extension IETF.RFC.`9557`.Suffix: ASCII.Serializable, Binary.Serializable {

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {

        if let tz = value.timeZone {
            buffer.append(ASCII.Code.leftSquareBracket)
            if tz.isCritical {
                buffer.append(ASCII.Code.exclamationPoint)
            }
            buffer.append(contentsOf: tz.identifier.utf8.lazy.map(ASCII.Code.init(validated:)))
            buffer.append(ASCII.Code.rightSquareBracket)
        }

        if let cal = value.calendar {
            buffer.append(ASCII.Code.leftSquareBracket)
            if cal.isCritical {
                buffer.append(ASCII.Code.exclamationPoint)
            }
            buffer.append(contentsOf: "u-ca".utf8.lazy.map(ASCII.Code.init(validated:)))
            buffer.append(ASCII.Code.equalsSign)
            buffer.append(contentsOf: cal.identifier.utf8.lazy.map(ASCII.Code.init(validated:)))
            buffer.append(ASCII.Code.rightSquareBracket)
        }

        for tag in value.tags {
            IETF.RFC.`9557`.Suffix.Tag.serialize(tag, into: &buffer)
        }
    }

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        serializeBytes(value, into: &buffer)
    }

    private static func serializeBytes<Buffer: RangeReplaceableCollection>(
        _ suffix: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {

        if let tz = suffix.timeZone {
            buffer.append(ASCII.Code.leftSquareBracket.byte)
            if tz.isCritical {
                buffer.append(ASCII.Code.exclamationPoint.byte)
            }
            buffer.append(contentsOf: tz.identifier.utf8.lazy.map(Byte.init(bitPattern:)))
            buffer.append(ASCII.Code.rightSquareBracket.byte)
        }

        if let cal = suffix.calendar {
            buffer.append(ASCII.Code.leftSquareBracket.byte)
            if cal.isCritical {
                buffer.append(ASCII.Code.exclamationPoint.byte)
            }
            buffer.append(contentsOf: "u-ca".utf8.lazy.map(Byte.init(bitPattern:)))
            buffer.append(ASCII.Code.equalsSign.byte)
            buffer.append(contentsOf: cal.identifier.utf8.lazy.map(Byte.init(bitPattern:)))
            buffer.append(ASCII.Code.rightSquareBracket.byte)
        }

        for tag in suffix.tags {
            IETF.RFC.`9557`.Suffix.Tag.serialize(tag, into: &buffer)
        }
    }
}

extension IETF.RFC.`9557`.Suffix: ASCII.Parseable {

    @inlinable
    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(ascii: string.utf8.lazy.map(Byte.init(bitPattern:)))
    }

    @inlinable
    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        guard !bytes.isEmpty else {
            throw Error.empty
        }

        var timeZone: IETF.RFC.`9557`.TimeZone? = nil
        var calendar: Calendar? = nil
        var calendarsDiffer = false
        var tags: [IETF.RFC.`9557`.Suffix.Tag] = []
        var seenKeys = Set<String>()

        var rest = bytes.dropFirst(0)
        while let open = rest.first {
            guard open == ASCII.Code.leftSquareBracket.byte else {
                throw Error.malformedBrackets(String(decoding: bytes, as: UTF8.self))
            }
            let inside = rest.dropFirst()
            let content = inside.prefix { $0 != ASCII.Code.rightSquareBracket.byte }
            rest = inside.dropFirst(content.count)
            guard rest.popFirst() != nil else {
                throw Error.malformedBrackets(String(decoding: bytes, as: UTF8.self))
            }

            let critical = content.first == ASCII.Code.exclamationPoint.byte
            let tagContent = content.dropFirst(critical ? 1 : 0)
            guard let first = tagContent.first else {
                throw Error.emptyTag
            }

            let keyBytes = tagContent.prefix { $0 != ASCII.Code.equalsSign.byte }
            let assignment = tagContent.dropFirst(keyBytes.count)

            if !assignment.isEmpty {
                let valueBytes = assignment.dropFirst()

                guard keyBytes.isEmpty || !valueBytes.isEmpty else {
                    throw Error.invalidValue("")
                }

                let key = String(decoding: keyBytes, as: UTF8.self)
                let values = Tag.values(in: valueBytes)

                let tag: IETF.RFC.`9557`.Suffix.Tag
                do throws(IETF.RFC.`9557`.Suffix.Tag.Error) {
                    tag = try IETF.RFC.`9557`.Suffix.Tag(key: key, values: values, critical: critical)
                } catch {
                    if critical, case .experimentalKey = error {
                        throw Error.criticalExperimentalTag(key)
                    }
                    throw Error(error)
                }

                if key == "u-ca" {
                    let named = Calendar.named(by: tag)
                    let kept = calendar ?? named
                    let isCritical = kept.isCritical || named.isCritical
                    calendarsDiffer = calendarsDiffer || kept.identifier != named.identifier
                    guard !isCritical || !calendarsDiffer else {
                        throw Error.duplicateKey(key)
                    }
                    calendar = isCritical ? kept.critical : kept
                } else if seenKeys.insert(key).inserted {
                    tags.append(tag)
                }
            } else {

                guard timeZone == nil else {
                    throw Error.multipleTimeZones
                }

                let tzString = String(decoding: tagContent, as: UTF8.self)

                guard calendar == nil, tags.isEmpty else {
                    throw Error.timeZoneAfterTag(tzString)
                }

                if first == ASCII.Code.plus.byte || first == ASCII.Code.hyphen.byte {
                    do throws(IETF.RFC.`9557`.Validation.Error) {
                        try IETF.RFC.`9557`.Validation.validateTimeZoneOffset(tzString)
                    } catch {
                        throw Error.invalidTimeZoneOffset(tzString)
                    }
                    timeZone = .offset(tzString, critical: critical)
                } else {
                    do throws(IETF.RFC.`9557`.Validation.Error) {
                        try IETF.RFC.`9557`.Validation.validateTimeZoneName(tzString)
                    } catch {
                        throw Error.invalidTimeZoneName(tzString)
                    }
                    timeZone = .iana(tzString, critical: critical)
                }
            }
        }

        self.init(__unchecked: (), timeZone: timeZone, calendar: calendar, tags: tags)
    }
}

extension IETF.RFC.`9557`.Suffix: Swift::RawRepresentable {
    public typealias RawValue = String

    public var rawValue: String {
        String(decoding: serialized, as: UTF8.self)
    }

    public init?(rawValue: String) {
        do throws(Error) {
            try self.init(rawValue)
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`9557`.Suffix: CustomStringConvertible {

    public var description: String {
        String(decoding: serialized, as: UTF8.self)
    }
}

extension IETF.RFC.`9557`.Suffix {

    public var hasCriticalComponents: Bool {
        timeZone?.isCritical == true || calendar?.isCritical == true
    }
}
