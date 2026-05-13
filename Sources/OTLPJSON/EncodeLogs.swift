// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

import Bytes
import OTLPExporter
import LogOTLP

internal enum EncodeLogs {
    static func encodeExportRequest(
        _ req: OTLP.ExportLogsServiceRequest,
        to b: inout JSONBuilder
    ) {
        b.beginObject()
        b.key("resourceLogs")
        b.beginArray()
        for rl in req.resourceLogs {
            encodeResourceLogs(rl, to: &b)
        }
        b.endArray()
        b.endObject()
    }

    static func encodeResourceLogs(_ rl: OTLP.ResourceLogs, to b: inout JSONBuilder) {
        b.beginObject()
        b.key("resource")
        EncodeCommon.encodeResource(rl.resource, to: &b)
        b.key("scopeLogs")
        b.beginArray()
        for sl in rl.scopeLogs {
            encodeScopeLogs(sl, to: &b)
        }
        b.endArray()
        if !rl.schemaURL.isEmpty {
            b.key("schemaUrl")
            b.appendString(rl.schemaURL)
        }
        b.endObject()
    }

    static func encodeScopeLogs(_ sl: OTLP.ScopeLogs, to b: inout JSONBuilder) {
        b.beginObject()
        b.key("scope")
        EncodeCommon.encodeScope(sl.scope, to: &b)
        b.key("logRecords")
        b.beginArray()
        for log in sl.logRecords {
            encodeLogRecord(log, to: &b)
        }
        b.endArray()
        if !sl.schemaURL.isEmpty {
            b.key("schemaUrl")
            b.appendString(sl.schemaURL)
        }
        b.endObject()
    }

    static func encodeLogRecord(_ log: OTLP.LogRecord, to b: inout JSONBuilder) {
        b.beginObject()
        if log.timeUnixNano != 0 {
            b.key("timeUnixNano")
            b.appendUInt64(log.timeUnixNano)
        }
        if log.observedTimeUnixNano != 0 {
            b.key("observedTimeUnixNano")
            b.appendUInt64(log.observedTimeUnixNano)
        }
        if log.severityNumber != .unspecified {
            b.key("severityNumber")
            b.appendUInt32(log.severityNumber.rawValue)
        }
        if !log.severityText.isEmpty {
            b.key("severityText")
            b.appendString(log.severityText)
        }
        if let body = log.body {
            b.key("body")
            EncodeCommon.encodeAnyValue(body, to: &b)
        }
        b.key("attributes")
        b.beginArray()
        for kv in log.attributes {
            EncodeCommon.encodeKeyValue(kv, to: &b)
        }
        b.endArray()
        if log.droppedAttributesCount != 0 {
            b.key("droppedAttributesCount")
            b.appendUInt32(log.droppedAttributesCount)
        }
        if log.flags != 0 {
            b.key("flags")
            b.appendUInt32(log.flags)
        }
        // Cross-signal correlation (Phase 14 14C hook).
        if log.traceID.count > 0 {
            b.key("traceId")
            b.appendBytes(Array(log.traceID.storage))
        }
        if log.spanID.count > 0 {
            b.key("spanId")
            b.appendBytes(Array(log.spanID.storage))
        }
        if !log.eventName.isEmpty {
            b.key("eventName")
            b.appendString(log.eventName)
        }
        b.endObject()
    }
}
