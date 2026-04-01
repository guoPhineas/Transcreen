//
//  TargetLanguage.swift
//  Transcreen
//
//  Created by Phineas Guo on 2026/4/1.
//

import Foundation
import NaturalLanguage

enum TargetLanguage: String, CaseIterable, Identifiable {
    case english = "English"
    case chineseSimplified = "Chinese (Simplified)"
    case japanese = "Japanese"
    case korean = "Korean"
    case french = "French"
    case german = "German"
    case spanish = "Spanish"

    var id: String { rawValue }
    var displayName: String { rawValue }

    var nlLanguage: NLLanguage {
        switch self {
        case .english:
            return .english
        case .chineseSimplified:
            return .simplifiedChinese
        case .japanese:
            return .japanese
        case .korean:
            return .korean
        case .french:
            return .french
        case .german:
            return .german
        case .spanish:
            return .spanish
        }
    }
}
