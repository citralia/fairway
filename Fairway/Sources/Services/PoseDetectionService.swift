import Vision
import AVFoundation
import CoreImage
import UIKit

// MARK: - Pose Detection Service

final class PoseDetectionService {

    // MARK: - Types

    struct PoseFrame {
        var timestamp: TimeInterval
        var joints: [JointPosition]
    }

    struct JointPosition {
        var jointName: VNHumanBodyPose3DObservation.JointName
        var position: SIMD3<Double>  // World coordinates in meters
        var confidence: Double
    }

    struct AnalysisResult {
        var metrics: SwingMetrics
        var poseFrames: [PoseFrame]
        var analysisQuality: AnalysisQuality
        var issues: [String]
    }

    enum AnalysisQuality: String {
        case excellent = "Excellent"
        case good = "Good"
        case fair = "Fair"
        case poor = "Poor"

        var color: String {
            switch self {
            case .excellent: return "green"
            case .good: return "blue"
            case .fair: return "orange"
            case .poor: return "red"
            }
        }
    }

    // MARK: - Joint Names

    private static let relevantJoints: [VNHumanBodyPose3DObservation.JointName] = [
        .root,              // Pelvis center
        .leftHip, .rightHip,
        .leftKnee, .rightKnee,
        .leftAnkle, .rightAnkle,
        .spine7,            // Mid spine
        .neck,              // Base of neck
        .head,              // Top of head
        .leftShoulder, .rightShoulder,
        .leftElbow, .rightElbow,
        .leftWrist, .rightWrist
    ]

    // MARK: - Main Analysis

    /// Analyzes a swing video and returns metrics
    /// - Parameters:
    ///   - videoURL: URL to the recorded swing video
    ///   - frameInterval: Process every N frames (default 3 = ~80fps for 240fps video)
    /// - Returns: AnalysisResult with all metrics
    func analyzeSwing(videoURL: URL, frameInterval: Int = 3) async throws -> AnalysisResult {
        let asset = AVAsset(url: videoURL)
        let frames = try await extractFrames(asset: asset, frameInterval: frameInterval)

        guard !frames.isEmpty else {
            throw PoseError.noFramesExtracted
        }

        var poseFrames: [PoseFrame] = []
        var lowConfidenceFrames: [Int] = []

        // Process each frame with Vision
        for (index, frame) in frames.enumerated() {
            let result = try await detectPose(in: frame.image)

            if let observation = result.observation {
                let joints = extractJoints(from: observation)
                let avgConfidence = joints.map(\.confidence).reduce(0, +) / Double(joints.count)

                if avgConfidence < 0.5 {
                    lowConfidenceFrames.append(index)
                }

                poseFrames.append(PoseFrame(
                    timestamp: frame.timestamp,
                    joints: joints
                ))
            }
        }

        guard !poseFrames.isEmpty else {
            throw PoseError.noPoseDetected
        }

        // Identify swing phases
        let phases = identifySwingPhases(poseFrames: poseFrames)

        // Calculate metrics
        let metrics = try calculateMetrics(poseFrames: poseFrames, phases: phases)

        // Determine quality
        let quality = determineQuality(poseFrames: poseFrames, lowConfidenceFrames: lowConfidenceFrames)

        // Collect issues
        var issues: [String] = []
        if lowConfidenceFrames.count > poseFrames.count / 3 {
            issues.append("Some frames had low pose detection confidence. Results may be less accurate.")
        }
        if poseFrames.count < 30 {
            issues.append("Short recording. Aim for a full swing from address to follow-through.")
        }

        return AnalysisResult(
            metrics: metrics,
            poseFrames: poseFrames,
            analysisQuality: quality,
            issues: issues
        )
    }

    // MARK: - Frame Extraction

    private struct VideoFrame {
        var image: CGImage
        var timestamp: TimeInterval
    }

