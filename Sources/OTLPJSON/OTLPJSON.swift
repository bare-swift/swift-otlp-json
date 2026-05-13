// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

import OTLPExporter
import TracingOTLP
import LogOTLP

/// Sendable, Foundation-free OTLP/HTTP/JSON encoder.
///
/// Three top-level entry points encode the canonical OTLP export-request
/// types to JSON per the OTLP specification § 6 (proto3 JSON mapping).
/// Reuses the existing Swift message types from swift-otlp-exporter,
/// swift-tracing-otlp, and swift-log-otlp.
///
/// ```swift
/// import OTLPJSON
/// import TracingOTLP
///
/// let req: OTLP.ExportTraceServiceRequest = ...
/// let json: String = OTLPJSON.encodeTraces(req)
/// // POST json to your OTLP collector with Content-Type: application/json
/// ```
///
/// Per [RFC-0019](https://github.com/bare-swift/bare-swift/blob/main/rfcs/0019-phase-14-anchor-otlp-cross-signal.md),
/// this is Tranche 14A of Phase 14's OTLP cross-signal wave.
public enum OTLPJSON: Sendable {
    /// Encode an OTLP traces export request to canonical OTLP/HTTP/JSON.
    public static func encodeTraces(_ request: OTLP.ExportTraceServiceRequest) -> String {
        var b = JSONBuilder()
        EncodeTraces.encodeExportRequest(request, to: &b)
        return b.finalize()
    }

    /// Encode an OTLP logs export request to canonical OTLP/HTTP/JSON.
    public static func encodeLogs(_ request: OTLP.ExportLogsServiceRequest) -> String {
        var b = JSONBuilder()
        EncodeLogs.encodeExportRequest(request, to: &b)
        return b.finalize()
    }

    /// Encode an OTLP metrics export request to canonical OTLP/HTTP/JSON.
    public static func encodeMetrics(_ request: OTLP.ExportMetricsServiceRequest) -> String {
        var b = JSONBuilder()
        EncodeMetrics.encodeExportRequest(request, to: &b)
        return b.finalize()
    }
}
