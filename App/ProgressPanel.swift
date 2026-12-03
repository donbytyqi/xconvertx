//
//  ProgressPanel.swift
//  XConvertX
//
//  Created by Don Bytyqi on 2.12.26.
//

import AppKit
import SwiftUI

@MainActor
final class ProgressPanel {
    private let queue: ConversionQueue
    private lazy var panel = makePanel()

    init(queue: ConversionQueue) {
        self.queue = queue
    }

    /// Quick conversions finish before the delay elapses and never flash a window.
    func showIfStillBusy(after delay: Duration) {
        Task {
            try? await Task.sleep(for: delay)
            guard !queue.isIdle, !panel.isVisible else { return }
            if let screen = NSScreen.main?.visibleFrame {
                panel.setFrameTopLeftPoint(NSPoint(x: screen.maxX - panel.frame.width - 16, y: screen.maxY - 16))
            }
            panel.orderFrontRegardless()
        }
    }

    func close() {
        panel.close()
    }

    private func makePanel() -> NSPanel {
        let content = NSHostingController(rootView: ConversionProgressView(queue: queue))
        let panel = NSPanel(contentViewController: content)
        panel.styleMask = [.titled, .nonactivatingPanel]
        panel.title = "XConvertX"
        panel.isMovableByWindowBackground = true
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        panel.level = .floating
        panel.setContentSize(content.view.fittingSize)
        return panel
    }
}
