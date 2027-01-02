# ietf-rfc-9557

An independent implementation of IETF RFC 9557. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you need to read or write timestamps that carry a time zone name, a calendar or other tags in brackets after an RFC 3339 date-time, as in 1996-12-19T16:39:57-08:00[America/Los_Angeles][u-ca=hebrew].

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

Besides its own tests, this package is covered by the public test data of test262.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-9557", branch: "main")`
- `.product(name: "IETF RFC 9557", package: "ietf-rfc-9557")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 9557` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_9557

- `IETF.RFC.9557` (enum)
- `IETF.RFC.9557.Suffix` (struct)
- `IETF.RFC.9557.Suffix.Calendar` (struct)
- `IETF.RFC.9557.Suffix.Error` (enum)
- `IETF.RFC.9557.Suffix.RawValue` (typealias)
- `IETF.RFC.9557.Suffix.Tag` (struct)
- `IETF.RFC.9557.Suffix.Tag.Error` (enum)
- `IETF.RFC.9557.Suffix.Tag.RawValue` (typealias)
- `IETF.RFC.9557.TimeZone` (enum)
- `IETF.RFC.9557.Timestamp` (struct)
- `IETF.RFC.9557.Timestamp.Error` (enum)
- `IETF.RFC.9557.Timestamp.RawValue` (typealias)
- `IETF.RFC.9557.Validation` (enum)
- `IETF.RFC.9557.Validation.Error` (enum)

## Notice

The notices of third-party material are in [NOTICE.md](NOTICE.md).
