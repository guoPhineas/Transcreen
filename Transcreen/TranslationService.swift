//
//  TranslationService.swift
//  Transcreen
//
//  Created by Phineas Guo on 2026/4/1.
//

import Foundation
import NaturalLanguage
#if canImport(Translation)
import Translation
#endif

final class TranslationService {
    func translate(_ text: String, from sourceLanguage: NLLanguage, to target: TargetLanguage) async -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "" }

        if #available(macOS 26.0, *) {
            let source = Locale.Language(identifier: sourceLanguage.rawValue)
            let targetLanguage = target.localeLanguage
            return await translateWithFramework(trimmed, source: source, target: targetLanguage)
        }
        return trimmed
    }

    @available(macOS 26.0, *)
    private func translateWithFramework(_ text: String, source: Locale.Language, target: Locale.Language) async -> String {
        let session = TranslationSession(installedSource: source, target: target)
        do {
            let response = try await session.translate(text)
            return response.targetText
        } catch {
            return text
        }
    }
}

private extension TargetLanguage {
    var localeLanguage: Locale.Language {
        switch self {
        case .english:
            return Locale.Language(identifier: "en")
        case .chineseSimplified:
            return Locale.Language(identifier: "zh-Hans")
        case .japanese:
            return Locale.Language(identifier: "ja")
        case .korean:
            return Locale.Language(identifier: "ko")
        case .french:
            return Locale.Language(identifier: "fr")
        case .german:
            return Locale.Language(identifier: "de")
        case .spanish:
            return Locale.Language(identifier: "es")
        }
    }
}
