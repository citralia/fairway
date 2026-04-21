import Vision
import AVFoundation
import CoreImage
import UIKit

// MARK: - Ball Tracking Service

/// Tracks a golf ball through video frames using Vision object detection.
/// Extracts trajectory to calculate launch angle, direction, and estimated distance.
final class BallTrackingService {

    // MARK: - Types

    struct TrackingResult {
        var ballPositions: [BallPosition]
        var launchDirection: Double      // degrees (0 = straight, negative = left, positive = right)
        var launchAngle: Double          // degrees from horizontal
        var estimatedCarry: Double       // yards
        var estimatedTotal: Double       // yards
        var trajectoryQuality: TrajectoryQuality
    }

    struct BallPosition {
        var frameIndex: Int
        var timestamp: TimeInterval
        var pixelPosition: CGPoint    // Normalized 0-1
        var pixelRadius: CGFloat       // Estimated ball radius in pixels
    }

    enum TrajectoryQuality: String {
        case excellent = "Excellent"
        case good = "Good"
        case fair = "Fair"
        case poor = "Poor — insufficient frames"

        var color: String {
            switch self {
            case .excellent: return "green"
            case .good: return "blue"
            case .fair: return "orange"
            case .poor: return "red"
            }
        }
    }

    // MARK: - Constants

    // Golf ball apparent size at typical filming distance
    // At 6 feet with a phone lens, a golf ball is roughly 20-40 pixels in diameter
    private let minBallRadius: CGFloat = 5
    private let maxBallRadius: CGFloat = 80

    // Physics constants
    private let gravity: Double = 9.81  // m/s²
    private let yardsToMeters: Double = 0.9144

    // Minimum frames needed for valid trajectory
    private let minTrackingFrames = 5

    // MARK: - Main Tracking

    /// Tracks the ball through a video and returns trajectory metrics.
    /// Call this after impact is detected (via audio spike or manual trigger).
    func trackBall(videoURL: URL, startTime: TimeInterval, endTime: TimeInterval) async throws -> TrackingResult {
        let positions = try await extractBallPositions(videoURL: videoURL, startTime: startTime, endTime: endTime)

        guard positions.count >= minTrackingFrames else {
            return TrackingResult(
                ballPositions: positions,
                launchDirection: 0,
                launchAngle: 0,
                estimatedCarry: 0,
                estimatedTotal: 0,
                trajectoryQuality: .poor
            )
        }

        let launchDirection = calculateLaunchDirection(positions: positions)
        let launchAngle = calculateLaunchAngle(positions: positions)
        let (carry, total) = estimateDistances(positions: positions)
        let quality = assessQuality(positions: positions)

        return TrackingResult(
            ballPositions: positions,
            launchDirection: launchDirection,
            launchAngle: launchAngle,
            estimatedCarry: carry,
            estimatedTotal: total,
            trajectoryQuality: quality
        )
    }

    // MARK: - Ball Position Extraction

    private struct VNDetectionRequest {
        var request: VNDetectRectanglesRequest

        init() {
            request = VNDetectRectanglesRequest()
            request.minimumAspectRatio = 0.8
            request.maximumAspectRatio = 1.2
            request.minimumSize = 0.001
            request.maximumObservations = 10
        }
    }

    private func extractBallPositions(videoURL: URL, startTime: TimeInterval, endTime: TimeInterval) async throws -> [BallPosition] {
        let asset = AVAsset(url: videoURL)
        let tracks = try await asset.loadTracks(withMediaType: .video)
        guard let videoTrack = tracks.first else {
            throw TrackingError.noVideoTrack
        }

        let frameRate = try await videoTrack.load(.nominalFrameRate)
        let reader = try AVAssetReader(asset: asset)

        let outputSettings: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
        ]
        let readerOutput = AVAssetReaderTrackOutput(track: videoTrack, outputSettings: outputSettings)
        reader.add(readerOutput)

        let startSeconds = startTime
        let endSeconds = endTime

        reader.startReading()

        var positions: [BallPosition] = []
        var frameIndex = 0
        let framesPerSecond = Double(frameRate)

