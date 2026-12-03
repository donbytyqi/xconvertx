//
//  FFmpegProgressTests.swift
//  XConvertXTests
//
//  Created by Don Bytyqi on 3.12.26.
//

import Foundation
import Testing

struct FFmpegProgressTests {
    @Test func reportsElapsedOverDuration() {
        var progress = FFmpegProgress()
        #expect(progress.consume("out_time_us=1000000") == nil)
        #expect(progress.consume("  Duration: 00:01:40.00, start: 0.000000, bitrate: 512 kb/s") == nil)
        #expect(progress.consume("frame=30") == nil)
        #expect(progress.consume("out_time_us=25000000") == 0.25)
        #expect(progress.consume("out_time_us=999000000") == 1)
        #expect(progress.consume("out_time_us=N/A") == nil)
    }

    @Test func unknownDurationReportsNothing() {
        var progress = FFmpegProgress()
        _ = progress.consume("  Duration: N/A, bitrate: N/A")
        #expect(progress.consume("out_time_us=5000000") == nil)
    }

    @Test func keepsTheLastLogLinesButNotProgressPairs() {
        var progress = FFmpegProgress()
        for line in ["one", "two", "three", "speed=1.2x", "progress=continue", "", "four"] {
            _ = progress.consume(line)
        }
        #expect(progress.logTail == ["two", "three", "four"])
    }
}
