// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

import OTLPExporter

internal enum EncodeMetrics {
    static func encodeExportRequest(
        _ req: OTLP.ExportMetricsServiceRequest,
        to b: inout JSONBuilder
    ) {
        b.beginObject()
        b.key("resourceMetrics")
        b.beginArray()
        for rm in req.resourceMetrics {
            encodeResourceMetrics(rm, to: &b)
        }
        b.endArray()
        b.endObject()
    }

    static func encodeResourceMetrics(_ rm: OTLP.ResourceMetrics, to b: inout JSONBuilder) {
        b.beginObject()
        b.key("resource")
        EncodeCommon.encodeResource(rm.resource, to: &b)
        b.key("scopeMetrics")
        b.beginArray()
        for sm in rm.scopeMetrics {
            encodeScopeMetrics(sm, to: &b)
        }
        b.endArray()
        if !rm.schemaURL.isEmpty {
            b.key("schemaUrl")
            b.appendString(rm.schemaURL)
        }
        b.endObject()
    }

    static func encodeScopeMetrics(_ sm: OTLP.ScopeMetrics, to b: inout JSONBuilder) {
        b.beginObject()
        b.key("scope")
        EncodeCommon.encodeScope(sm.scope, to: &b)
        b.key("metrics")
        b.beginArray()
        for metric in sm.metrics {
            encodeMetric(metric, to: &b)
        }
        b.endArray()
        if !sm.schemaURL.isEmpty {
            b.key("schemaUrl")
            b.appendString(sm.schemaURL)
        }
        b.endObject()
    }

    static func encodeMetric(_ metric: OTLP.Metric, to b: inout JSONBuilder) {
        b.beginObject()
        b.key("name")
        b.appendString(metric.name)
        if !metric.description.isEmpty {
            b.key("description")
            b.appendString(metric.description)
        }
        if !metric.unit.isEmpty {
            b.key("unit")
            b.appendString(metric.unit)
        }
        if let data = metric.data {
            switch data {
            case .gauge(let g):
                b.key("gauge")
                encodeGauge(g, to: &b)
            case .sum(let s):
                b.key("sum")
                encodeSum(s, to: &b)
            case .histogram(let h):
                b.key("histogram")
                encodeHistogram(h, to: &b)
            case .exponentialHistogram(let eh):
                b.key("exponentialHistogram")
                encodeExponentialHistogram(eh, to: &b)
            case .summary(let sm):
                b.key("summary")
                encodeSummary(sm, to: &b)
            }
        }
        if !metric.metadata.isEmpty {
            b.key("metadata")
            b.beginArray()
            for kv in metric.metadata {
                EncodeCommon.encodeKeyValue(kv, to: &b)
            }
            b.endArray()
        }
        b.endObject()
    }

    private static func encodeGauge(_ g: OTLP.Gauge, to b: inout JSONBuilder) {
        b.beginObject()
        b.key("dataPoints")
        b.beginArray()
        for dp in g.dataPoints {
            encodeNumberDataPoint(dp, to: &b)
        }
        b.endArray()
        b.endObject()
    }

    private static func encodeSum(_ s: OTLP.Sum, to b: inout JSONBuilder) {
        b.beginObject()
        b.key("dataPoints")
        b.beginArray()
        for dp in s.dataPoints {
            encodeNumberDataPoint(dp, to: &b)
        }
        b.endArray()
        if s.aggregationTemporality != .unspecified {
            b.key("aggregationTemporality")
            b.appendUInt32(s.aggregationTemporality.rawValue)
        }
        if s.isMonotonic {
            b.key("isMonotonic")
            b.appendBool(true)
        }
        b.endObject()
    }

    private static func encodeHistogram(_ h: OTLP.Histogram, to b: inout JSONBuilder) {
        b.beginObject()
        b.key("dataPoints")
        b.beginArray()
        for dp in h.dataPoints {
            encodeHistogramDataPoint(dp, to: &b)
        }
        b.endArray()
        if h.aggregationTemporality != .unspecified {
            b.key("aggregationTemporality")
            b.appendUInt32(h.aggregationTemporality.rawValue)
        }
        b.endObject()
    }

