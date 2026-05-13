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
