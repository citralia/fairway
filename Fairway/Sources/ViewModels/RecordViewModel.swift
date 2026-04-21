import SwiftUI
import AVFoundation
import Combine

// MARK: - Record View Model

@MainActor
final class RecordViewModel: ObservableObject {

    // MARK: - Published State

    @Published var recordingMode: RecordingMode = .swing
    @Published var selectedClub: ClubType = .driver
    @Published var isRecording = false
    @Published var countdownValue: Int = 0
    @Published var showCountdown = false
    @Published var isAnalyzing = false
    @Published var analysisProgress: Double = 0
    @Published var analysisComplete = false
    @Published var showAnalysisResult = false

    @Published var cameraAngleAcceptable = false
    @Published var cameraFeedback = "Position camera 6 feet behind the ball"

    @Published var analysisResult: AnalysisState?
    @Published var capturedVideoURL: URL?
    @Published var errorMessage: String?
    @Published var showError = false

    // MARK: - Services

    let cameraService = CameraService()
    private let poseService = PoseDetectionService()
    private let coachingEngine = CoachingEngine()
    private let trackingService = BallTrackingService()

    // MARK: - Types

    enum RecordingMode: String, CaseIterable {
        case swing = "Swing"
        case ballTrack = "Ball Track"
        case speed = "Speed"

        var icon: String {
            switch self {
            case .swing: return "figure.golf"
            case .ballTrack: return "circle.circle"
            case .speed: return "speedometer"
            }
        }
    }

    enum ClubType: String, CaseIterable {
        case driver = "Driver"
        case threeWood = "3-Wood"
        case fiveIron = "5-Iron"
        case sevenIron = "7-Iron"
        case nineIron = "9-Iron"
        case pitchingWedge = "Pitching Wedge"
        case wedge = "Wedge"
        case putter = "Putter"

        var displayName: String { rawValue }
    }

    // MARK: - Analysis State

    struct AnalysisState {
        var metrics: SwingMetrics
        var insight: CoachingInsight
        var quality: PoseDetectionService.AnalysisQuality
        var issues: [String]
        var videoURL: URL?
        var ballTrackingResult: BallTrackingService.TrackingResult?
    }

    // MARK: - Initialization

    init() {
        Task {
            await cameraService.checkAuthorization()
            if cameraService.isAuthorized {
                try? await cameraService.setupSession()
                cameraService.startSession()
            }
        }
    }

    // MARK: - Recording

    func startRecording() {
        guard !isRecording else { return }

        showCountdown = true
        countdownValue = 3

        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            guard let self = self else { timer.invalidate(); return }

            Task { @MainActor in
                if self.countdownValue > 1 {
                    self.countdownValue -= 1
                } else {
                    timer.invalidate()
                    self.showCountdown = false
                    self.isRecording = true
                    self.cameraService.startRecording()
                }
            }
        }
    }

    func stopRecording() {
        cameraService.stopRecording()
        isRecording = false

        // Small delay to let the video file finish writing
        Task {
            try? await Task.sleep(nanoseconds: 500_000_000)
            if let url = cameraService.capturedVideoURL {
                self.capturedVideoURL = url
                await analyzeSwing(videoURL: url)
            }
        }
    }

    func cancelRecording() {
        cameraService.stopRecording()
        isRecording = false
        showCountdown = false
        countdownValue = 0
    }

    // MARK: - Analysis

    private func analyzeSwing(videoURL: URL) async {
        isAnalyzing = true
        analysisProgress = 0
        analysisComplete = false
        errorMessage = nil

        do {
            // Run pose analysis
            analysisProgress = 0.2
            let poseResult = try await poseService.analyzeSwing(videoURL: videoURL, frameInterval: 3)

            analysisProgress = 0.7

            // Generate coaching insight
            let insight = coachingEngine.generateInsight(
                metrics: poseResult.metrics,
                club: selectedClub.displayName
            )

            analysisProgress = 0.9

            // Try ball tracking if in ball track mode
            var ballResult: BallTrackingService.TrackingResult?
            if recordingMode == .ballTrack || recordingMode == .swing {
                do {
                    ballResult = try await trackingService.trackBall(
                        videoURL: videoURL,
                        startTime: 0,
                        endTime: poseResult.frames.last?.timestamp ?? 3.0
                    )
                } catch {
                    // Ball tracking is best-effort
                    ballResult = nil
                }
            }

            analysisProgress = 1.0

            analysisResult = AnalysisState(
                metrics: poseResult.metrics,
                insight: insight,
                quality: poseResult.analysisQuality,
                issues: poseResult.issues,
                videoURL: videoURL,
                ballTrackingResult: ballResult
            )

            isAnalyzing = false
            analysisComplete = true
            showAnalysisResult = true

        } catch {
            isAnalyzing = false
            errorMessage = error.localizedDescription
            showError = true
        }
    }

    // MARK: - Cleanup

    func cleanup() {
        cameraService.stopSession()
    }

    func reset() {
        analysisResult = nil
        capturedVideoURL = nil
        showAnalysisResult = false
        isAnalyzing = false
        analysisProgress = 0
    }
}

// MARK: - Non-isolated extensions for use in closures

extension RecordViewModel {
    nonisolated var cameraService: CameraService { _cameraService }
    private let _cameraService: CameraService = CameraService()
}