    private static func encodeExponentialHistogram(_ eh: OTLP.ExponentialHistogram, to b: inout JSONBuilder) {
        b.beginObject()
        b.key("dataPoints")
        b.beginArray()
        for dp in eh.dataPoints {
            encodeExponentialHistogramDataPoint(dp, to: &b)
        }
        b.endArray()
        if eh.aggregationTemporality != .unspecified {
            b.key("aggregationTemporality")
            b.appendUInt32(eh.aggregationTemporality.rawValue)
        }
        b.endObject()
    }

    private static func encodeSummary(_ sm: OTLP.Summary, to b: inout JSONBuilder) {
        b.beginObject()
        b.key("dataPoints")
        b.beginArray()
        for dp in sm.dataPoints {
            encodeSummaryDataPoint(dp, to: &b)
        }
        b.endArray()
        b.endObject()
    }

    static func encodeNumberDataPoint(_ dp: OTLP.NumberDataPoint, to b: inout JSONBuilder) {
        b.beginObject()
        b.key("attributes")
        b.beginArray()
        for kv in dp.attributes {
            EncodeCommon.encodeKeyValue(kv, to: &b)
        }
        b.endArray()
        if dp.startTimeUnixNano != 0 {
            b.key("startTimeUnixNano")
            b.appendUInt64(dp.startTimeUnixNano)
        }
        b.key("timeUnixNano")
        b.appendUInt64(dp.timeUnixNano)
        if let value = dp.value {
            switch value {
            case .asInt(let n):
                b.key("asInt")
                b.appendInt64(n)
            case .asDouble(let d):
                b.key("asDouble")
                b.appendDouble(d)
            }
        }
        if !dp.exemplars.isEmpty {
            b.key("exemplars")
            b.beginArray()
            for ex in dp.exemplars {
                encodeExemplar(ex, to: &b)
            }
            b.endArray()
        }
        if dp.flags != 0 {
            b.key("flags")
            b.appendUInt32(dp.flags)
        }
        b.endObject()
    }

    private static func encodeHistogramDataPoint(_ dp: OTLP.HistogramDataPoint, to b: inout JSONBuilder) {
        b.beginObject()
        b.key("attributes")
        b.beginArray()
        for kv in dp.attributes {
            EncodeCommon.encodeKeyValue(kv, to: &b)
        }
        b.endArray()
        if dp.startTimeUnixNano != 0 {
            b.key("startTimeUnixNano")
            b.appendUInt64(dp.startTimeUnixNano)
        }
        b.key("timeUnixNano")
        b.appendUInt64(dp.timeUnixNano)
        b.key("count")
        b.appendUInt64(dp.count)
        if let sum = dp.sum {
            b.key("sum")
            b.appendDouble(sum)
        }
        if !dp.bucketCounts.isEmpty {
            b.key("bucketCounts")
            b.beginArray()
            for c in dp.bucketCounts {
                b.appendUInt64(c)
            }
            b.endArray()
        }
        if !dp.explicitBounds.isEmpty {
            b.key("explicitBounds")
            b.beginArray()
            for v in dp.explicitBounds {
                b.appendDouble(v)
            }
            b.endArray()
        }
        if !dp.exemplars.isEmpty {
            b.key("exemplars")
            b.beginArray()
            for ex in dp.exemplars {
                encodeExemplar(ex, to: &b)
            }
            b.endArray()
        }
        if dp.flags != 0 {
            b.key("flags")
            b.appendUInt32(dp.flags)
        }
        if let mn = dp.min {
            b.key("min")
            b.appendDouble(mn)
        }
        if let mx = dp.max {
            b.key("max")
            b.appendDouble(mx)
        }
        b.endObject()
    }

