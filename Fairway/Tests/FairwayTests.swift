import XCTest
@testable import Fairway

final class FairwayTests: XCTestCase {

    // MARK: - Coaching Engine Tests

    func testCoachingEngineReturnsOneInsight() {
        let engine = CoachingEngine()

        // Valid metrics
        let metrics = SwingMetrics(
            backswingDuration: 0.85,
            downswingDuration: 0.42,
            tempoRatio: 2.02,
            peakHipRotationDegrees: 42,
            peakShoulderRotationDegrees: 90,
            xFactorStretchDegrees: 48,
            leftArmPlaneDegrees: 18,
            clubHeadSpeedMph: 108,
            estimatedBallSpeedMph: 130,
            estimatedDistanceYards: 235,
            weightTransferPercent: 48,
            leftKneeFlexDegrees: 25,
            headStillnessScore: 0.82,
            consistencyScore: nil
        )

        let insights = engine.generateInsights(metrics: metrics, club: "Driver")

        XCTAssertEqual(insights.count, 1, "Must return exactly 1 insight")
        XCTAssertFalse(insights[0].title.isEmpty)
        XCTAssertFalse(insights[0].body.isEmpty)
    }

    func testCoachingEngineDetectsSlowTempo() {
        let engine = CoachingEngine()

        // Tempo ratio 3.0 — way too slow (tour avg 1.3)
        let metrics = SwingMetrics(
            backswingDuration: 1.2,
            downswingDuration: 0.4,
            tempoRatio: 3.0,
            peakHipRotationDegrees: 42,
            peakShoulderRotationDegrees: 90,
            xFactorStretchDegrees: 48,
            leftArmPlaneDegrees: 18,
            clubHeadSpeedMph: 108,
            estimatedBallSpeedMph: 130,
            estimatedDistanceYards: 235,
            weightTransferPercent: 48,
            leftKneeFlexDegrees: 25,
            headStillnessScore: 0.82,
            consistencyScore: nil
        )

        let insights = engine.generateInsights(metrics: metrics, club: "Driver")
        let hasTempoInsight = insights.contains { $0.category == .tempo }

        XCTAssertTrue(hasTempoInsight, "Should detect slow tempo")
    }

    func testCoachingEngineDetectsFastTempo() {
        let engine = CoachingEngine()

        // Tempo ratio 0.8 — too fast
        let metrics = SwingMetrics(
            backswingDuration: 0.4,
            downswingDuration: 0.5,
            tempoRatio: 0.8,
            peakHipRotationDegrees: 42,
            peakShoulderRotationDegrees: 90,
            xFactorStretchDegrees: 48,
            leftArmPlaneDegrees: 18,
            clubHeadSpeedMph: 108,
            estimatedBallSpeedMph: 130,
            estimatedDistanceYards: 235,
            weightTransferPercent: 48,
            leftKneeFlexDegrees: 25,
            headStillnessScore: 0.82,
            consistencyScore: nil
        )

        let insights = engine.generateInsights(metrics: metrics, club: "Driver")
        let hasTempoInsight = insights.contains { $0.category == .tempo }

        XCTAssertTrue(hasTempoInsight, "Should detect fast tempo")
    }

    func testCoachingEngineDetectsXFactorStretch() {
        let engine = CoachingEngine()

        // X-factor stretch 35° — below the 40-48° optimal range
        let metrics = SwingMetrics(
            backswingDuration: 0.85,
            downswingDuration: 0.42,
            tempoRatio: 2.02,
            peakHipRotationDegrees: 42,
            peakShoulderRotationDegrees: 77, // shoulder - hip = 35
            xFactorStretchDegrees: 35,
            leftArmPlaneDegrees: 18,
            clubHeadSpeedMph: 108,
            estimatedBallSpeedMph: 130,
            estimatedDistanceYards: 235,
            weightTransferPercent: 48,
            leftKneeFlexDegrees: 25,
            headStillnessScore: 0.82,
            consistencyScore: nil
        )

        let insights = engine.generateInsights(metrics: metrics, club: "Driver")
        let hasXFactor = insights.contains { $0.category == .xFactor }

        XCTAssertTrue(hasXFactor, "Should detect weak X-factor stretch")
    }

