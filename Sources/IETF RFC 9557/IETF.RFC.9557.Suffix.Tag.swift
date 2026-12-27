public import ASCII
public import Binary

extension IETF.RFC.`9557`.Suffix {

    @frozen public struct Tag {

        public let key: String

        public let values: [String]

        public let critical: Bool

        public init(key: String, values: [String], critical: Bool) throws(Error) {
            guard !key.isEmpty else {
                throw Error.emptyKey
            }

            do throws(IETF.RFC.`9557`.Validation.Error) {
                try IETF.RFC.`9557`.Validation.validateSuffixKey(key)
            } catch {
                throw Error.invalidKey(key)
            }

            guard !IETF.RFC.`9557`.Validation.isExperimentalKey(key) else {
                throw Error.experimentalKey(key)
            }

            guard !critical || IETF.RFC.`9557`.Validation.isRegisteredKey(key) else {
                throw Error.criticalTagNotSupported(key)
            }

            guard !values.isEmpty else {
                throw Error.emptyValues
            }

            for value in values {
                do throws(IETF.RFC.`9557`.Validation.Error) {
                    try IETF.RFC.`9557`.Validation.validateSuffixValue(value)
                } catch {
                    throw Error.invalidValue(value)
                }
            }

            self.key = key
            self.values = values
            self.critical = critical
        }
    }
}

extension IETF.RFC.`9557`.Suffix.Tag: Hashable {}

extension IETF.RFC.`9557`.Suffix.Tag: ASCII.Serializable, Binary.Serializable {

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == ASCII.Code {
        buffer.append(ASCII.Code.leftSquareBracket)
        if value.critical {
            buffer.append(ASCII.Code.exclamationPoint)
        }
        buffer.append(contentsOf: value.key.utf8.lazy.map(ASCII.Code.init(validated:)))
        buffer.append(ASCII.Code.equalsSign)
        var first = true
        for tagValue in value.values {
            if !first {
                buffer.append(ASCII.Code.hyphen)
            }
            buffer.append(contentsOf: tagValue.utf8.lazy.map(ASCII.Code.init(validated:)))
            first = false
        }
        buffer.append(ASCII.Code.rightSquareBracket)
    }

    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        serializeBytes(value, into: &buffer)
    }

    private static func serializeBytes<Buffer: RangeReplaceableCollection>(
        _ tag: Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        buffer.append(ASCII.Code.leftSquareBracket.byte)
        if tag.critical {
            buffer.append(ASCII.Code.exclamationPoint.byte)
        }
        buffer.append(contentsOf: tag.key.utf8.lazy.map(Byte.init(bitPattern:)))
        buffer.append(ASCII.Code.equalsSign.byte)
        var first = true
        for value in tag.values {
            if !first {
                buffer.append(ASCII.Code.hyphen.byte)
            }
            buffer.append(contentsOf: value.utf8.lazy.map(Byte.init(bitPattern:)))
            first = false
        }
        buffer.append(ASCII.Code.rightSquareBracket.byte)
    }
}

extension IETF.RFC.`9557`.Suffix.Tag: ASCII.Parseable {

    @inlinable
    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(ascii: string.utf8.lazy.map(Byte.init(bitPattern:)))
    }

    @inlinable
    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        guard !bytes.isEmpty else {
            throw Error.emptyKey
        }

        guard bytes.allSatisfy({ $0.bitPattern < 0x80 }) else {
            throw Error.invalidKey(String(decoding: bytes, as: UTF8.self))
        }

        let closed = bytes.suffix(1).first == ASCII.Code.rightSquareBracket.byte
        let opened = bytes.dropFirst(bytes.first == ASCII.Code.leftSquareBracket.byte ? 1 : 0)
        let content = opened.dropLast(closed ? 1 : 0)
        let critical = content.first == ASCII.Code.exclamationPoint.byte
        let pair = content.dropFirst(critical ? 1 : 0)
        let key = pair.prefix { $0 != ASCII.Code.equalsSign.byte }
        let assignment = pair.drop { $0 != ASCII.Code.equalsSign.byte }

        guard !key.isEmpty, !assignment.isEmpty else {
            throw Error.emptyKey
        }

        try self.init(
            key: String(decoding: key, as: UTF8.self),
            values: Self.values(in: assignment.dropFirst()),
            critical: critical
        )
    }

    @inlinable
    static func values<Bytes: Swift::Collection>(in bytes: Bytes) -> [String]
    where Bytes.Element == Byte {
        var values: [String] = []
        var rest = bytes.dropFirst(0)
        while true {
            let value = rest.prefix { $0 != ASCII.Code.hyphen.byte }
            values.append(String(decoding: value, as: UTF8.self))
            rest = rest.dropFirst(value.count)
            guard rest.popFirst() != nil else { return values }
        }
    }
}

extension IETF.RFC.`9557`.Suffix.Tag: Swift::RawRepresentable {
    public typealias RawValue = String

    public var rawValue: String {
        description
    }

    public init?(rawValue: String) {
        do throws(Error) {
            try self.init(rawValue)
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`9557`.Suffix.Tag: CustomStringConvertible {

    public var description: String {
        let length = values.reduce(3 + key.utf8.count) { $0 &+ 1 &+ $1.utf8.count }
        var bytes: [Byte] = []
        bytes.reserveCapacity(length)
        Self.serialize(self, into: &bytes)
        return String(decoding: bytes, as: UTF8.self)
    }
}
