// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception

import Testing
@testable import OTLPJSON

@Suite("JSONBuilder primitives")
struct JSONBuilderPrimitiveTests {
    @Test("empty builder finalizes to empty string")
    func empty() {
        let b = JSONBuilder()
        #expect(b.finalize() == "")
    }

    @Test("empty object emits {}")
    func emptyObject() {
        var b = JSONBuilder()
        b.beginObject()
        b.endObject()
        #expect(b.finalize() == "{}")
    }

    @Test("empty array emits []")
    func emptyArray() {
        var b = JSONBuilder()
        b.beginArray()
        b.endArray()
        #expect(b.finalize() == "[]")
    }

    @Test("object with single key/string")
    func singleKVString() {
        var b = JSONBuilder()
        b.beginObject()
        b.key("name")
        b.appendString("alice")
        b.endObject()
        #expect(b.finalize() == #"{"name":"alice"}"#)
    }

    @Test("object with two keys, commas inserted")
    func twoKeys() {
        var b = JSONBuilder()
        b.beginObject()
        b.key("a")
        b.appendInt32(1)
        b.key("b")
        b.appendInt32(2)
        b.endObject()
        #expect(b.finalize() == #"{"a":1,"b":2}"#)
    }

    @Test("array with three integers")
    func threeIntArray() {
        var b = JSONBuilder()
        b.beginArray()
        b.appendInt32(1)
        b.appendInt32(2)
        b.appendInt32(3)
        b.endArray()
        #expect(b.finalize() == "[1,2,3]")
    }

    @Test("64-bit integer emits as JSON string per proto3 mapping")
    func uint64AsString() {
        var b = JSONBuilder()
        b.appendUInt64(1_700_000_000_000_000_000)
        #expect(b.finalize() == #""1700000000000000000""#)
    }

    @Test("int64 with sign")
    func int64Negative() {
        var b = JSONBuilder()
        b.appendInt64(-42)
        #expect(b.finalize() == #""-42""#)
    }

    @Test("bool true / false")
    func bools() {
        var b1 = JSONBuilder()
        b1.appendBool(true)
        #expect(b1.finalize() == "true")
        var b2 = JSONBuilder()
        b2.appendBool(false)
        #expect(b2.finalize() == "false")
    }

    @Test("double normal value")
    func doubleNormal() {
        var b = JSONBuilder()
        b.appendDouble(3.14)
        #expect(b.finalize() == "3.14")
    }

    @Test("double NaN emits 'NaN' string")
    func doubleNaN() {
        var b = JSONBuilder()
        b.appendDouble(Double.nan)
        #expect(b.finalize() == #""NaN""#)
    }

    @Test("double +Infinity emits 'Infinity' string")
    func doublePosInf() {
        var b = JSONBuilder()
        b.appendDouble(Double.infinity)
        #expect(b.finalize() == #""Infinity""#)
    }

    @Test("double -Infinity emits '-Infinity' string")
    func doubleNegInf() {
        var b = JSONBuilder()
        b.appendDouble(-Double.infinity)
        #expect(b.finalize() == #""-Infinity""#)
    }

    @Test("string escapes quote, backslash, control chars")
    func stringEscapes() {
        var b = JSONBuilder()
        b.appendString("hi\"there\\\n")
        #expect(b.finalize() == #""hi\"there\\\n""#)
    }

    @Test("bytes encoded as base64 string")
    func bytesBase64() {
        var b = JSONBuilder()
        b.appendBytes([0xDE, 0xAD, 0xBE, 0xEF])
        #expect(b.finalize() == #""3q2+7w==""#)
    }

    @Test("nested object inside array")
    func nestedObjectInArray() {
        var b = JSONBuilder()
        b.beginArray()
        b.beginObject()
        b.key("x")
        b.appendInt32(1)
        b.endObject()
        b.beginObject()
        b.key("y")
        b.appendInt32(2)
        b.endObject()
        b.endArray()
        #expect(b.finalize() == #"[{"x":1},{"y":2}]"#)
    }
}

import OTLPExporter
import Bytes

@Suite("EncodeCommon")
struct EncodeCommonTests {
    @Test("AnyValue.string")
    func anyValueString() {
        var b = JSONBuilder()
        EncodeCommon.encodeAnyValue(.string("hello"), to: &b)
        #expect(b.finalize() == #"{"stringValue":"hello"}"#)
    }

    @Test("AnyValue.bool")
    func anyValueBool() {
        var b = JSONBuilder()
        EncodeCommon.encodeAnyValue(.bool(true), to: &b)
        #expect(b.finalize() == #"{"boolValue":true}"#)
    }

    @Test("AnyValue.int (64-bit → JSON string)")
    func anyValueInt() {
        var b = JSONBuilder()
        EncodeCommon.encodeAnyValue(.int(42), to: &b)
        #expect(b.finalize() == #"{"intValue":"42"}"#)
    }

