// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

import Bytes
import OTLPExporter
import TracingOTLP

internal enum EncodeTraces {
    static func encodeExportRequest(
        _ req: OTLP.ExportTraceServiceRequest,
        to b: inout JSONBuilder
    ) {
        b.beginObject()
        b.key("resourceSpans")
        b.beginArray()
        for rs in req.resourceSpans {
            encodeResourceSpans(rs, to: &b)
        }
        b.endArray()
        b.endObject()
    }

    static func encodeResourceSpans(_ rs: OTLP.ResourceSpans, to b: inout JSONBuilder) {
        b.beginObject()
        b.key("resource")
        EncodeCommon.encodeResource(rs.resource, to: &b)
        b.key("scopeSpans")
        b.beginArray()
        for ss in rs.scopeSpans {
            encodeScopeSpans(ss, to: &b)
        }
        b.endArray()
        if !rs.schemaURL.isEmpty {
            b.key("schemaUrl")
            b.appendString(rs.schemaURL)
        }
        b.endObject()
    }

    static func encodeScopeSpans(_ ss: OTLP.ScopeSpans, to b: inout JSONBuilder) {
        b.beginObject()
        b.key("scope")
        EncodeCommon.encodeScope(ss.scope, to: &b)
        b.key("spans")
        b.beginArray()
        for span in ss.spans {
            encodeSpan(span, to: &b)
        }
        b.endArray()
        if !ss.schemaURL.isEmpty {
            b.key("schemaUrl")
            b.appendString(ss.schemaURL)
        }
        b.endObject()
    }

    static func encodeSpan(_ span: OTLP.Span, to b: inout JSONBuilder) {
        b.beginObject()
        b.key("traceId")
        b.appendBytes(Array(span.traceID.storage))
        b.key("spanId")
        b.appendBytes(Array(span.spanID.storage))
        if !span.traceState.isEmpty {
            b.key("traceState")
            b.appendString(span.traceState)
        }
        if span.parentSpanID.count > 0 {
            b.key("parentSpanId")
            b.appendBytes(Array(span.parentSpanID.storage))
        }
        b.key("name")
        b.appendString(span.name)
        b.key("kind")
        b.appendUInt32(span.kind.rawValue)
        b.key("startTimeUnixNano")
        b.appendUInt64(span.startTimeUnixNano)
        b.key("endTimeUnixNano")
        b.appendUInt64(span.endTimeUnixNano)
        b.key("attributes")
        b.beginArray()
        for kv in span.attributes {
            EncodeCommon.encodeKeyValue(kv, to: &b)
        }
        b.endArray()
        if span.droppedAttributesCount != 0 {
            b.key("droppedAttributesCount")
            b.appendUInt32(span.droppedAttributesCount)
        }
        if !span.events.isEmpty {
            b.key("events")
            b.beginArray()
            for event in span.events {
                encodeEvent(event, to: &b)
            }
            b.endArray()
        }
        if span.droppedEventsCount != 0 {
            b.key("droppedEventsCount")
            b.appendUInt32(span.droppedEventsCount)
        }
        if !span.links.isEmpty {
            b.key("links")
            b.beginArray()
            for link in span.links {
                encodeLink(link, to: &b)
            }
            b.endArray()
        }
        if span.droppedLinksCount != 0 {
            b.key("droppedLinksCount")
            b.appendUInt32(span.droppedLinksCount)
        }
        // Status: omit if default (code unset + empty message).
        if span.status.code != .unset || !span.status.message.isEmpty {
            b.key("status")
            encodeStatus(span.status, to: &b)
        }
        if span.flags != 0 {
            b.key("flags")
            b.appendUInt32(span.flags)
        }
        b.endObject()
    }

    private static func encodeEvent(_ event: OTLP.Span.Event, to b: inout JSONBuilder) {
        b.beginObject()
        b.key("timeUnixNano")
        b.appendUInt64(event.timeUnixNano)
        b.key("name")
        b.appendString(event.name)
        b.key("attributes")
        b.beginArray()
        for kv in event.attributes {
            EncodeCommon.encodeKeyValue(kv, to: &b)
        }
        b.endArray()
        if event.droppedAttributesCount != 0 {
            b.key("droppedAttributesCount")
            b.appendUInt32(event.droppedAttributesCount)
        }
        b.endObject()
    }

    private static func encodeLink(_ link: OTLP.Span.Link, to b: inout JSONBuilder) {
        b.beginObject()
        b.key("traceId")
        b.appendBytes(Array(link.traceID.storage))
        b.key("spanId")
        b.appendBytes(Array(link.spanID.storage))
        if !link.traceState.isEmpty {
            b.key("traceState")
            b.appendString(link.traceState)
        }
        b.key("attributes")
        b.beginArray()
        for kv in link.attributes {
            EncodeCommon.encodeKeyValue(kv, to: &b)
        }
        b.endArray()
        if link.droppedAttributesCount != 0 {
            b.key("droppedAttributesCount")
            b.appendUInt32(link.droppedAttributesCount)
        }
        if link.flags != 0 {
            b.key("flags")
            b.appendUInt32(link.flags)
        }
        b.endObject()
    }

    private static func encodeStatus(_ status: OTLP.Status, to b: inout JSONBuilder) {
        b.beginObject()
        if !status.message.isEmpty {
            b.key("message")
            b.appendString(status.message)
        }
        if status.code != .unset {
            b.key("code")
            b.appendUInt32(status.code.rawValue)
        }
        b.endObject()
    }
}
