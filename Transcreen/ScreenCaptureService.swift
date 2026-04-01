//
//  ScreenCaptureService.swift
//  Transcreen
//
//  Created by Phineas Guo on 2026/4/1.
//

import AppKit
import CoreGraphics
import CoreImage
import CoreMedia
import ScreenCaptureKit

final class ScreenCaptureService: NSObject, SCStreamOutput {
    private let outputQueue = DispatchQueue(label: "ScreenCaptureService.output")
    private let imageQueue = DispatchQueue(label: "ScreenCaptureService.image")
    private let ciContext = CIContext()

    private var stream: SCStream?
    private var display: SCDisplay?
    private var latestImage: CGImage?
    private var isRunning = false
    private var displayID: CGDirectDisplayID?

    func requestAccessIfNeeded() -> Bool {
        if CGPreflightScreenCaptureAccess() {
            return true
        }
        return CGRequestScreenCaptureAccess()
    }

    func startIfNeeded() {
        guard let screen = NSScreen.main ?? NSScreen.screens.first else { return }
        Task { await ensureStream(for: screen) }
    }

    func stop() {
        Task { @MainActor in
            await stopCapture()
        }
    }

    func captureImage(around point: CGPoint, in screen: NSScreen, size: CGSize) -> CGImage? {
        let image = imageQueue.sync { latestImage }
        guard let image, let display else { return nil }

        let screenFrame = screen.frame
        let localX = point.x - screenFrame.minX
        let localY = point.y - screenFrame.minY

        let scaleX = CGFloat(display.width) / screenFrame.width
        let scaleY = CGFloat(display.height) / screenFrame.height

        let pixelX = localX * scaleX
        let pixelY = (screenFrame.height - localY) * scaleY

        let cropWidth = size.width * scaleX
        let cropHeight = size.height * scaleY

        var cropRect = CGRect(
            x: pixelX - (cropWidth / 2.0),
            y: pixelY - (cropHeight / 2.0),
            width: cropWidth,
            height: cropHeight
        )

        let imageRect = CGRect(x: 0, y: 0, width: image.width, height: image.height)
        cropRect = cropRect.intersection(imageRect)
        guard cropRect.width > 4, cropRect.height > 4 else { return nil }
        return image.cropping(to: cropRect)
    }

    @MainActor
    func ensureStream(for screen: NSScreen) async {
        let screenID = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID
        guard let screenID else { return }
        if displayID == screenID, isRunning { return }

        await stopCapture()
        do {
            let content = try await SCShareableContent.current
            guard let display = content.displays.first(where: { $0.displayID == screenID }) else { return }
            self.display = display
            displayID = screenID

            let filter = SCContentFilter(display: display, excludingApplications: [], exceptingWindows: [])
            let configuration = SCStreamConfiguration()
            configuration.width = display.width
            configuration.height = display.height
            configuration.minimumFrameInterval = CMTime(value: 1, timescale: 5)
            configuration.queueDepth = 1
            configuration.showsCursor = false

            let stream = SCStream(filter: filter, configuration: configuration, delegate: nil)
            try stream.addStreamOutput(self, type: SCStreamOutputType.screen, sampleHandlerQueue: outputQueue)
            try await stream.startCapture()
            self.stream = stream
            isRunning = true
        } catch {
            isRunning = false
        }
    }

    @MainActor
    private func stopCapture() async {
        try? await stream?.stopCapture()
        stream = nil
        display = nil
        displayID = nil
        imageQueue.sync {
            latestImage = nil
        }
        isRunning = false
    }

    @MainActor
    private func startStream() async {
        guard let screen = NSScreen.main ?? NSScreen.screens.first else { return }
        await ensureStream(for: screen)
    }

    func stream(_ stream: SCStream, didOutputSampleBuffer sampleBuffer: CMSampleBuffer, of outputType: SCStreamOutputType) {
        guard outputType == .screen, let imageBuffer = sampleBuffer.imageBuffer else { return }
        let ciImage = CIImage(cvImageBuffer: imageBuffer)
        guard let cgImage = ciContext.createCGImage(ciImage, from: ciImage.extent) else { return }
        imageQueue.sync {
            latestImage = cgImage
        }
    }
}
