//
//  FinderSync.swift
//  FinderSync
//
//  Created by Don Bytyqi on 1.12.26.
//

import Cocoa
import FinderSync

final class FinderSync: FIFinderSync {
    override init() {
        super.init()
        FIFinderSyncController.default().directoryURLs = [URL(filePath: "/")]
    }

    override func menu(for menuKind: FIMenuKind) -> NSMenu? {
        guard menuKind == .contextualMenuForItems else { return nil }
        let files = selection
        let kinds = MediaKind.allCases.filter { !OutputFormat.options(for: files, of: $0).isEmpty }
        guard !kinds.isEmpty else { return nil }

        let menu = NSMenu()
        for kind in kinds {
            let item = NSMenuItem(title: kinds.count == 1 ? "Convert to" : kind.menuTitle, action: nil, keyEquivalent: "")
            item.image = NSImage(systemSymbolName: "arrow.triangle.2.circlepath", accessibilityDescription: nil)
            item.submenu = NSMenu()
            for format in OutputFormat.options(for: files, of: kind) {
                item.submenu?.addItem(withTitle: format.title, action: kind.action, keyEquivalent: "")
            }
            menu.addItem(item)
        }
        return menu
    }

    @objc fileprivate func convertImages(_ sender: NSMenuItem) {
        convert(.image, to: sender.title)
    }

    @objc fileprivate func convertVideos(_ sender: NSMenuItem) {
        convert(.video, to: sender.title)
    }

    // Finder only round-trips a menu item's title and action, so those two identify the format.
    private func convert(_ kind: MediaKind, to title: String) {
        let files = selection
        guard let format = OutputFormat.options(for: files, of: kind).first(where: { $0.title == title }),
              let url = ConversionRequest(files: files, format: format)?.url
        else { return }
        NSWorkspace.shared.open(url)
    }

    private var selection: [URL] {
        FIFinderSyncController.default().selectedItemURLs() ?? []
    }
}

private extension MediaKind {
    var menuTitle: String {
        switch self {
        case .image: "Convert Images to"
        case .video: "Convert Videos to"
        }
    }

    var action: Selector {
        switch self {
        case .image: #selector(FinderSync.convertImages)
        case .video: #selector(FinderSync.convertVideos)
        }
    }
}
