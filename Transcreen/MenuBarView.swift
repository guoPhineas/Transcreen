//
//  MenuBarView.swift
//  Transcreen
//
//  Created by Phineas Guo on 2026/4/1.
//

import SwiftUI

struct MenuBarView: View {
    @EnvironmentObject var model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Toggle("Enable Translation", isOn: Binding(
                get: { model.isTranslationEnabled },
                set: { model.setEnabled($0) }
            ))
            Button("Show Control Window") {
                model.showControlWindow()
            }
            Divider()
            Button("Quit") {
                NSApp.terminate(nil)
            }
        }
        .padding(8)
    }
}
