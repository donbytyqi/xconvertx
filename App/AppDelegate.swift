//
//  AppDelegate.swift
//  XConvertX
//
//  Created by Don Bytyqi on 26.11.26.
//

import AppKit
import FinderSync

@main @MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let queue = ConversionQueue()
    private lazy var panel = ProgressPanel(queue: queue)

    static func main() {
        let delegate = AppDelegate()
        NSApplication.shared.delegate = delegate
        NSApplication.shared.run()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        queue.onFinish = { [weak self] failures in
            self?.panel.close()
            if !failures.isEmpty { Self.report(failures) }
            // A request can arrive while the alert is up; its own finish will terminate.
            if self?.queue.isIdle == true { NSApp.terminate(nil) }
        }
        let openedByUser = notification.userInfo?[NSApplication.launchIsDefaultUserInfoKey] as? Bool ?? false
        guard openedByUser else { return }
        if !FIFinderSyncController.isExtensionEnabled {
            FIFinderSyncController.showExtensionManagementInterface()
        }
        NSApp.terminate(nil)
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        let requests = urls.compactMap(ConversionRequest.init)
        guard !requests.isEmpty else {
            if queue.isIdle { NSApp.terminate(nil) }
            return
        }
        requests.forEach(queue.enqueue)
        panel.showIfStillBusy(after: .milliseconds(400))
    }

    private static func report(_ failures: [String]) {
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = failures.count == 1 ? "1 file couldn't be converted" : "\(failures.count) files couldn't be converted"
        alert.informativeText = failures.joined(separator: "\n\n")
        NSApp.activate()
        alert.runModal()
    }
}
