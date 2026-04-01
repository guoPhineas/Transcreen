//
//  HoverMonitor.swift
//  Transcreen
//
//  Created by Phineas Guo on 2026/4/1.
//

import AppKit

final class HoverMonitor {
    var hoverDelay: TimeInterval = 0.6
    var onHover: ((CGPoint) -> Void)?
    var onMove: ((CGPoint) -> Void)?

    private var monitor: Any?
    private var timer: Timer?
    private var lastPoint: CGPoint = .zero

    func start() {
        guard monitor == nil else { return }
        monitor = NSEvent.addGlobalMonitorForEvents(matching: [.mouseMoved]) { [weak self] _ in
            guard let self else { return }
            self.lastPoint = NSEvent.mouseLocation
            self.onMove?(self.lastPoint)
            self.scheduleHoverCallback()
        }
    }

    func stop() {
        if let monitor {
            NSEvent.removeMonitor(monitor)
            self.monitor = nil
        }
        timer?.invalidate()
        timer = nil
    }

    private func scheduleHoverCallback() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: hoverDelay, repeats: false) { [weak self] _ in
            guard let self else { return }
            self.onHover?(self.lastPoint)
        }
    }
}