    private static func encodeExponentialHistogramDataPoint(_ dp: OTLP.ExponentialHistogramDataPoint, to b: inout JSONBuilder) {
        b.beginObject()
        b.key("attributes")
        b.beginArray()
        for kv in dp.attributes {
            EncodeCommon.encodeKeyValue(kv, to: &b)
        }
        b.endArray()
        if dp.startTimeUnixNano != 0 {
            b.key("startTimeUnixNano")
            b.appendUInt64(dp.startTimeUnixNano)
        }
        b.key("timeUnixNano")
        b.appendUInt64(dp.timeUnixNano)
        b.key("count")
        b.appendUInt64(dp.count)
        b.key("sum")
        b.appendDouble(dp.sum)
        b.key("scale")
        b.appendInt32(dp.scale)
        b.key("zeroCount")
        b.appendUInt64(dp.zeroCount)
        b.key("positive")
        encodeBuckets(dp.positive, to: &b)
        b.key("negative")
        encodeBuckets(dp.negative, to: &b)
        if dp.flags != 0 {
            b.key("flags")
            b.appendUInt32(dp.flags)
        }
        if !dp.exemplars.isEmpty {
            b.key("exemplars")
            b.beginArray()
            for ex in dp.exemplars {
                encodeExemplar(ex, to: &b)
            }
            b.endArray()
        }
        if let mn = dp.min {
            b.key("min")
            b.appendDouble(mn)
        }
        if let mx = dp.max {
            b.key("max")
            b.appendDouble(mx)
        }
        if dp.zeroThreshold != 0 {
            b.key("zeroThreshold")
            b.appendDouble(dp.zeroThreshold)
        }
        b.endObject()
    }

    private static func encodeBuckets(_ buckets: OTLP.Buckets, to b: inout JSONBuilder) {
        b.beginObject()
        b.key("offset")
        b.appendInt32(buckets.offset)
        b.key("bucketCounts")
        b.beginArray()
        for c in buckets.bucketCounts {
            b.appendUInt64(c)
        }
        b.endArray()
        b.endObject()
    }

    private static func encodeSummaryDataPoint(_ dp: OTLP.SummaryDataPoint, to b: inout JSONBuilder) {
        b.beginObject()
        b.key("attributes")
        b.beginArray()
        for kv in dp.attributes {
            EncodeCommon.encodeKeyValue(kv, to: &b)
        }
        b.endArray()
        if dp.startTimeUnixNano != 0 {
            b.key("startTimeUnixNano")
            b.appendUInt64(dp.startTimeUnixNano)
        }
        b.key("timeUnixNano")
        b.appendUInt64(dp.timeUnixNano)
        b.key("count")
        b.appendUInt64(dp.count)
        b.key("sum")
        b.appendDouble(dp.sum)
        if !dp.quantileValues.isEmpty {
            b.key("quantileValues")
            b.beginArray()
            for qv in dp.quantileValues {
                b.beginObject()
                b.key("quantile")
                b.appendDouble(qv.quantile)
                b.key("value")
                b.appendDouble(qv.value)
                b.endObject()
            }
            b.endArray()
        }
        if dp.flags != 0 {
            b.key("flags")
            b.appendUInt32(dp.flags)
        }
        b.endObject()
    }

    private static func encodeExemplar(_ ex: OTLP.Exemplar, to b: inout JSONBuilder) {
        b.beginObject()
        b.key("filteredAttributes")
        b.beginArray()
        for kv in ex.filteredAttributes {
            EncodeCommon.encodeKeyValue(kv, to: &b)
        }
        b.endArray()
        b.key("timeUnixNano")
        b.appendUInt64(ex.timeUnixNano)
        if let value = ex.value {
            switch value {
            case .asInt(let n):
                b.key("asInt")
                b.appendInt64(n)
            case .asDouble(let d):
                b.key("asDouble")
                b.appendDouble(d)
            }
        }
        if ex.spanID.count > 0 {
            b.key("spanId")
            b.appendBytes(Array(ex.spanID.storage))
        }
        if ex.traceID.count > 0 {
            b.key("traceId")
            b.appendBytes(Array(ex.traceID.storage))
        }
        b.endObject()
    }
}
