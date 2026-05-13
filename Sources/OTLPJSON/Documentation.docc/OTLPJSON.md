# ``OTLPJSON``

OTLP/HTTP/JSON encoder for traces / logs / metrics — Sendable, Foundation-free.

## Overview

`OTLPJSON` emits canonical OTLP/HTTP/JSON for the three OTLP signals (traces, logs, metrics). It reuses the existing `OTLP.*` Swift message types from swift-otlp-exporter, swift-tracing-otlp, and swift-log-otlp.

```swift
import OTLPJSON
import TracingOTLP

let req: OTLP.ExportTraceServiceRequest = ...
let json: String = OTLPJSON.encodeTraces(req)
```

Output follows proto3 JSON mapping per OTLP § 6: 64-bit integers as JSON strings, bytes as base64, default values omitted, `NaN` / `±Infinity` as JSON strings.

Per [RFC-0019](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0019-phase-14-anchor-otlp-cross-signal.md), this is Tranche 14A of Phase 14's OTLP cross-signal wave.

## Topics

### Encoding

- ``OTLPJSON/encodeTraces(_:)``
- ``OTLPJSON/encodeLogs(_:)``
- ``OTLPJSON/encodeMetrics(_:)``
