import AVFoundation
import UIKit
import Vision

// MARK: - Camera Service

final class CameraService: NSObject, ObservableObject {
    @Published var isAuthorized = false
    @Published var isRecording = false
    @Published var recordingDuration: TimeInterval = 0
    @Published var cameraAngleAcceptable = false
    @Published var cameraFeedback: String = "Position camera 6 feet behind the ball"
    @Published var capturedVideoURL: URL?
    @Published var previewLayer: AVCaptureVideoPreviewLayer?

    private var captureSession: AVCaptureSession?
    private var videoOutput: AVCaptureMovieFileOutput?
    private var videoDevice: AVCaptureDevice?
    private var recordingTimer: Timer?
    private var recordingStartTime: Date?

    private let feedbackGenerator = UIImpactFeedbackGenerator(style: .medium)

    // MARK: - Authorization

    func checkAuthorization() async {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            await MainActor.run { isAuthorized = true }
        case .notDetermined:
            let granted = await AVCaptureDevice.requestAccess(for: .video)
            await MainActor.run { isAuthorized = granted }
        default:
            await MainActor.run { isAuthorized = false }
        }
    }

    // MARK: - Setup

    func setupSession() async throws {
        let session = AVCaptureSession()
        session.sessionPreset = .inputPriority

        // Find 240fps capable device
        guard let device = find240fpsDevice() else {
            // Fall back to highest available frame rate
            guard let fallback = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
                throw CameraError.deviceNotFound
            }
            session.beginConfiguration()
            let input = try AVCaptureDeviceInput(device: fallback)
            if session.canAddInput(input) { session.addInput(input) }
            session.commitConfiguration()
            self.captureSession = session
            self.videoDevice = fallback
            await MainActor.run { setupPreviewLayer(session: session) }
            return
        }

        self.videoDevice = device

        session.beginConfiguration()

        let input = try AVCaptureDeviceInput(device: device)
        if session.canAddInput(input) { session.addInput(input) }

        // Configure format for 240fps
        try configure240fpsFormat(device: device)

        let output = AVCaptureMovieFileOutput()
        if session.canAddOutput(output) { session.addOutput(output) }

        session.commitConfiguration()

        self.captureSession = session
        self.videoOutput = output

        await MainActor.run { setupPreviewLayer(session: session) }
    }

    private func find240fpsDevice() -> AVCaptureDevice? {
        let discoverySession = AVCaptureDevice.DiscoverySession(
            deviceTypes: [.builtInWideAngleCamera, .builtInDualWideAngleCamera, .builtInTripleCamera],
            mediaType: .video,
            position: .back
        )

        for device in discoverySession.devices {
            for format in device.formats {
                for range in format.videoSupportedFrameRateRanges {
                    if range.maxFrameRate >= 240 {
                        return device
                    }
                }
            }
        }
        return nil
    }

    private func configure240fpsFormat(device: AVCaptureDevice) throws {
        try device.lockForConfiguration()

        for format in device.formats {
            for range in format.videoSupportedFrameRateRanges {
                if range.maxFrameRate >= 240 {
                    device.activeFormat = format
                    device.activeVideoMinFrameDuration = CMTime(value: 1, timescale: 240)
                    device.activeVideoMaxFrameDuration = CMTime(value: 1, timescale: 240)
                    device.unlockForConfiguration()
                    return
                }
            }
        }

        // Try 120fps as fallback
        for format in device.formats {
            for range in format.videoSupportedFrameRateRanges {
                if range.maxFrameRate >= 120 {
                    device.activeFormat = format
                    device.activeVideoMinFrameDuration = CMTime(value: 1, timescale: 120)
                    device.activeVideoMaxFrameDuration = CMTime(value: 1, timescale: 120)
                    device.unlockForConfiguration()
                    return
                }
            }
        }

        device.unlockForConfiguration()
    }

    @MainActor
    private func setupPreviewLayer(session: AVCaptureSession) {
        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspectFill
        self.previewLayer = layer
    }

    // MARK: - Session Control

    func startSession() {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.captureSession?.startRunning()
        }
    }

    func stopSession() {
        captureSession?.stopRunning()
    }

    // MARK: - Recording

    func startRecording() {
        guard let output = videoOutput else { return }

        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileName = "swing_\(UUID().uuidString).mov"
        let fileURL = documentsPath.appendingPathComponent(fileName)

        output.startRecording(to: fileURL, recordingDelegate: self)
        isRecording = true
        recordingStartTime = Date()

        recordingTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self, let start = self.recordingStartTime else { return }
            self.recordingDuration = Date().timeIntervalSince(start)
        }

        feedbackGenerator.impactOccurred()
    }

    func stopRecording() {
        videoOutput?.stopRecording()
        recordingTimer?.invalidate()
        recordingTimer = nil
        isRecording = false
    }

    // MARK: - Camera Angle Analysis

    func analyzeCameraAngle(sampleBuffer: CMSampleBuffer) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }

        let request = VNDetectHumanBodyPose3DRequest { [weak self] request, error in
            guard error == nil,
                  let observations = request.results as? [VNHumanBodyPose3DObservation],
                  let observation = observations.first else {
                DispatchQueue.main.async {
                    self?.cameraAngleAcceptable = false
                    self?.cameraFeedback = "Stand to the side of the swing — we need a side view"
                }
                return
            }

            self?.evaluateBodyAngle(observation: observation)
        }

        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .up, options: [:])
        try? handler.perform([request])
    }

    private func evaluateBodyAngle(observation: VNHumanBodyPose3DObservation) {
        // Get key joints to determine camera angle
        guard let leftShoulder = try? observation.recognizedPoint(.rightShoulder),
              let rightShoulder = try? observation.recognizedPoint(.leftShoulder),
              let leftHip = try? observation.recognizedPoint(.rightHip),
              let rightHip = try? observation.recognizedPoint(.leftHip) else {
            DispatchQueue.main.async {
                self.cameraAngleAcceptable = false
                self.cameraFeedback = "Move so your full body is visible in frame"
            }
            return
        }

        // Calculate shoulder line angle relative to camera plane
        let shoulderVector = SIMD3<Double>(
            rightShoulder.position.x - leftShoulder.position.x,
            rightShoulder.position.y - leftShoulder.position.y,
            rightShoulder.position.z - leftShoulder.position.z
        )

        let hipVector = SIMD3<Double>(
            rightHip.position.x - leftHip.position.x,
            rightHip.position.y - leftHip.position.y,
            rightHip.position.z - leftHip.position.z
        )

        // If camera is perpendicular to the swing plane, shoulders and hips form a line pointing toward the camera
        // The x-component of this vector tells us the angle
        let shoulderAngleFromPerpendicular = abs(atan2(shoulderVector.z, shoulderVector.x)) * 180 / .pi
        let hipAngleFromPerpendicular = abs(atan2(hipVector.z, hipVector.x)) * 180 / .pi

        // Ideal side view: these values should be close to 90° (vector pointing toward camera)
        let angleConsistency = abs(shoulderAngleFromPerpendicular - hipAngleFromPerpendicular)

        DispatchQueue.main.async {
            // Acceptable if: angle is near 90° (side-on) AND consistent between shoulders and hips
            let isSideOn = shoulderAngleFromPerpendicular > 60 && shoulderAngleFromPerpendicular < 120
            let isConsistent = angleConsistency < 25

            self.cameraAngleAcceptable = isSideOn && isConsistent

            if isSideOn && isConsistent {
                self.cameraFeedback = "✓ Angle looks good"
            } else if !isSideOn {
                if shoulderAngleFromPerpendicular < 60 {
                    self.cameraFeedback = "Move camera slightly to your left"
                } else {
                    self.cameraFeedback = "Move camera slightly to your right"
                }
            } else {
                self.cameraFeedback = "Align camera perpendicular to swing plane"
            }
        }
    }
}

// MARK: - AVCaptureFileOutputRecordingDelegate

extension CameraService: AVCaptureFileOutputRecordingDelegate {
    func fileOutput(_ output: AVCaptureFileOutput, didFinishRecordingTo outputFileURL: URL, from connections: [AVCaptureConnection], error: Error?) {
        DispatchQueue.main.async {
            self.capturedVideoURL = outputFileURL
            self.feedbackGenerator.impactOccurred()
        }
    }
}

// MARK: - Camera Errors

enum CameraError: Error, LocalizedError {
    case deviceNotFound
    case configurationFailed
    case recordingFailed

    var errorDescription: String? {
        switch self {
        case .deviceNotFound: return "Camera device not found"
        case .configurationFailed: return "Failed to configure camera"
        case .recordingFailed: return "Recording failed"
        }
    }
}