        while reader.status == .reading {
            guard let sampleBuffer = readerOutput.copyNextSampleBuffer() else { break }

            let timestamp = CMSampleBufferGetPresentationTimeStamp(sampleBuffer).seconds

            if timestamp < startSeconds { frameIndex += 1; continue }
            if timestamp > endSeconds { break }

            guard let imageBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
                frameIndex += 1; continue
            }

            // Try circle detection first (golf ball is circular)
            if let ballPos = try? detectBallInFrame(imageBuffer: imageBuffer, frameIndex: frameIndex, timestamp: timestamp) {
                positions.append(ballPos)
            }

            frameIndex += 1
        }

        reader.cancelReading()
        return positions
    }

    private func detectBallInFrame(imageBuffer: CVPixelBuffer, frameIndex: Int, timestamp: TimeInterval) throws -> BallPosition? {
        let ciImage = CIImage(cvPixelBuffer: imageBuffer)
        let context = CIContext()

        // Use VNDetectCirclesRequest for circular object detection
        let circlesRequest = VNDetectCirclesRequest { request, error in
            guard error == nil,
                  let results = request.results as? [VNCircleObservation],
                  let circle = results.first else { return }
        }

        circlesRequest.minimumConfidence = 0.5
        circlesRequest.maximumCount = 5

        // Also try rectangle detection for cases where ball appears elliptical
        let rectangleRequest = VNDetectRectanglesRequest()
        rectangleRequest.minimumAspectRatio = 0.7
        rectangleRequest.maximumAspectRatio = 1.4
        rectangleRequest.minimumSize = 0.001
        rectangleRequest.maximumObservations = 5

        let handler = VNImageRequestHandler(cvPixelBuffer: imageBuffer, options: [:])

        var detectedPosition: CGPoint?
        var detectedRadius: CGFloat = 15

        // Try circles first
        try handler.perform([circlesRequest])
        if let circlesResults = circlesRequest.results, let circle = circles() {
            detectedPosition = CGPoint(x: circle.center.x, y: circle.center.y)
            detectedRadius = circle.radius
        }

        // Fallback to rectangles if no circles found
        if detectedPosition == nil {
            try handler.perform([rectangleRequest])
            if let rectResults = rectangleRequest.results, let rect = rectResults.first {
                // Convert rectangle center to normalized coords
                detectedPosition = CGPoint(x: rect.center.x, y: rect.center.y)
                detectedRadius = (CGFloat(rect.boundingBox.width) + CGFloat(rect.boundingBox.height)) / 2 * 0.5
            }
        }

        guard let position = detectedPosition else { return nil }

        // Filter out unreasonably large or small detections
        if detectedRadius < minBallRadius || detectedRadius > maxBallRadius {
            return nil
        }

        return BallPosition(
            frameIndex: frameIndex,
            timestamp: timestamp,
            pixelPosition: position,
            pixelRadius: detectedRadius
        )
    }

    // MARK: - Trajectory Analysis

    private func calculateLaunchDirection(positions: [BallPosition]) -> Double {
        guard positions.count >= 2 else { return 0 }

        // First few frames determine launch direction
        let sampleSize = min(5, positions.count / 2)
        let firstPositions = Array(positions.prefix(sampleSize))
        let lastPositions = Array(positions.suffix(sampleSize))

        let avgFirstX = firstPositions.map(\.pixelPosition.x).reduce(0, +) / Double(firstPositions.count)
        let avgLastX = lastPositions.map(\.pixelPosition.x).reduce(0, +) / Double(lastPositions.count)

        // X movement relative to frame width
        let xChange = avgLastX - avgFirstX

        // Convert to degrees (rough approximation)
        // Rightward movement = fade/slice (positive), Leftward = draw/hook (negative)
        let degreesPerUnitX = 30.0  // Calibration factor
        return xChange * degreesPerUnitX
    }

    private func calculateLaunchAngle(positions: [BallPosition]) -> Double {
        guard positions.count >= 3 else { return 25 } // Default driver launch angle

        // Use trajectory apex to estimate launch angle
        // Higher apex = higher launch angle
        var maxHeight: CGFloat = 0
        var apexIndex = 0

        for (index, pos) in positions.enumerated() {
            if pos.pixelPosition.y < maxHeight || index == 0 {
                // In normalized coords, lower y = higher on screen = higher in world
                if pos.pixelPosition.y < maxHeight {
                    maxHeight = pos.pixelPosition.y
                    apexIndex = index
                }
            }
        }

        // At apex, vertical velocity = 0. Use time from apex to estimate initial velocity
        guard apexIndex > 0, apexIndex < positions.count - 1 else {
            return 25
        }

        let apexPosition = positions[apexIndex]
        let startPosition = positions[0]

        // Time to reach apex
        let timeToApex = apexPosition.timestamp - startPosition.timestamp

        // If ball reached apex quickly, it was hit high
        // If it took long, launch angle was lower
        // Using simplified physics: v₀ = g * t (for apex)
        // launchAngle = arctan(vy/vh) - simplified estimation

        // Use position change between start and apex for rough angle estimation
        let dy = (startPosition.pixelPosition.y - apexPosition.pixelPosition.y)
        let dx = abs(positions.last!.pixelPosition.x - startPosition.pixelPosition.x)

        // Normalize
        let normalizedDy = Double(dy) * 100  // Assume field of view is ~100 yards
        let normalizedDx = Double(dx) * 100

        guard normalizedDx > 0.01 else { return 25 }

        let tanAngle = normalizedDy / (normalizedDx * 0.7)  // 0.7 accounts for perspective
        let angle = atan(tanAngle) * 180 / .pi

        return max(5, min(50, angle))
    }

    private func estimateDistances(positions: [BallPosition]) -> (carry: Double, total: Double) {
        guard positions.count >= 3 else { return (0, 0) }

        // Calculate trajectory arc to estimate distance
        let firstPos = positions.first!
        let lastPos = positions.last!

        // Use pixel height difference between start and apex for trajectory height estimate
        var minY: CGFloat = 1
        var maxY: CGFloat = 0

        for pos in positions {
            minY = min(minY, pos.pixelPosition.y)
            maxY = max(maxY, pos.pixelPosition.y)
        }

        let arcHeight = Double(maxY - minY)

        // Use launch angle and arc to estimate distance
        // Simplified projectile motion: d = v₀² * sin(2θ) / g
        // We estimate v₀ from arc height

        let launchAngleRad = calculateLaunchAngle(positions: positions) * .pi / 180

        // Estimate initial velocity from arc height
        // h = v₀² * sin²(θ) / (2g)
        // v₀ = sqrt(2gh / sin²(θ))
        let estimatedV0: Double
        if sin(launchAngleRad) > 0.1 {
            estimatedV0 = sqrt(2 * gravity * arcHeight * 10) / sin(launchAngleRad)  // *10 for scale
        } else {
            estimatedV0 = 50  // Default if angle is very flat
        }

        // Calculate carry distance
        let carryMeters = (estimatedV0 * estimatedV0 * sin(2 * launchAngleRad)) / gravity
        let carryYards = carryMeters / yardsToMeters

        // Total distance includes roll (roughly 10-20% of carry for driver)
        let rollFactor = launchAngleRad < 0.3 ? 1.15 : 1.08
        let totalYards = carryYards * rollFactor

        // Clamp to reasonable values
        return (
            carry: max(0, min(300, carryYards)),
            total: max(0, min(350, totalYards))
        )
    }

    private func assessQuality(positions: [BallPosition]) -> TrajectoryQuality {
        let count = positions.count

        if count >= 30 { return .excellent }
        if count >= 20 { return .good }
        if count >= 10 { return .fair }
        return .poor
    }
}

// MARK: - Errors

enum TrackingError: Error, LocalizedError {
    case noVideoTrack
    case insufficientFrames

    var errorDescription: String? {
        switch self {
        case .noVideoTrack: return "No video track found"
        case .insufficientFrames: return "Not enough frames tracked for valid trajectory"
        }
    }
}