    @Test("AnyValue.double")
    func anyValueDouble() {
        var b = JSONBuilder()
        EncodeCommon.encodeAnyValue(.double(3.14), to: &b)
        #expect(b.finalize() == #"{"doubleValue":3.14}"#)
    }

    @Test("AnyValue.bytes (base64)")
    func anyValueBytes() {
        var b = JSONBuilder()
        EncodeCommon.encodeAnyValue(.bytes(Bytes([0xDE, 0xAD])), to: &b)
        #expect(b.finalize() == #"{"bytesValue":"3q0="}"#)
    }

    @Test("AnyValue.array")
    func anyValueArray() {
        var b = JSONBuilder()
        EncodeCommon.encodeAnyValue(.array([.string("a"), .int(1)]), to: &b)
        #expect(b.finalize() == #"{"arrayValue":{"values":[{"stringValue":"a"},{"intValue":"1"}]}}"#)
    }

    @Test("AnyValue.kvlist")
    func anyValueKvlist() {
        var b = JSONBuilder()
        let kvs: [OTLP.KeyValue] = [OTLP.KeyValue(key: "k", value: .string("v"))]
        EncodeCommon.encodeAnyValue(.kvlist(kvs), to: &b)
        #expect(b.finalize() == #"{"kvlistValue":{"values":[{"key":"k","value":{"stringValue":"v"}}]}}"#)
    }

    @Test("KeyValue")
    func keyValue() {
        var b = JSONBuilder()
        EncodeCommon.encodeKeyValue(OTLP.KeyValue(key: "service.name", value: .string("my-svc")), to: &b)
        #expect(b.finalize() == #"{"key":"service.name","value":{"stringValue":"my-svc"}}"#)
    }

    @Test("Resource minimal (empty attributes, zero dropped)")
    func resourceMinimal() {
        var b = JSONBuilder()
        EncodeCommon.encodeResource(OTLP.Resource(), to: &b)
        #expect(b.finalize() == #"{"attributes":[]}"#)
    }

    @Test("Resource with attributes + dropped count")
    func resourceFull() {
        var b = JSONBuilder()
        let res = OTLP.Resource(
            attributes: [OTLP.KeyValue(key: "service.name", value: .string("svc"))],
            droppedAttributesCount: 2
        )
        EncodeCommon.encodeResource(res, to: &b)
        #expect(b.finalize() == #"{"attributes":[{"key":"service.name","value":{"stringValue":"svc"}}],"droppedAttributesCount":2}"#)
    }

    @Test("InstrumentationScope minimal")
    func scopeMinimal() {
        var b = JSONBuilder()
        EncodeCommon.encodeScope(OTLP.InstrumentationScope(), to: &b)
        #expect(b.finalize() == #"{"attributes":[]}"#)
    }

    @Test("InstrumentationScope with name + version")
    func scopeFull() {
        var b = JSONBuilder()
        EncodeCommon.encodeScope(OTLP.InstrumentationScope(name: "my-scope", version: "1.2.3"), to: &b)
        #expect(b.finalize() == #"{"name":"my-scope","version":"1.2.3","attributes":[]}"#)
    }
}

import TracingOTLP

@Suite("EncodeTraces")
struct EncodeTracesTests {
    @Test("minimal span (only required fields)")
    func minimalSpan() {
        var b = JSONBuilder()
        let span = OTLP.Span(
            traceID: Bytes([UInt8](repeating: 0, count: 16)),
            spanID: Bytes([UInt8](repeating: 0, count: 8)),
            name: "test-span",
            kind: .server,
            startTimeUnixNano: 1_000_000_000,
            endTimeUnixNano: 2_000_000_000
        )
        EncodeTraces.encodeSpan(span, to: &b)
        let out = b.finalize()
        #expect(out.contains(#""name":"test-span""#))
        #expect(out.contains(#""kind":2"#))
        #expect(out.contains(#""startTimeUnixNano":"1000000000""#))
        #expect(out.contains(#""endTimeUnixNano":"2000000000""#))
        #expect(out.contains(#""traceId":"AAAAAAAAAAAAAAAAAAAAAA==""#))
        #expect(out.contains(#""spanId":"AAAAAAAAAAA=""#))
    }

    @Test("span with status.error")
    func spanWithErrorStatus() {
        var b = JSONBuilder()
        let span = OTLP.Span(
            traceID: Bytes([UInt8](repeating: 0, count: 16)),
            spanID: Bytes([UInt8](repeating: 0, count: 8)),
            name: "n",
            status: OTLP.Status(message: "boom", code: .error)
        )
        EncodeTraces.encodeSpan(span, to: &b)
        let out = b.finalize()
        #expect(out.contains(#""status":{"message":"boom","code":2}"#))
    }

    @Test("span status omitted when default")
    func spanStatusDefault() {
        var b = JSONBuilder()
        let span = OTLP.Span(
            traceID: Bytes([UInt8](repeating: 0, count: 16)),
            spanID: Bytes([UInt8](repeating: 0, count: 8)),
            name: "n"
        )
        EncodeTraces.encodeSpan(span, to: &b)
        let out = b.finalize()
        #expect(!out.contains("\"status\""))
    }

