// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

import Base64

/// Hand-rolled JSON writer for canonical OTLP/HTTP/JSON output.
///
/// Direct String emit (no swift-json tree intermediate). Methods are
/// state-machine'd: `beginObject` / `beginArray` push a "needs comma?"
/// flag; each value emit checks + sets the flag.
///
/// Proto3 JSON mapping rules embedded:
/// - 64-bit ints emit as JSON strings.
/// - NaN/Inf doubles emit as JSON strings.
/// - Bytes emit as base64 strings.
internal struct JSONBuilder {
    private var out: String = ""
    /// One bool per nesting level: has the current container emitted ≥1 element?
    private var needsComma: [Bool] = []

    /// Emit a separator before the next value if we're inside a container
    /// that already has at least one element.
    private mutating func separator() {
        if let top = needsComma.last, top {
            out.append(",")
        }
        if !needsComma.isEmpty {
            needsComma[needsComma.count - 1] = true
        }
    }

    mutating func beginObject() {
        separator()
        out.append("{")
        needsComma.append(false)
    }

    mutating func endObject() {
        out.append("}")
        if !needsComma.isEmpty { needsComma.removeLast() }
    }

    mutating func beginArray() {
        separator()
        out.append("[")
        needsComma.append(false)
    }

    mutating func endArray() {
        out.append("]")
        if !needsComma.isEmpty { needsComma.removeLast() }
    }

    /// Emit a key. The next value-emit method MUST NOT prepend a comma.
    mutating func key(_ name: String) {
        separator()
        appendStringLiteral(name)
        out.append(":")
        // After a key, the next value emit must NOT prepend a comma.
        // We just emitted a comma if needed; now mark the container as
        // "not needing another comma until after the value is emitted".
        if !needsComma.isEmpty {
            needsComma[needsComma.count - 1] = false
        }
    }

    mutating func appendString(_ value: String) {
        separator()
        appendStringLiteral(value)
    }

    mutating func appendInt32(_ value: Int32) {
        separator()
        out.append(String(value))
    }

    mutating func appendUInt32(_ value: UInt32) {
        separator()
        out.append(String(value))
    }

    /// 64-bit integers emit as JSON strings per proto3 JSON mapping.
    mutating func appendInt64(_ value: Int64) {
        separator()
        out.append("\"")
        out.append(String(value))
        out.append("\"")
    }

    mutating func appendUInt64(_ value: UInt64) {
        separator()
        out.append("\"")
        out.append(String(value))
        out.append("\"")
    }

    mutating func appendBool(_ value: Bool) {
        separator()
        out.append(value ? "true" : "false")
    }

    mutating func appendDouble(_ value: Double) {
        separator()
        if value.isNaN {
            out.append("\"NaN\"")
        } else if value == Double.infinity {
            out.append("\"Infinity\"")
        } else if value == -Double.infinity {
            out.append("\"-Infinity\"")
        } else {
            out.append(String(value))
        }
    }

    mutating func appendBytes(_ value: [UInt8]) {
        separator()
        out.append("\"")
        out.append(Base64.encode(value, variant: .standard))
        out.append("\"")
    }

    func finalize() -> String {
        out
    }

    // MARK: - Helpers

    /// Emit a JSON string literal (quoted + escaped). Does NOT call separator.
    private mutating func appendStringLiteral(_ value: String) {
        out.append("\"")
        for scalar in value.unicodeScalars {
            switch scalar.value {
            case 0x22:  // "
                out.append("\\\"")
            case 0x5C:  // \
                out.append("\\\\")
            case 0x08:
                out.append("\\b")
            case 0x09:
                out.append("\\t")
            case 0x0A:
                out.append("\\n")
            case 0x0C:
                out.append("\\f")
            case 0x0D:
                out.append("\\r")
            case 0x00...0x1F:
                let hex = String(scalar.value, radix: 16, uppercase: false)
                out.append("\\u00")
                if hex.count == 1 { out.append("0") }
                out.append(hex)
            default:
                out.append(Character(scalar))
            }
        }
        out.append("\"")
    }
}
