//
//  ContentView.swift
//  Transcreen
//
//  Created by Phineas Guo on 2026/4/1.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var model: AppModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle("Enable Translation", isOn: Binding(
                get: { model.isTranslationEnabled },
                set: { model.setEnabled($0) }
            ))
            
            Picker("Source Language", selection: $model.sourceLanguage) {
                ForEach(SourceLanguage.allCases) { language in
                    Text(language.displayName).tag(language)
                }
            }
            .pickerStyle(.menu)
            
            Picker("Target Language", selection: $model.targetLanguage) {
                ForEach(TargetLanguage.allCases) { language in
                    Text(language.displayName).tag(language)
                }
            }
            .pickerStyle(.menu)


            Text(model.statusMessage)
                .font(.caption)
                .foregroundStyle(.secondary)

            if model.translationUnavailable {
                Text("Translation requires language resources. Install the source and target  language in System Settings.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Button("Open Language Settings") {
                    model.openLanguageSettings()
                }
            }

            HStack {
                Spacer()
                Button("Quit") {
                    NSApp.terminate(nil)
                }
            }
        }
        .padding(14)
        .frame(width: 300)
        .background(
            WindowConfigurator { window in
                model.controlWindow = window
                window.level = .floating
                window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
                window.titleVisibility = .hidden
                window.titlebarAppearsTransparent = true
                window.isMovableByWindowBackground = true
            }
        )
    }
}

#Preview {
    ContentView()
        .environmentObject(AppModel())
}