    @Test("span with one event")
    func spanWithEvent() {
        var b = JSONBuilder()
        let event = OTLP.Span.Event(
            timeUnixNano: 1_500_000_000,
            name: "ev",
            attributes: [],
            droppedAttributesCount: 0
        )
        let span = OTLP.Span(
            traceID: Bytes([UInt8](repeating: 0, count: 16)),
            spanID: Bytes([UInt8](repeating: 0, count: 8)),
            name: "n",
            events: [event]
        )
        EncodeTraces.encodeSpan(span, to: &b)
        let out = b.finalize()
        #expect(out.contains(#""events":[{"timeUnixNano":"1500000000","name":"ev","attributes":[]}]"#))
    }
}

import LogOTLP

@Suite("EncodeLogs")
struct EncodeLogsTests {
    @Test("minimal log record")
    func minimalLogRecord() {
        var b = JSONBuilder()
        let log = OTLP.LogRecord(
            timeUnixNano: 1_000_000_000,
            severityNumber: .info,
            body: .string("hello")
        )
        EncodeLogs.encodeLogRecord(log, to: &b)
        let out = b.finalize()
        #expect(out.contains(#""timeUnixNano":"1000000000""#))
        #expect(out.contains(#""severityNumber":9"#))
        #expect(out.contains(#""body":{"stringValue":"hello"}"#))
    }

    @Test("log record with severity text")
    func logRecordSeverityText() {
        var b = JSONBuilder()
        let log = OTLP.LogRecord(
            timeUnixNano: 0,
            severityNumber: .warn,
            severityText: "WARN",
            body: .string("be careful")
        )
        EncodeLogs.encodeLogRecord(log, to: &b)
        let out = b.finalize()
        #expect(out.contains(#""severityText":"WARN""#))
        #expect(out.contains(#""severityNumber":13"#))
    }

    @Test("log record without body")
    func logRecordNoBody() {
        var b = JSONBuilder()
        let log = OTLP.LogRecord(
            timeUnixNano: 1_000_000_000,
            severityNumber: .info,
            body: nil
        )
        EncodeLogs.encodeLogRecord(log, to: &b)
        let out = b.finalize()
        #expect(!out.contains("\"body\""))
    }
}

@Suite("EncodeMetrics")
struct EncodeMetricsTests {
    @Test("NumberDataPoint with int value")
    func numberDataPointInt() {
        var b = JSONBuilder()
        let dp = OTLP.NumberDataPoint(
            timeUnixNano: 1_700_000_000_000_000_000,
            value: .asInt(42)
        )
        EncodeMetrics.encodeNumberDataPoint(dp, to: &b)
        let out = b.finalize()
        #expect(out.contains(#""timeUnixNano":"1700000000000000000""#))
        #expect(out.contains(#""asInt":"42""#))
    }

    @Test("NumberDataPoint with double value")
    func numberDataPointDouble() {
        var b = JSONBuilder()
        let dp = OTLP.NumberDataPoint(
            timeUnixNano: 1_000_000_000,
            value: .asDouble(3.14)
        )
        EncodeMetrics.encodeNumberDataPoint(dp, to: &b)
        let out = b.finalize()
        #expect(out.contains(#""asDouble":3.14"#))
    }

    @Test("Metric with Sum data")
    func metricSum() {
        var b = JSONBuilder()
        let sum = OTLP.Sum(
            dataPoints: [OTLP.NumberDataPoint(timeUnixNano: 1_000_000_000, value: .asInt(100))],
            aggregationTemporality: .cumulative,
            isMonotonic: true
        )
        let metric = OTLP.Metric(
            name: "requests.total",
            description: "Total requests",
            unit: "1",
            data: .sum(sum)
        )
        EncodeMetrics.encodeMetric(metric, to: &b)
        let out = b.finalize()
        #expect(out.contains(#""name":"requests.total""#))
        #expect(out.contains(#""sum":{"#))
        #expect(out.contains(#""isMonotonic":true"#))
    }

    @Test("Metric with Gauge data")
    func metricGauge() {
        var b = JSONBuilder()
        let gauge = OTLP.Gauge(
            dataPoints: [OTLP.NumberDataPoint(timeUnixNano: 1_000_000_000, value: .asDouble(99.5))]
        )
        let metric = OTLP.Metric(name: "cpu.utilization", data: .gauge(gauge))
        EncodeMetrics.encodeMetric(metric, to: &b)
        let out = b.finalize()
        #expect(out.contains(#""name":"cpu.utilization""#))
        #expect(out.contains(#""gauge":{"#))
    }

    @Test("Metric with no data (nil)")
    func metricNoData() {
        var b = JSONBuilder()
        let metric = OTLP.Metric(name: "empty")
        EncodeMetrics.encodeMetric(metric, to: &b)
        let out = b.finalize()
        #expect(out.contains(#""name":"empty""#))
        #expect(!out.contains(#""gauge""#))
        #expect(!out.contains(#""sum""#))
    }
}
