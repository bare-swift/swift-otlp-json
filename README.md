# swift-otlp-json

OTLP/HTTP/JSON encoder for traces / logs / metrics — Sendable, Foundation-free.

Part of the [bare-swift](https://github.com/bare-swift) ecosystem. Reuses the canonical OTLP Swift message types from [swift-otlp-exporter](https://github.com/bare-swift/swift-otlp-exporter), [swift-tracing-otlp](https://github.com/bare-swift/swift-tracing-otlp), and [swift-log-otlp](https://github.com/bare-swift/swift-log-otlp); emits canonical proto3-JSON-mapping output per OTLP § 6.

## Install

```swift
.package(url: "https://github.com/bare-swift/swift-otlp-json.git", from: "0.2.0")
```

```swift
.product(name: "OTLPJSON", package: "swift-otlp-json")
```

## Usage

```swift
import OTLPJSON
import TracingOTLP   // for OTLP.ExportTraceServiceRequest
import OTLPExporter  // for OTLP.* common types

let req: OTLP.ExportTraceServiceRequest = ...
let json: String = OTLPJSON.encodeTraces(req)
// Wire to your HTTP client with Content-Type: application/json
```

## Public API

- `OTLPJSON.encodeTraces(_:) -> String` — `OTLP.ExportTraceServiceRequest` → canonical OTLP/HTTP/JSON.
- `OTLPJSON.encodeLogs(_:) -> String` — `OTLP.ExportLogsServiceRequest` → JSON.
- `OTLPJSON.encodeMetrics(_:) -> String` — `OTLP.ExportMetricsServiceRequest` → JSON.

No error enum — encoding is total.

## Encoding rules (proto3 JSON mapping per OTLP § 6)

- Proto3 snake_case field names → JSON lowerCamelCase.
- 64-bit integers (int64 / uint64 / fixed64) → JSON strings.
- Bytes → base64 JSON strings (RFC 4648 standard variant).
- Enums → JSON integers.
- Default values omitted (empty string / zero / false / empty bytes).
- Repeated fields → JSON arrays. Empty arrays emitted as `[]`.
- `NaN` / `±Infinity` doubles → JSON strings `"NaN"` / `"Infinity"` / `"-Infinity"`.

## Out of scope for v0.1

- **OTLP/gRPC encoding.** Separate spec.
- **JSON → OTLP decoder.** v0.1 is encoder-only.
- **HTTP client wiring.** Callers send the JSON themselves.
- **OTLP/HTTP/protobuf transport.** Already exists in the three existing packages.
- **JSON-Lines streaming.** v0.2 if needed.

## Dependencies

- `swift-base64` 0.1+ — base64 byte encoding.
- `swift-otlp-exporter` 0.1+ — `OTLP.*` common types + metrics types.
- `swift-tracing-otlp` 0.1+ — trace message types.
- `swift-log-otlp` 0.1+ — log message types.

(No swift-json, no swift-crypto, no Foundation.)

## Documentation

Full DocC: <https://bare-swift.github.io/swift-otlp-json/>

## License

Apache 2.0 with LLVM exception. See [LICENSE](./LICENSE) and [NOTICE](./NOTICE).