    private func extractFrames(asset: AVAsset, frameInterval: Int) async throws -> [VideoFrame] {
        let tracks = try await asset.loadTracks(withMediaType: .video)
        guard let videoTrack = tracks.first else {
            throw PoseError.noVideoTrack
        }

        let duration = try await asset.load(.duration)
        let frameRate = try await videoTrack.load(.nominalFrameRate)
        let totalFrames = Int(duration.seconds * Double(frameRate))

        let reader = try AVAssetReader(asset: asset)
        let outputSettings: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
        ]
        let readerOutput = AVAssetReaderTrackOutput(track: videoTrack, outputSettings: outputSettings)
        reader.add(readerOutput)
        reader.startReading()

        var frames: [VideoFrame] = []
        var frameIndex = 0

        while reader.status == .reading {
            guard let sampleBuffer = readerOutput.copyNextSampleBuffer() else { break }

            if frameIndex % frameInterval == 0 {
                guard let imageBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { continue }

                let ciImage = CIImage(cvPixelBuffer: imageBuffer)
                let context = CIContext()
                guard let cgImage = context.createCGImage(ciImage, from: ciImage.extent) else { continue }

                let timestamp = CMSampleBufferGetPresentationTimeStamp(sampleBuffer).seconds

                frames.append(VideoFrame(image: cgImage, timestamp: timestamp))
            }
            frameIndex += 1
        }

