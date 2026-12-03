//
//  FFmpegProgress.swift
//  XConvertX
//
//  Created by Don Bytyqi on 30.11.26.
//

import Foundation

/// Turns ffmpeg's stderr (log lines interleaved with `-progress` key=value lines) into a 0...1 fraction.
struct FFmpegProgress {
    private var duration: Double?
    private(set) var logTail: [String] = []

    mutating func consume(_ line: String) -> Double? {
        let line = line.trimmingCharacters(in: .whitespaces)
        if line.hasPrefix("out_time_us=") {
            guard let duration, duration > 0, let microseconds = Double(line.dropFirst(12)) else { return nil }
            return min(max(microseconds / 1_000_000 / duration, 0), 1)
        }
        if duration == nil, line.hasPrefix("Duration: ") {
            duration = Self.seconds(line.dropFirst(10).prefix { $0 != "," })
        }
        if !line.isEmpty, line.firstMatch(of: /^\w+=/) == nil {
            logTail = Array((logTail + [line]).suffix(3))
        }
        return nil
    }

    private static func seconds(_ timestamp: Substring) -> Double? {
        let parts = timestamp.split(separator: ":").compactMap { Double($0) }
        guard parts.count == 3 else { return nil }
        return parts[0] * 3600 + parts[1] * 60 + parts[2]
    }
}
