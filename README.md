# iso-9075

Use this package to hold a SQL statement as an engine-neutral ISO.9075.Fragment (raw SQL mixed with bound ISO.9075.Value s, delimited ISO.9075.Identifier s and dialect-spelled ISO.9075.Keyword s), to turn it into SQL plus bindings for one engine through an ISO.9075.Dialect , or to write ISO 9075 literals with ISO.9075.Literal .

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/iso-9075", branch: "main")`
- `.product(name: "ISO 9075", package: "iso-9075")`
- `.product(name: "ISO 9075 Call-Level Interface", package: "iso-9075")`, which needs `traits: ["Interface"]` on the `.package` line
- `.product(name: "ISO 9075 Information Schema", package: "iso-9075")`
- `.product(name: "ISO 9075 Test Support", package: "iso-9075")`

## Products

- `ISO 9075` (library)
- `ISO 9075 Call-Level Interface` (library)
- `ISO 9075 Information Schema` (library)
- `ISO 9075 Test Support` (library)

## Traits

- `Interface`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### ISO_9075

- `ISO.9075` (enum)
- `ISO.9075.2` (enum)
- `ISO.9075.2.Dialect` (protocol)
- `ISO.9075.2.Fragment` (struct)
- `ISO.9075.2.Fragment.Segment` (enum)
- `ISO.9075.2.Fragment.StringInterpolation` (struct)
- `ISO.9075.2.Identifier` (struct)
- `ISO.9075.2.Keyword` (enum)
- `ISO.9075.2.Literal` (enum)
- `ISO.9075.2.Rendering` (struct)
- `ISO.9075.2.Value` (enum)
- `ISO.9075.2.Value.Failure` (struct)
- `ISO.9075.2.Value.Kind` (enum)
- `ISO.9075.Dialect` (typealias)
- `ISO.9075.Fragment` (typealias)
- `ISO.9075.Identifier` (typealias)
- `ISO.9075.Keyword` (typealias)
- `ISO.9075.Literal` (typealias)
- `ISO.9075.Rendering` (typealias)
- `ISO.9075.Value` (typealias)

### ISO_9075_Call_Level_Interface

- `ISO.9075.3` (enum)
- `ISO.9075.3.Connection` (protocol)
- `ISO.9075.3.Database` (protocol)
- `ISO.9075.3.Diagnostic` (struct)
- `ISO.9075.3.Diagnostic.State` (struct)
- `ISO.9075.3.Error` (enum)
- `ISO.9075.3.Failure` (enum)
- `ISO.9075.3.Iteration` (enum)
- `ISO.9075.3.Reader` (protocol)
- `ISO.9075.3.Row` (protocol)
- `ISO.9075.3.Transaction` (enum)
- `ISO.9075.Connection` (typealias)
- `ISO.9075.Database` (typealias)
- `ISO.9075.Diagnostic` (typealias)
- `ISO.9075.Error` (typealias)
- `ISO.9075.Failure` (typealias)
- `ISO.9075.Iteration` (typealias)
- `ISO.9075.Reader` (typealias)
- `ISO.9075.Row` (typealias)
- `ISO.9075.Transaction` (typealias)

### ISO_9075_Information_Schema

- `ISO.9075.11` (enum)
- `ISO.9075.11.Schema` (struct)
- `ISO.9075.11.Schema.Column` (struct)
- `ISO.9075.11.Schema.Table` (struct)
- `ISO.9075.Schema` (typealias)
