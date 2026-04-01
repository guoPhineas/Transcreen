//
//  TranscreenApp.swift
//  Transcreen
//
//  Created by Phineas Guo on 2026/4/1.
//

import SwiftUI

@main
struct TranscreenApp: App {
    @StateObject private var model = AppModel()

    var body: some Scene {
        Window("Transcreen", id: "control") {
            ContentView()
                .environmentObject(model)
        }
        .windowResizability(.contentSize)

        MenuBarExtra("Transcreen", systemImage: "captions.bubble") {
            MenuBarView()
                .environmentObject(model)
        }
    }
}
