//
//  OCRService.swift
//  Transcreen
//
//  Created by Phineas Guo on 2026/4/1.
//

import Vision

struct RecognizedText {
    let text: String
    let confidence: Float
    let boundingBox: CGRect
}

final class OCRService {
    func recognizeText(in image: CGImage) async -> [RecognizedText] {
        await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                let request = VNRecognizeTextRequest { request, _ in
                    let observations = request.results as? [VNRecognizedTextObservation] ?? []
                    let results: [RecognizedText] = observations.compactMap { observation in
                        guard let candidate = observation.topCandidates(1).first else { return nil }
                        return RecognizedText(
                            text: candidate.string,
                            confidence: candidate.confidence,
                            boundingBox: observation.boundingBox
                        )
                    }
                    continuation.resume(returning: results)
                }
                request.recognitionLevel = .accurate
                request.usesLanguageCorrection = true
                request.minimumTextHeight = 0.02
                request.recognitionLanguages = [
                    "en-US",
                    "zh-Hans",
                    "ja-JP",
                    "ko-KR",
                    "fr-FR",
                    "de-DE",
                    "es-ES"
                ]

                let handler = VNImageRequestHandler(cgImage: image, options: [:])
                do {
                    try handler.perform([request])
                } catch {
                    continuation.resume(returning: [])
                }
            }
        }
    }
}
