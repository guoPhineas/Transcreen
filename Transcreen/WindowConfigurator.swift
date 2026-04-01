//
//  WindowConfigurator.swift
//  Transcreen
//
//  Created by Phineas Guo on 2026/4/1.
//

import AppKit
import SwiftUI

struct WindowConfigurator: NSViewRepresentable {
    let onUpdate: (NSWindow) -> Void

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async {
            if let window = view.window {
                onUpdate(window)
            }
        }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        DispatchQueue.main.async {
            if let window = nsView.window {
                onUpdate(window)
            }
        }
    }
}