        reader.cancelReading()
        return frames
    }

    // MARK: - Pose Detection

    private struct DetectionResult {
        var observation: VNHumanBodyPose3DObservation?
    }

    private func detectPose(in image: CGImage) async throws -> DetectionResult {
        try await withCheckedThrowingContinuation { continuation in
            let request = VNDetectHumanBodyPose3DRequest { request, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                let observations = request.results as? [VNHumanBodyPose3DObservation]
                continuation.resume(returning: DetectionResult(observation: observations?.first))
            }

            let handler = VNImageRequestHandler(cgImage: image, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }

    // MARK: - Extract Joints

    private func extractJoints(from observation: VNHumanBodyPose3DObservation) -> [JointPosition] {
        var joints: [JointPosition] = []

        for jointName in Self.relevantJoints {
            guard let point = try? observation.recognizedPoint(jointName) else { continue }

            // VNDetectHumanBodyPose3DRequest returns points in local coordinate system
            // We need to convert to world coordinates using the transform
            let localPosition = point.position
            let worldPosition = convertToWorldCoordinates(localPosition: localPosition, observation: observation)

            joints.append(JointPosition(
                jointName: jointName,
                position: worldPosition,
                confidence: Double(point.confidence)
            ))
        }

        return joints
    }

    private func convertToWorldCoordinates(
        localPosition: SIMD3<Float>,
        observation: VNHumanBodyPose3DObservation
    ) -> SIMD3<Double> {
        // The 3D body pose observation provides points in a local coordinate system
        // aligned with the person's body. We use the transform to get world positions.
        // For simplicity, we treat the local position as approximately world position
        // since we're measuring relative positions within a single frame.
        // The key measurements (angles, ratios) are relative and robust to this approximation.

        return SIMD3<Double>(Double(localPosition.x), Double(localPosition.y), Double(localPosition.z))
    }

    // MARK: - Swing Phase Identification

    struct SwingPhases {
        var address: Int           // Frame of address (start)
        var topOfBackswing: Int    // Frame at top of backswing
        var midDownswing: Int      // Frame at mid-downswing
        var impact: Int            // Frame at impact
        var followThrough: Int     // Frame at mid-follow-through
        var finish: Int            // Frame at finish
    }

    private func identifySwingPhases(poseFrames: [PoseFrame]) -> SwingPhases {
        guard poseFrames.count > 10 else {
            return SwingPhases(
                address: 0,
                topOfBackswing: poseFrames.count / 4,
                midDownswing: poseFrames.count / 2,
                impact: poseFrames.count * 3 / 5,
                followThrough: poseFrames.count * 3 / 4,
                finish: poseFrames.count - 1
            )
        }

        // Find wrist positions across frames to identify phases
        var wristHeights: [(frame: Int, height: Double)] = []

        for (index, frame) in poseFrames.enumerated() {
            if let rightWrist = frame.joints.first(where: { $0.jointName == .rightWrist }) {
                wristHeights.append((index, rightWrist.position.y))
            }
        }

        guard wristHeights.count > 5 else {
            return defaultPhases(frameCount: poseFrames.count)
        }

        // Address: first frame (assumed)
        let address = 0

        // Find top of backswing: highest wrist position
        let topIndex = wristHeights.max(by: { $0.height < $1.height })?.frame ?? poseFrames.count / 4

        // Find impact: wrist returns to near-start height after top
        var impact = topIndex + 1
        let addressWristHeight = wristHeights.first?.height ?? 0
        for (i, wh) in wristHeights.enumerated() {
            if wh.frame > topIndex && abs(wh.height - addressWristHeight) < 0.15 {
                impact = wh.frame
                break
            }
        }

        // Mid-downswing: halfway between top and impact
        let midDownswing = (topIndex + impact) / 2

        // Follow-through: wrist passes through on other side
        var followThrough = impact + (poseFrames.count - impact) / 3

        // Finish: last frame
        let finish = poseFrames.count - 1

        return SwingPhases(
            address: address,
            topOfBackswing: topIndex,
            midDownswing: midDownswing,
            impact: impact,
            followThrough: followThrough,
            finish: finish
        )
    }

    private func defaultPhases(frameCount: Int) -> SwingPhases {
        SwingPhases(
            address: 0,
            topOfBackswing: frameCount / 4,
            midDownswing: frameCount / 2,
            impact: frameCount * 3 / 5,
            followThrough: frameCount * 3 / 4,
            finish: frameCount - 1
        )
    }

    // MARK: - Metrics Calculation

    private func calculateMetrics(poseFrames: [PoseFrame], phases: SwingPhases) throws -> SwingMetrics {
        guard phases.impact < poseFrames.count,
              phases.topOfBackswing < poseFrames.count,
              phases.address < poseFrames.count else {
            throw PoseError.insufficientFrames
        }

        let addressFrame = poseFrames[phases.address]
        let topFrame = poseFrames[phases.topOfBackswing]
        let impactFrame = poseFrames[phases.impact]
        let midDownswingFrame = poseFrames[phases.midDownswing]
        let followThroughFrame = poseFrames[phases.followThrough]

        // Time metrics
        let backswingTime = impactFrame.timestamp - addressFrame.timestamp
        let downswingTime = impactFrame.timestamp - topFrame.timestamp
        let tempoRatio = backswingTime / max(downswingTime, 0.001)

        // Rotation metrics
        let hipRotationTop = calculateHipRotation(frame: topFrame, reference: addressFrame)
        let shoulderRotationTop = calculateShoulderRotation(frame: topFrame, reference: addressFrame)
        let xFactor = shoulderRotationTop - hipRotationTop

        let pelvisRotationAtImpact = calculatePelvisRotationAtImpact(frame: impactFrame, reference: addressFrame)
        let upperBodyRotationAtImpact = calculateUpperBodyRotationAtImpact(frame: impactFrame, reference: addressFrame)

        // Plane metrics
        let swingPlaneAngle = calculateSwingPlaneAngle(topFrame: topFrame, impactFrame: impactFrame)
        let armPlaneAngle = calculateArmPlaneAngle(frame: topFrame)

        // Weight metrics
        let weightDistributionAddress = calculateWeightDistribution(frame: addressFrame)
        let weightTransferPeak = calculateWeightTransfer(frame: midDownswingFrame)
        let weightTransferImpact = calculateWeightTransfer(frame: impactFrame)

        // Position metrics
        let kneeFlexAddress = calculateKneeFlex(frame: addressFrame)
        let spineAngleAddress = calculateSpineAngle(frame: addressFrame)
        let headStability = calculateHeadStability(poseFrames: poseFrames)
        let wristHingeTop = calculateWristHinge(frame: topFrame)

        // Impact metrics
        let handHeightAtImpact = calculateHandHeightAtImpact(frame: impactFrame)
        let shaftLeanAtImpact = calculateShaftLean(frame: impactFrame)
        let hipRotationAtImpact = calculateHipRotation(frame: impactFrame, reference: addressFrame)

        // Speed
        let clubHeadSpeed = estimateClubHeadSpeed(topFrame: topFrame, impactFrame: impactFrame)

        return SwingMetrics(
            backswingTime: backswingTime,
            downswingTime: downswingTime,
            tempoRatio: tempoRatio,
            hipRotationTop: hipRotationTop,
            shoulderRotationTop: shoulderRotationTop,
            xFactor: xFactor,
            pelvisRotationAtImpact: pelvisRotationAtImpact,
            upperBodyRotationAtImpact: upperBodyRotationAtImpact,
            swingPlaneAngle: swingPlaneAngle,
            armPlaneAngle: armPlaneAngle,
            weightDistributionAddress: weightDistributionAddress,
            weightTransferPeak: weightTransferPeak,
            weightTransferImpact: weightTransferImpact,
            kneeFlexAddress: kneeFlexAddress,
            spineAngleAddress: spineAngleAddress,
            headStabilityScore: headStability,
            wristHingeTop: wristHingeTop,
            handHeightAtImpact: handHeightAtImpact,
            shaftLeanAtImpact: shaftLeanAtImpact,
            hipRotationAtImpact: hipRotationAtImpact,
            clubHeadSpeed: clubHeadSpeed
        )
    }

    // MARK: - Rotation Calculations

    /// Calculate hip rotation at a given frame vs address reference
    private func calculateHipRotation(frame: PoseFrame, reference: PoseFrame) -> Double {
        guard let leftHip = frame.joints.first(where: { $0.jointName == .leftHip }),
              let rightHip = frame.joints.first(where: { $0.jointName == .rightHip }),
              let refLeftHip = reference.joints.first(where: { $0.jointName == .leftHip }),
              let refRightHip = reference.joints.first(where: { $0.jointName == .rightHip }) else {
            return 0
        }

        let hipCenter = SIMD3<Double>(
            (leftHip.position.x + rightHip.position.x) / 2,
            (leftHip.position.y + rightHip.position.y) / 2,
            (leftHip.position.z + rightHip.position.z) / 2
        )

        let refHipCenter = SIMD3<Double>(
            (refLeftHip.position.x + refRightHip.position.x) / 2,
            (refLeftHip.position.y + refRightHip.position.y) / 2,
            (refLeftHip.position.z + refRightHip.position.z) / 2
        )

        // Calculate rotation around the y-axis (vertical axis)
        let dx = hipCenter.x - refHipCenter.x
        let dz = hipCenter.z - refHipCenter.z

        let rotation = atan2(dz, dx) * 180 / .pi
        return abs(rotation)
    }

    /// Calculate shoulder rotation at a given frame vs address reference
    private func calculateShoulderRotation(frame: PoseFrame, reference: PoseFrame) -> Double {
        guard let leftShoulder = frame.joints.first(where: { $0.jointName == .leftShoulder }),
              let rightShoulder = frame.joints.first(where: { $0.jointName == .rightShoulder }),
              let refLeftShoulder = reference.joints.first(where: { $0.jointName == .leftShoulder }),
              let refRightShoulder = reference.joints.first(where: { $0.jointName == .rightShoulder }) else {
            return 0
        }

        let shoulderCenter = SIMD3<Double>(
            (leftShoulder.position.x + rightShoulder.position.x) / 2,
            (leftShoulder.position.y + rightShoulder.position.y) / 2,
            (leftShoulder.position.z + rightShoulder.position.z) / 2
        )

        let refShoulderCenter = SIMD3<Double>(
            (refLeftShoulder.position.x + refRightShoulder.position.x) / 2,
            (refLeftShoulder.position.y + refRightShoulder.position.y) / 2,
            (refLeftShoulder.position.z + refRightShoulder.position.z) / 2
        )

        let dx = shoulderCenter.x - refShoulderCenter.x
        let dz = shoulderCenter.z - refShoulderCenter.z

        let rotation = atan2(dz, dx) * 180 / .pi
        return abs(rotation)
    }

    private func calculatePelvisRotationAtImpact(frame: PoseFrame, reference: PoseFrame) -> Double {
        calculateHipRotation(frame: frame, reference: reference)
    }

    private func calculateUpperBodyRotationAtImpact(frame: PoseFrame, reference: PoseFrame) -> Double {
        calculateShoulderRotation(frame: frame, reference: reference)
    }

    // MARK: - Plane Calculations

    /// Calculate swing plane angle in degrees from vertical
    private func calculateSwingPlaneAngle(topFrame: PoseFrame, impactFrame: PoseFrame) -> Double {
        guard let topWrist = topFrame.joints.first(where: { $0.jointName == .rightWrist }),
              let topHip = topFrame.joints.first(where: { $0.jointName == .root }),
              let impactWrist = impactFrame.joints.first(where: { $0.jointName == .rightWrist }),
              let impactHip = impactFrame.joints.first(where: { $0.jointName == .root }) else {
            return 45 // Default reasonable value
        }

        // Vector from hip to wrist at top
        let topVector = SIMD3<Double>(
            topWrist.position.x - topHip.position.x,
            topWrist.position.y - topHip.position.y,
            topWrist.position.z - topHip.position.z
        )

        // Angle from vertical (y-axis)
        let vertical: SIMD3<Double> = (0, 1, 0)
        let dot = topVector • vertical
        let mag = sqrt(topVector • topVector)
        let angle = acos(dot / max(mag, 0.001)) * 180 / .pi

        return angle
    }

    /// Calculate arm plane angle (shoulder-elbow-wrist alignment)
    private func calculateArmPlaneAngle(frame: PoseFrame) -> Double {
        guard let shoulder = frame.joints.first(where: { $0.jointName == .rightShoulder }),
              let elbow = frame.joints.first(where: { $0.jointName == .rightElbow }),
              let wrist = frame.joints.first(where: { $0.jointName == .rightWrist }) else {
            return 45
        }

        let upperArm = SIMD3<Double>(
            elbow.position.x - shoulder.position.x,
            elbow.position.y - shoulder.position.y,
            elbow.position.z - shoulder.position.z
        )

        let forearm = SIMD3<Double>(
            wrist.position.x - elbow.position.x,
            wrist.position.y - elbow.position.y,
            wrist.position.z - elbow.position.z
        )

        let vertical: SIMD3<Double> = (0, 1, 0)
        let forearmDot = forearm • vertical
        let forearmMag = sqrt(forearm • forearm)
        let angle = acos(forearmDot / max(forearmMag, 0.001)) * 180 / .pi

        return angle
    }

    // MARK: - Weight Transfer

    /// Calculate weight distribution at address (percentage on lead/left foot)
    private func calculateWeightDistribution(frame: PoseFrame) -> Double {
        guard let leftAnkle = frame.joints.first(where: { $0.jointName == .leftAnkle }),
              let rightAnkle = frame.joints.first(where: { $0.jointName == .rightAnkle }),
              let hip = frame.joints.first(where: { $0.jointName == .root }) else {
            return 50
        }

        // Weight is distributed based on horizontal distance from hip center to each ankle
        let leftDist = abs(hip.position.x - leftAnkle.position.x)
        let rightDist = abs(hip.position.x - rightAnkle.position.x)
        let total = leftDist + rightDist

        guard total > 0 else { return 50 }

        // Closer to left ankle = more weight on left foot
        let leftWeight = (rightDist / total) * 100
        return leftWeight
    }

    /// Calculate peak weight transfer to lead foot during downswing
    private func calculateWeightTransfer(frame: PoseFrame) -> Double {
        return calculateWeightDistribution(frame: frame)
    }

    // MARK: - Position Metrics

    private func calculateKneeFlex(frame: PoseFrame) -> Double {
        guard let hip = frame.joints.first(where: { $0.jointName == .leftHip }),
              let knee = frame.joints.first(where: { $0.jointName == .leftKnee }),
              let ankle = frame.joints.first(where: { $0.jointName == .leftAnkle }) else {
            return 0
        }

        // Calculate angle at knee using law of cosines
        let thigh = SIMD3<Double>(
            knee.position.x - hip.position.x,
            knee.position.y - hip.position.y,
            knee.position.z - hip.position.z
        )

        let shin = SIMD3<Double>(
            ankle.position.x - knee.position.x,
            ankle.position.y - knee.position.y,
            ankle.position.z - knee.position.z
        )

        let dot = thigh • shin
        let thighMag = sqrt(thigh • thigh)
        let shinMag = sqrt(shin • shin)

        let cosAngle = dot / max(thighMag * shinMag, 0.001)
        let angle = acos(min(max(cosAngle, -1), 1)) * 180 / .pi

        // 180 = straight leg, so flex = 180 - angle
        return 180 - angle
    }

    private func calculateSpineAngle(frame: PoseFrame) -> Double {
        guard let neck = frame.joints.first(where: { $0.jointName == .neck }),
              let hip = frame.joints.first(where: { $0.jointName == .root }) else {
            return 0
        }

        // Spine vector (from hip to neck)
        let spine = SIMD3<Double>(
            neck.position.x - hip.position.x,
            neck.position.y - hip.position.y,
            neck.position.z - hip.position.z
        )

        // Angle from vertical
        let vertical: SIMD3<Double> = (0, 1, 0)
        let dot = spine • vertical
        let mag = sqrt(spine • spine)

        let angle = acos(dot / max(mag, 0.001)) * 180 / .pi

        return angle
    }

    private func calculateHeadStability(poseFrames: [PoseFrame]) -> Double {
        guard poseFrames.count > 5 else { return 100 }

        var headPositions: [SIMD3<Double>] = []
        for frame in poseFrames {
            if let head = frame.joints.first(where: { $0.jointName == .head }) {
                headPositions.append(head.position)
            }
        }

        guard headPositions.count > 2 else { return 100 }

        // Calculate variance in x and z positions (lateral movement)
        let xValues = headPositions.map(\.x)
        let zValues = headPositions.map(\.z)

        let xVariance = calculateVariance(xValues)
        let zVariance = calculateVariance(zValues)
        let totalVariance = xVariance + zVariance

        // Map variance to 0-100 score (lower variance = higher score)
        // Variance of 0.01 (1cm) = 100, variance of 0.1 (10cm) = 0
        let score = max(0, min(100, 100 - (totalVariance * 500)))
        return score
    }

    private func calculateVariance(_ values: [Double]) -> Double {
        guard values.count > 1 else { return 0 }
        let mean = values.reduce(0, +) / Double(values.count)
        let squaredDiffs = values.map { ($0 - mean) * ($0 - mean) }
        return squaredDiffs.reduce(0, +) / Double(values.count)
    }

    private func calculateWristHinge(frame: PoseFrame) -> Double {
        guard let elbow = frame.joints.first(where: { $0.jointName == .rightElbow }),
              let wrist = frame.joints.first(where: { $0.jointName == .rightWrist }),
              let shoulder = frame.joints.first(where: { $0.jointName == .rightShoulder }) else {
            return 90
        }

        // Upper arm vector
        let upperArm = SIMD3<Double>(
            elbow.position.x - shoulder.position.x,
            elbow.position.y - shoulder.position.y,
            elbow.position.z - shoulder.position.z
        )

        // Forearm vector
        let forearm = SIMD3<Double>(
            wrist.position.x - elbow.position.x,
            wrist.position.y - elbow.position.y,
            wrist.position.z - elbow.position.z
        )

        let dot = upperArm • forearm
        let upperMag = sqrt(upperArm • upperArm)
        let forearmMag = sqrt(forearm • forearm)

        let cosAngle = dot / max(upperMag * forearmMag, 0.001)
        let angle = acos(min(max(cosAngle, -1), 1)) * 180 / .pi

        return angle
    }

    // MARK: - Impact Metrics

    private func calculateHandHeightAtImpact(frame: PoseFrame) -> Double {
        guard let wrist = frame.joints.first(where: { $0.jointName == .rightWrist }),
              let shoulder = frame.joints.first(where: { $0.jointName == .rightShoulder }) else {
            return 0
        }

        // Relative height of hands vs shoulders
        let relativeHeight = wrist.position.y - shoulder.position.y
        // Positive = hands above shoulders, negative = hands below
        return relativeHeight * 100 // Scale to percentage
    }

    private func calculateShaftLean(frame: PoseFrame) -> Double {
        guard let wrist = frame.joints.first(where: { $0.jointName == .rightWrist }),
              let shoulder = frame.joints.first(where: { $0.jointName == .rightShoulder }) else {
            return 0
        }

        // Shaft lean: how far forward/back the hands are relative to shoulders
        let forwardLean = shoulder.position.z - wrist.position.z
        return forwardLean * 100 // Scale to degrees-ish
    }

    // MARK: - Speed Estimation

    /// Estimate club head speed from wrist velocity near impact
    private func estimateClubHeadSpeed(topFrame: PoseFrame, impactFrame: PoseFrame) -> Double {
        let distance = calculateWristTravelDistance(topFrame: topFrame, impactFrame: impactFrame)
        let time = impactFrame.timestamp - topFrame.timestamp

        guard time > 0 else { return 0 }

        // Wrist speed in m/s
        let wristSpeedMS = distance / time

        // Club head speed is roughly 1.4-1.6x wrist speed at impact for a driver
        // This is a biomechanics approximation
        let clubSpeedMS = wristSpeedMS * 1.5

        // Convert to mph (1 m/s = 2.237 mph)
        let clubSpeedMPH = clubSpeedMS * 2.237

        // Clamp to reasonable range
        return max(40, min(140, clubSpeedMPH))
    }

    private func calculateWristTravelDistance(topFrame: PoseFrame, impactFrame: PoseFrame) -> Double {
        guard let topWrist = topFrame.joints.first(where: { $0.jointName == .rightWrist }),
              let impactWrist = impactFrame.joints.first(where: { $0.jointName == .rightWrist }) else {
            return 0
        }

        let dx = impactWrist.position.x - topWrist.position.x
        let dy = impactWrist.position.y - topWrist.position.y
        let dz = impactWrist.position.z - topWrist.position.z

        return sqrt(dx*dx + dy*dy + dz*dz)
    }

    // MARK: - Quality Assessment

    private func determineQuality(poseFrames: [PoseFrame], lowConfidenceFrames: [Int]) -> AnalysisQuality {
        let totalFrames = poseFrames.count
        let lowConfidenceRatio = Double(lowConfidenceFrames.count) / Double(totalFrames)

        if lowConfidenceRatio < 0.1 && totalFrames > 60 {
            return .excellent
        } else if lowConfidenceRatio < 0.2 && totalFrames > 40 {
            return .good
        } else if lowConfidenceRatio < 0.35 {
            return .fair
        } else {
            return .poor
        }
    }
}

// MARK: - Errors

enum PoseError: Error, LocalizedError {
    case noVideoTrack
    case noFramesExtracted
    case noPoseDetected
    case insufficientFrames
    case analysisTimeout

    var errorDescription: String? {
        switch self {
        case .noVideoTrack: return "No video track found in file"
        case .noFramesExtracted: return "Could not extract frames from video"
        case .noPoseDetected: return "No pose detected in video. Make sure you are visible in frame."
        case .insufficientFrames: return "Video too short for full analysis"
        case .analysisTimeout: return "Analysis timed out"
        }
    }
}