    func testCoachingEngineDetectsWeightTransfer() {
        let engine = CoachingEngine()

        // Weight transfer 30% — well below 52-56% optimal
        let metrics = SwingMetrics(
            backswingDuration: 0.85,
            downswingDuration: 0.42,
            tempoRatio: 2.02,
            peakHipRotationDegrees: 42,
            peakShoulderRotationDegrees: 90,
            xFactorStretchDegrees: 48,
            leftArmPlaneDegrees: 18,
            clubHeadSpeedMph: 108,
            estimatedBallSpeedMph: 130,
            estimatedDistanceYards: 235,
            weightTransferPercent: 30,
            leftKneeFlexDegrees: 25,
            headStillnessScore: 0.82,
            consistencyScore: nil
        )

        let insights = engine.generateInsights(metrics: metrics, club: "Driver")
        let hasWeight = insights.contains { $0.category == .weightTransfer }

        XCTAssertTrue(hasWeight, "Should detect poor weight transfer")
    }

    func testCoachingEngineDetectsFlatSwingPlane() {
        let engine = CoachingEngine()

        // Left arm plane 8° — too flat (optimal 12-22°)
        let metrics = SwingMetrics(
            backswingDuration: 0.85,
            downswingDuration: 0.42,
            tempoRatio: 2.02,
            peakHipRotationDegrees: 42,
            peakShoulderRotationDegrees: 90,
            xFactorStretchDegrees: 48,
            leftArmPlaneDegrees: 8,
            clubHeadSpeedMph: 108,
            estimatedBallSpeedMph: 130,
            estimatedDistanceYards: 235,
            weightTransferPercent: 54,
            leftKneeFlexDegrees: 25,
            headStillnessScore: 0.82,
            consistencyScore: nil
        )

        let insights = engine.generateInsights(metrics: metrics, club: "Driver")
        let hasPlane = insights.contains { $0.category == .swingPlane }

        XCTAssertTrue(hasPlane, "Should detect flat swing plane")
    }

    func testCoachingEngineDetectsSteepSwingPlane() {
        let engine = CoachingEngine()

        // Left arm plane 32° — too steep (optimal 12-22°)
        let metrics = SwingMetrics(
            backswingDuration: 0.85,
            downswingDuration: 0.42,
            tempoRatio: 2.02,
            peakHipRotationDegrees: 42,
            peakShoulderRotationDegrees: 90,
            xFactorStretchDegrees: 48,
            leftArmPlaneDegrees: 32,
            clubHeadSpeedMph: 108,
            estimatedBallSpeedMph: 130,
            estimatedDistanceYards: 235,
            weightTransferPercent: 54,
            leftKneeFlexDegrees: 25,
            headStillnessScore: 0.82,
            consistencyScore: nil
        )

        let insights = engine.generateInsights(metrics: metrics, club: "Driver")
        let hasPlane = insights.contains { $0.category == .swingPlane }

        XCTAssertTrue(hasPlane, "Should detect steep swing plane")
    }

    func testCoachingEngineDetectsHipOverRotation() {
        let engine = CoachingEngine()

        // Hip rotation 62° — above the 40-55° optimal range
        let metrics = SwingMetrics(
            backswingDuration: 0.85,
            downswingDuration: 0.42,
            tempoRatio: 2.02,
            peakHipRotationDegrees: 62,
            peakShoulderRotationDegrees: 90,
            xFactorStretchDegrees: 48,
            leftArmPlaneDegrees: 18,
            clubHeadSpeedMph: 108,
            estimatedBallSpeedMph: 130,
            estimatedDistanceYards: 235,
            weightTransferPercent: 54,
            leftKneeFlexDegrees: 25,
            headStillnessScore: 0.82,
            consistencyScore: nil
        )

        let insights = engine.generateInsights(metrics: metrics, club: "Driver")
        let hasHip = insights.contains { $0.category == .hipRotation }

        XCTAssertTrue(hasHip, "Should detect hip over-rotation")
    }

