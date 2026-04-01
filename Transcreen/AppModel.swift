//
//  AppModel.swift
//  Transcreen
//
//  Created by Phineas Guo on 2026/4/1.
//

import AppKit
import Combine
import NaturalLanguage
import SwiftUI

@MainActor
final class AppModel: ObservableObject {
    @Published var isTranslationEnabled = false
    @Published var targetLanguage: TargetLanguage = .english
    @Published var sourceLanguage: SourceLanguage = .auto
    @Published var statusMessage = "Idle"
    @Published var lastSourceText = ""
    @Published var lastTranslatedText = ""
    @Published var translationUnavailable = false

    weak var controlWindow: NSWindow?

    private let hoverMonitor = HoverMonitor()
    private let captureService = ScreenCaptureService()
    private let ocrService = OCRService()
    private let translationService = TranslationService()
    private let resultPanel = ResultPanelController()

    private var hoverTask: Task<Void, Never>?
    private var lastTriggerPoint: CGPoint?
    private var lastTriggerTime: Date?

    init() {
        hoverMonitor.onHover = { [weak self] point in
            guard let self else { return }
            Task { @MainActor in
                await self.handleHover(at: point)
            }
        }
        hoverMonitor.onMove = { [weak self] point in
            guard let self else { return }
            self.resultPanel.hideIfMoved(from: point, threshold: 24)
        }
    }

    func setEnabled(_ enabled: Bool) {
        isTranslationEnabled = enabled
        if enabled {
            requestPermissionsIfNeeded()
            captureService.startIfNeeded()
            hoverMonitor.start()
            statusMessage = "Hover to translate"
            translationUnavailable = false
        } else {
            hoverTask?.cancel()
            hoverMonitor.stop()
            captureService.stop()
            resultPanel.hide()
            statusMessage = "Paused"
            translationUnavailable = false
        }
    }

    func showControlWindow() {
        guard let controlWindow else { return }
        controlWindow.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func openLanguageSettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.Localization") else { return }
        NSWorkspace.shared.open(url)
    }

    private func requestPermissionsIfNeeded() {
        _ = captureService.requestAccessIfNeeded()
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
    }

    private func shouldThrottle(at point: CGPoint) -> Bool {
        let now = Date()
        if let lastTime = lastTriggerTime, now.timeIntervalSince(lastTime) < 0.8 {
            return true
        }
        if let lastPoint = lastTriggerPoint {
            let distance = hypot(point.x - lastPoint.x, point.y - lastPoint.y)
            if distance < 8 {
                return true
            }
        }
        return false
    }

    private func handleHover(at point: CGPoint) async {
        guard isTranslationEnabled else { return }
        guard !shouldThrottle(at: point) else { return }

        lastTriggerPoint = point
        lastTriggerTime = Date()

        hoverTask?.cancel()
        hoverTask = Task { [weak self] in
            guard let self else { return }
            guard let screen = NSScreen.screens.first(where: { $0.frame.contains(point) }) else { return }
            await self.captureService.ensureStream(for: screen)

            let captureSize = CGSize(width: 420, height: 220)
            guard let image = self.captureService.captureImage(around: point, in: screen, size: captureSize) else {
                return
            }
            let results = await self.ocrService.recognizeText(in: image)
            guard let bestText = Self.combineText(from: results) else {
                return
            }

            let detectedLanguage = LanguageDetector.detectLanguage(for: bestText)
            let chosenSource = self.sourceLanguage.nlLanguage ?? detectedLanguage
            guard let chosenSource, chosenSource != self.targetLanguage.nlLanguage else {
                return
            }

            let translated = await self.translationService.translate(bestText, from: chosenSource, to: self.targetLanguage)
            self.lastSourceText = bestText
            self.lastTranslatedText = translated
            if translated == bestText {
                self.statusMessage = "Translation unavailable"
                self.translationUnavailable = true
            } else {
                self.statusMessage = "Translated"
                self.translationUnavailable = false
            }
            self.resultPanel.show(text: translated, sourceText: bestText, at: point)
        }
    }
}

enum LanguageDetector {
    static func detectLanguage(for text: String) -> NLLanguage? {
        let recognizer = NLLanguageRecognizer()
        recognizer.processString(text)
        return recognizer.dominantLanguage
    }
}

private extension AppModel {
    static func combineText(from results: [RecognizedText]) -> String? {
        guard !results.isEmpty else { return nil }
        let focusRect = CGRect(x: 0.3, y: 0.3, width: 0.4, height: 0.4)
        let focused = results.filter { $0.boundingBox.intersects(focusRect) }
        let candidates = focused.isEmpty ? results : focused
        let sorted = candidates.sorted {
            if $0.boundingBox.maxY == $1.boundingBox.maxY {
                return $0.boundingBox.minX < $1.boundingBox.minX
            }
            return $0.boundingBox.maxY > $1.boundingBox.maxY
        }
        let joined = sorted.map { $0.text }.joined(separator: " ").trimmingCharacters(in: .whitespacesAndNewlines)
        return joined.isEmpty ? nil : joined
    }
}
