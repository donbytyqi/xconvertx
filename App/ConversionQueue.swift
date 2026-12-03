//
//  ConversionQueue.swift
//  XConvertX
//
//  Created by Don Bytyqi on 29.11.26.
//

import Foundation
import Observation

@MainActor @Observable
final class ConversionQueue {
    private(set) var title = ""
    private(set) var currentFile = ""
    private(set) var total = 0
    private(set) var finished = 0
    private(set) var currentFraction = 0.0

    @ObservationIgnored var onFinish: ([String]) -> Void = { _ in }
    @ObservationIgnored private var failures: [String] = []
    @ObservationIgnored private var pendingRequests = 0
    @ObservationIgnored private var worker: Task<Void, Never>?
    @ObservationIgnored private let requests = AsyncStream.makeStream(of: ConversionRequest.self)

    var isIdle: Bool { pendingRequests == 0 }

    var fraction: Double {
        guard total > 0 else { return 0 }
        return min((Double(finished) + currentFraction) / Double(total), 1)
    }

    /// 1-based index of the file being worked on.
    var position: Int { min(finished + 1, total) }

    func enqueue(_ request: ConversionRequest) {
        pendingRequests += 1
        total += request.files.count
        requests.continuation.yield(request)
        worker = worker ?? Task { await drain() }
    }

    func cancel() {
        worker?.cancel()
    }

    private func drain() async {
        for await request in requests.stream {
            await run(request)
            pendingRequests -= 1
            if isIdle { break }
        }
        worker = nil
        onFinish(failures)
        failures = []
    }

    private func run(_ request: ConversionRequest) async {
        title = "Converting to \(request.format.title)"
        // Images are single-threaded and short, so they fan out; ffmpeg already uses every core.
        let width = request.format.kind == .image ? ProcessInfo.processInfo.activeProcessorCount : 1
        var conversions = plan(request).makeIterator()

        await withTaskGroup(of: String?.self) { group in
            var running = 0
            while true {
                while running < width, !Task.isCancelled, let conversion = conversions.next() {
                    currentFile = conversion.source.lastPathComponent
                    group.addTask { await self.perform(conversion) }
                    running += 1
                }
                guard let failure = await group.next() else { break }
                running -= 1
                finished += 1
                currentFraction = 0
                if let failure { failures.append(failure) }
            }
        }
    }

    private func plan(_ request: ConversionRequest) -> [Conversion] {
        var claimed: Set<URL> = []
        return request.files.map { source in
            let destination = source.availableSibling(pathExtension: request.format.fileExtension, excluding: claimed)
            claimed.insert(destination)
            return Conversion(source: source, destination: destination, format: request.format)
        }
    }

    private nonisolated func perform(_ conversion: Conversion) async -> String? {
        do {
            try await conversion.run { fraction in
                Task { @MainActor in self.currentFraction = fraction }
            }
            return nil
        } catch is CancellationError {
            return nil
        } catch {
            return "\(conversion.source.lastPathComponent): \(error.localizedDescription)"
        }
    }
}
