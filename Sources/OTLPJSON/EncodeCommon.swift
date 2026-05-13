// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

import Bytes
import OTLPExporter

/// JSON encoders for OTLP common types (AnyValue, KeyValue, Resource,
/// InstrumentationScope). Used by all three signals.
internal enum EncodeCommon {
    /// Encode an `OTLP.AnyValue` as a tagged-union JSON object per the
    /// OTLP JSON mapping (`stringValue` / `boolValue` / etc.).
    static func encodeAnyValue(_ value: OTLP.AnyValue, to b: inout JSONBuilder) {
        b.beginObject()
        switch value {
        case .string(let s):
            b.key("stringValue")
            b.appendString(s)
        case .bool(let v):
            b.key("boolValue")
            b.appendBool(v)
        case .int(let n):
            b.key("intValue")
            b.appendInt64(n)
        case .double(let d):
            b.key("doubleValue")
            b.appendDouble(d)
        case .array(let arr):
            b.key("arrayValue")
            b.beginObject()
            b.key("values")
            b.beginArray()
            for item in arr {
                encodeAnyValue(item, to: &b)
            }
            b.endArray()
            b.endObject()
        case .kvlist(let kvs):
            b.key("kvlistValue")
            b.beginObject()
            b.key("values")
            b.beginArray()
            for kv in kvs {
                encodeKeyValue(kv, to: &b)
            }
            b.endArray()
            b.endObject()
        case .bytes(let bytes):
            b.key("bytesValue")
            b.appendBytes(Array(bytes.storage))
        }
        b.endObject()
    }

    /// Encode an `OTLP.KeyValue` as `{"key": "...", "value": <AnyValue>}`.
    static func encodeKeyValue(_ kv: OTLP.KeyValue, to b: inout JSONBuilder) {
        b.beginObject()
        b.key("key")
        b.appendString(kv.key)
        b.key("value")
        encodeAnyValue(kv.value, to: &b)
        b.endObject()
    }

    /// Encode an `OTLP.Resource`. Empty attributes array is emitted as
    /// `[]` (per proto3 JSON repeated-field rules). Zero
    /// droppedAttributesCount is omitted.
    static func encodeResource(_ res: OTLP.Resource, to b: inout JSONBuilder) {
        b.beginObject()
        b.key("attributes")
        b.beginArray()
        for kv in res.attributes {
            encodeKeyValue(kv, to: &b)
        }
        b.endArray()
        if res.droppedAttributesCount != 0 {
            b.key("droppedAttributesCount")
            b.appendUInt32(res.droppedAttributesCount)
        }
        b.endObject()
    }

    /// Encode an `OTLP.InstrumentationScope`. Empty name/version are
    /// omitted; attributes array emitted as `[]`.
    static func encodeScope(_ scope: OTLP.InstrumentationScope, to b: inout JSONBuilder) {
        b.beginObject()
        if !scope.name.isEmpty {
            b.key("name")
            b.appendString(scope.name)
        }
        if !scope.version.isEmpty {
            b.key("version")
            b.appendString(scope.version)
        }
        b.key("attributes")
        b.beginArray()
        for kv in scope.attributes {
            encodeKeyValue(kv, to: &b)
        }
        b.endArray()
        if scope.droppedAttributesCount != 0 {
            b.key("droppedAttributesCount")
            b.appendUInt32(scope.droppedAttributesCount)
        }
        b.endObject()
    }
}
