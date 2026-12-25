# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [0.3.0] - 2026-12-25

### Changed

- Depends on swift-otlp-exporter 1.0 (was 0.x), so the package can share a build with the rest of the ecosystem (RFC-0054). In SwiftPM, `from: "0.1.0"` stops below 1.0.0. The 1.0 APIs match the last 0.x, so nothing else changes. Also moves to swift-tracing-otlp 0.5 and swift-log-otlp 0.5, which are on the same 1.0 dependency.

## [0.2.0] - 2026-12-20

### Changed
- Depends on swift-base64 1.0 (was 0.x), so the package can share a build with the rest of the ecosystem (RFC-0054). In SwiftPM, `from: "0.1.0"` stops below 1.0.0. The 1.0 APIs match the last 0.x, so nothing else changes. Also raises the floors to swift-otlp-exporter 0.2, swift-tracing-otlp 0.4 and swift-log-otlp 0.4, which are on the same 1.0 dependencies.
- Minimum toolchain raised to Swift 6.4 (`swift-tools-version: 6.4`), per [RFC-0044](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0044-swift-6.4-toolchain-floor.md). CI now builds and tests on Swift 6.4 on macOS and Linux. No source or API changes.

## [0.1.0] - 2026-05-13

### Added
- `OTLPJSON.encodeTraces(_:) -> String` — `OTLP.ExportTraceServiceRequest` → OTLP/HTTP/JSON.
- `OTLPJSON.encodeLogs(_:) -> String` — `OTLP.ExportLogsServiceRequest` → OTLP/HTTP/JSON.
- `OTLPJSON.encodeMetrics(_:) -> String` — `OTLP.ExportMetricsServiceRequest` → OTLP/HTTP/JSON.
- Internal `JSONBuilder` — hand-rolled JSON writer (no swift-json tree dep) implementing proto3 JSON mapping (64-bit ints as strings, NaN/Inf as strings, bytes as base64).
- Internal `EncodeCommon` for `OTLP.AnyValue` / `KeyValue` / `Resource` / `InstrumentationScope` — shared across the three signals.
- Internal `EncodeTraces` / `EncodeLogs` / `EncodeMetrics` — per-signal walkers.
- 40 tests across 5 suites covering JSONBuilder primitives, common types, traces, logs, and metrics. Includes proto3-mapping-specific cases (64-bit-as-string, NaN/Inf, base64 bytes).

### Dependencies
- `swift-base64` 0.1+ — base64 byte encoding.
- `swift-otlp-exporter` 0.1+ — `OTLP.*` common types + metrics.
- `swift-tracing-otlp` 0.1+ — trace types.
- `swift-log-otlp` 0.1+ — log types.

(No swift-json, no swift-crypto, no Foundation.)

### Source attribution
- Clean-room Swift implementation of the OTLP/HTTP/JSON encoding per the OpenTelemetry Protocol specification § 6 (proto3 JSON mapping). No code derived from third-party encoders.

### Limitations (out of scope for v0.1)
- OTLP/gRPC encoding.
- JSON → OTLP decoder (encoder-only).
- HTTP client wiring (callers handle).
- OTLP/HTTP/protobuf transport (already in swift-tracing-otlp / swift-log-otlp / swift-otlp-exporter).
- JSON-Lines streaming.
- Enum-as-string encoding option (integer-only in v0.1).
