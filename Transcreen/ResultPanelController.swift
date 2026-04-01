//
//  ResultPanelController.swift
//  Transcreen
//
//  Created by Phineas Guo on 2026/4/1.
//

import AppKit
import SwiftUI

final class ResultPanelController {
    private var panel: NSPanel?
    private var hostingView: NSHostingView<ResultView>?
    private var lastAnchorPoint: CGPoint?

    func show(text: String, sourceText: String, at point: CGPoint) {
        let view = ResultView(translatedText: text, sourceText: sourceText)

        if panel == nil {
            let panel = NSPanel(
                contentRect: .zero,
                styleMask: [.nonactivatingPanel, .borderless],
                backing: .buffered,
                defer: false
            )
            panel.isOpaque = false
            panel.backgroundColor = .clear
            panel.hasShadow = true
            panel.level = .floating
            panel.ignoresMouseEvents = true
            panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

            let hostingView = NSHostingView(rootView: view)
            hostingView.translatesAutoresizingMaskIntoConstraints = false
            panel.contentView = hostingView
            panel.contentView?.wantsLayer = true

            self.panel = panel
            self.hostingView = hostingView
        } else {
            hostingView?.rootView = view
        }

        guard let panel, let hostingView else { return }
        let fittingSize = hostingView.fittingSize
        panel.setContentSize(fittingSize)
        position(panel: panel, size: fittingSize, at: point)
        panel.orderFrontRegardless()
        lastAnchorPoint = point
    }

    func hide() {
        panel?.orderOut(nil)
        lastAnchorPoint = nil
    }

    func hideIfMoved(from point: CGPoint, threshold: CGFloat) {
        guard let lastAnchorPoint else { return }
        let distance = hypot(point.x - lastAnchorPoint.x, point.y - lastAnchorPoint.y)
        if distance > threshold {
            hide()
        }
    }

    private func position(panel: NSPanel, size: CGSize, at point: CGPoint) {
        guard let screen = NSScreen.screens.first(where: { $0.frame.contains(point) }) else {
            panel.setFrameOrigin(point)
            return
        }

        let padding: CGFloat = 12
        var origin = CGPoint(x: point.x + padding, y: point.y - size.height - padding)

        if origin.y < screen.frame.minY + padding {
            origin.y = point.y + padding
        }
        if origin.x + size.width > screen.frame.maxX - padding {
            origin.x = screen.frame.maxX - size.width - padding
        }
        if origin.y + size.height > screen.frame.maxY - padding {
            origin.y = screen.frame.maxY - size.height - padding
        }

        panel.setFrameOrigin(origin)
    }
}

struct ResultView: View {
    let translatedText: String
    let sourceText: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(translatedText)
                .font(.system(size: 14, weight: .semibold))
            Text(sourceText)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: 360, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(10)
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}