    func testCoachingEngineAllMetricsNil() {
        let engine = CoachingEngine()

        // All nil — should return graceful unknown
        let metrics = SwingMetrics(
            backswingDuration: nil,
            downswingDuration: nil,
            tempoRatio: nil,
            peakHipRotationDegrees: nil,
            peakShoulderRotationDegrees: nil,
            xFactorStretchDegrees: nil,
            leftArmPlaneDegrees: nil,
            clubHeadSpeedMph: nil,
            estimatedBallSpeedMph: nil,
            estimatedDistanceYards: nil,
            weightTransferPercent: nil,
            leftKneeFlexDegrees: nil,
            headStillnessScore: nil,
            consistencyScore: nil
        )

        let insights = engine.generateInsights(metrics: metrics, club: "Driver")

        XCTAssertEqual(insights.count, 1, "Should return 1 graceful insight")
        XCTAssertEqual(insights[0].severity, .info)
    }

    // MARK: - Metrics Tests

    func testMetricsCalculatorValidInput() {
        let calc = MetricsCalculator()
        let poses: [PoseDetectionService.PoseFrame] = [
            PoseDetectionService.PoseFrame(
                timestamp: 0.0,
                joints: [
                    .rightShoulder: CGPoint(x: 0.5, y: 0.3),
                    .leftShoulder: CGPoint(x: 0.5, y: 0.3),
                    .rightHip: CGPoint(x: 0.5, y: 0.55),
                    .leftHip: CGPoint(x: 0.5, y: 0.55),
                    .rightKnee: CGPoint(x: 0.5, y: 0.75),
                    .leftKnee: CGPoint(x: 0.5, y: 0.75),
                ],
                confidence: 0.95
            )
        ]

        let metrics = calc.calculateMetrics(from: poses)

        XCTAssertNotNil(metrics, "Should return valid metrics object")
    }

    // MARK: - Model Tests

    func testClubTypeCount() {
        XCTAssertEqual(ClubType.allCases.count, 13, "Should have 13 club types")
    }

    func testSessionTypeCount() {
        XCTAssertEqual(SessionType.allCases.count, 4, "Should have 4 session types")
    }

    func testInsightSeverityCount() {
        XCTAssertEqual(InsightSeverity.allCases.count, 4, "Should have 4 severity levels")
    }

    func testInsightCategoryCount() {
        XCTAssertEqual(InsightCategory.allCases.count, 10, "Should have 10 insight categories")
    }

    // MARK: - Camera Service Availability

    func testCameraServiceCreation() {
        let service = CameraService()
        XCTAssertNotNil(service, "CameraService should be instantiable")
        XCTAssertFalse(service.isRecording, "Should not be recording initially")
    }

    // MARK: - Drill Library Tests

    func testDrillLibraryHas50Drills() {
        let drills = DrillLibrary.coreDrills
        XCTAssertEqual(drills.count, 50, "Should have exactly 50 drills")
    }

    func testDrillCategoriesCoverAllAreas() {
        let drills = DrillLibrary.coreDrills
        let categories = Set(drills.map { $0.category })

        XCTAssertTrue(categories.contains(.tempo), "Missing tempo drills")
        XCTAssertTrue(categories.contains(.weightTransfer), "Missing weight transfer drills")
        XCTAssertTrue(categories.contains(.hipRotation), "Missing hip rotation drills")
        XCTAssertTrue(categories.contains(.swingPlane), "Missing swing plane drills")
        XCTAssertTrue(categories.contains(.xFactor), "Missing X-factor drills")
        XCTAssertTrue(categories.contains(.followThrough), "Missing follow-through drills")
        XCTAssertTrue(categories.contains(.setup), "Missing setup drills")
    }

    func testEachDrillHasRequiredFields() {
        let drills = DrillLibrary.coreDrills

        for drill in drills {
            XCTAssertFalse(drill.name.isEmpty, "Drill missing name: \(drill.name)")
            XCTAssertFalse(drill.description.isEmpty, "Drill missing description: \(drill.name)")
            XCTAssertFalse(drill.instructions.isEmpty, "Drill missing instructions: \(drill.name)")
            XCTAssertFalse(drill.whyItMatters.isEmpty, "Drill missing why it matters: \(drill.name)")
            XCTAssertFalse(drill.whatToFeel.isEmpty, "Drill missing what to feel: \(drill.name)")
        }
    }

    func testDrillDifficultyLevels() {
        let drills = DrillLibrary.coreDrills
        let validLevels: Set<DrillDifficulty> = [.beginner, .intermediate, .advanced]

        for drill in drills {
            XCTAssertTrue(validLevels.contains(drill.difficulty), "Invalid difficulty for: \(drill.name)")
        }
    }
}
