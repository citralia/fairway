import Foundation

// MARK: - Coaching Engine

/// Rule-based coaching insight generator.
/// Uses a fixed decision tree of golf biomechanics rules.
/// No AI, no hallucinations — only insights backed by established golf science.
final class CoachingEngine {

    // MARK: - Tour Averages (Male Recreational Baseline)

    struct TourBenchmarks {
        static let tempoRatioMin: Double = 1.2
        static let tempoRatioMax: Double = 1.4
        static let tempoRatioTour: Double = 1.3

        static let hipRotationTopMin: Double = 40   // degrees
        static let hipRotationTopTour: Double = 47
        static let shoulderRotationTopMin: Double = 85
        static let shoulderRotationTopTour: Double = 94

        static let xFactorMin: Double = 30
        static let xFactorOptimal: Double = 40
        static let xFactorTour: Double = 38

        static let swingPlaneMin: Double = 40
        static let swingPlaneMax: Double = 55
        static let swingPlaneTour: Double = 48

        static let weightTransferLeadFoot: Double = 55  // % on lead foot at impact

        static let clubHeadSpeedDriverMin: Double = 95
        static let clubHeadSpeedDriverTour: Double = 113

        static let wristHingeTopMin: Double = 80
        static let wristHingeTopOptimal: Double = 95
    }

    // MARK: - Club Reference Speeds

    static let clubSpeeds: [String: (min: Double, avg: Double)] = [
        "Driver": (min: 95, avg: 113),
        "3-Wood": (min: 88, avg: 105),
        "5-Iron": (min: 80, avg: 95),
        "7-Iron": (min: 75, avg: 90),
        "9-Iron": (min: 68, avg: 83),
        "Pitching Wedge": (min: 65, avg: 78)
    ]

    // MARK: - Generate Single Insight

    /// Returns the single most impactful coaching insight for this swing.
    /// Prioritised by stroke cost to the average recreational golfer.
    func generateInsight(metrics: SwingMetrics, club: String) -> CoachingInsight {
        let candidates = buildCandidates(metrics: metrics, club: club)

        // Sort by priority (lower number = higher priority)
        let sorted = candidates.sorted { $0.priority < $1.priority }

        // Return the highest priority issue (that meets severity threshold)
        if let top = sorted.first, top.severity >= .medium {
            return top
        }

        // Default: positive reinforcement if no major issues found
        return buildPositiveInsight(metrics: metrics, club: club)
    }

    // MARK: - Build Candidate List

    private func buildCandidates(metrics: SwingMetrics, club: String) -> [CoachingInsight] {
        var candidates: [CoachingInsight] = []

        candidates.append(contentsOf: checkTempo(metrics: metrics))
        candidates.append(contentsOf: checkHipRotation(metrics: metrics))
        candidates.append(contentsOf: checkXFactor(metrics: metrics))
        candidates.append(contentsOf: checkWeightTransfer(metrics: metrics))
        candidates.append(contentsOf: checkSwingPlane(metrics: metrics))
        candidates.append(contentsOf: checkClubSpeed(metrics: metrics, club: club))
        candidates.append(contentsOf: checkWristHinge(metrics: metrics))
        candidates.append(contentsOf: checkKneeFlex(metrics: metrics))
        candidates.append(contentsOf: checkSpineAngle(metrics: metrics))
        candidates.append(contentsOf: checkHeadStability(metrics: metrics))

        return candidates
    }

    // MARK: - Individual Rule Checks

    private func checkTempo(metrics: SwingMetrics) -> [CoachingInsight] {
        var insights: [CoachingInsight] = []

        if metrics.tempoRatio < 1.0 {
            insights.append(CoachingInsight(
                priority: 1,
                severity: .high,
                finding: "Your tempo is rushed — \(String(format: "%.2f", metrics.tempoRatio)):1 ratio. Tour average is 1.3:1.",
                rootCause: "A ratio under 1.0 means you're rushing the transition. This sacrifices power and accuracy.",
                drillName: "The 1-2-3 Count",
                drillInstruction: "On the takeaway, count 'one.' At the top of the backswing, count 'two.' Through impact, count 'three.' Keep the ratio close to 1:1 for backswing:downswing.",
                successMetric: "Tempo ratio between 1.2:1 and 1.4:1"
            ))
        } else if metrics.tempoRatio < TourBenchmarks.tempoRatioMin {
            insights.append(CoachingInsight(
                priority: 3,
                severity: .medium,
                finding: "Your tempo is slightly fast at \(String(format: "%.2f", metrics.tempoRatio)):1. Tour average is 1.3:1.",
                rootCause: "Fast tempo typically means an aggressive transition that costs consistency.",
                drillName: "The Stop Drill",
                drillInstruction: "Take your normal backswing but pause for one second at the top before starting down. This trains a smoother transition without rushing.",
                successMetric: "Tempo ratio between 1.2:1 and 1.4:1"
            ))
        } else if metrics.tempoRatio > TourBenchmarks.tempoRatioMax {
            insights.append(CoachingInsight(
                priority: 4,
                severity: .low,
                finding: "Your tempo is slow at \(String(format: "%.2f", metrics.tempoRatio)):1. Tour average is 1.3:1.",
                rootCause: "Very slow tempo can indicate a loss of sequencing and power.",
                drillName: "The 80% Swing",
                drillInstruction: "Swing at 80% speed with focus on a smooth transition. You're looking for rhythm, not power.",
                successMetric: "Tempo ratio between 1.2:1 and 1.4:1"
            ))
        }

        return insights
    }

    private func checkHipRotation(metrics: SwingMetrics) -> [CoachingInsight] {
        var insights: [CoachingInsight] = []

        if metrics.hipRotationTop < 30 {
            insights.append(CoachingInsight(
                priority: 2,
                severity: .high,
                finding: "Hip rotation of \(String(format: "%.0f", metrics.hipRotationTop))° — tour average is 47°. This is significantly limiting your power.",
                rootCause: "Limited hip rotation means less X-factor stretch, which is the main source of club head speed.",
                drillName: "Hip Turn to the Wall",
                drillInstruction: "Stand with your back 6 inches from a wall. Turn your right hip toward the wall without letting it actually touch. Feel a stretch in your left hip flexor. Hold for 2 seconds. 10 reps, 3 times per week.",
                successMetric: "Hip rotation at top of backswing reaching 45°+"
            ))
        } else if metrics.hipRotationTop < TourBenchmarks.hipRotationTopMin {
            insights.append(CoachingInsight(
                priority: 5,
                severity: .medium,
                finding: "Hip rotation of \(String(format: "%.0f", metrics.hipRotationTop))° — minimum for power is 40°. Tour average is 47°.",
                rootCause: "Below-average hip rotation costs distance.",
                drillName: "Hip Turn with Alignment Stick",
                drillInstruction: "Place an alignment stick across your hips. At the top of your backswing, the stick should point at 2 o'clock for a right-handed golfer. Practice until it does.",
                successMetric: "Hip rotation reaching 45°+"
            ))
        }

        return insights
    }

    private func checkXFactor(metrics: SwingMetrics) -> [CoachingInsight] {
        var insights: [CoachingInsight] = []

        if metrics.xFactor < 20 {
            insights.append(CoachingInsight(
                priority: 2,
                severity: .high,
                finding: "X-factor of \(String(format: "%.0f", metrics.xFactor))° — tour average is 38°. This is a major power leak.",
                rootCause: "Low X-factor means your upper and lower body are rotating together, costing significant distance.",
                drillName: "The X-Factor Stretch",
                drillInstruction: "Address the ball normally. Without moving your hips, turn your shoulders as far as you can. Feel the stretch in your right hip flexor. This is your X-factor. Practice holding it for 3 seconds.",
                successMetric: "X-factor reaching 30°+"
            ))
        } else if metrics.xFactor < TourBenchmarks.xFactorMin {
            insights.append(CoachingInsight(
                priority: 6,
                severity: .medium,
                finding: "X-factor of \(String(format: "%.0f", metrics.xFactor))° — tour average is 38°. Room to add power here.",
                rootCause: "Below-average X-factor stretch limits club head speed potential.",
                drillName: "Right Hip Flexor Stretch",
                drillInstruction: "Standing, cross your right foot behind your left. Push your right hip forward until you feel a stretch. Hold 30 seconds. Do this daily.",
                successMetric: "X-factor reaching 30°+"
            ))
        }

        return insights
    }

    private func checkWeightTransfer(metrics: SwingMetrics) -> [CoachingInsight] {
        var insights: [CoachingInsight] = []

        if metrics.weightTransferImpact < 50 {
            insights.append(CoachingInsight(
                priority: 3,
                severity: .high,
                finding: "At impact, only \(String(format: "%.0f", metrics.weightTransferImpact))% of your weight is on your lead foot. Target is 55%+.",
                rootCause: "Weight staying on your trail foot means the large muscles of your lead leg aren't engaged at impact.",
                drillName: "The Step Drill",
                drillInstruction: "Address the ball. Take a small step forward with your trail foot before starting your swing. This forces weight transfer onto the lead foot.",
                successMetric: "55%+ weight on lead foot at impact"
            ))
        } else if metrics.weightTransferImpact < TourBenchmarks.weightTransferLeadFoot {
            insights.append(CoachingInsight(
                priority: 7,
                severity: .low,
                finding: "Weight transfer could be stronger — \(String(format: "%.0f", metrics.weightTransferImpact))% at impact. Target is 55%+.",
                rootCause: "Slight weight transfer inefficiency.",
                drillName: "Weight Shift Drill",
                drillInstruction: "At address, place 70% of your weight on your lead foot. Swing through feeling the weight shift further to the lead side through impact.",
                successMetric: "55%+ weight on lead foot at impact"
            ))
        }

        return insights
    }

    private func checkSwingPlane(metrics: SwingMetrics) -> [CoachingInsight] {
        var insights: [CoachingInsight] = []

        if metrics.swingPlaneAngle < TourBenchmarks.swingPlaneMin {
            insights.append(CoachingInsight(
                priority: 4,
                severity: .medium,
                finding: "Swing plane of \(String(format: "%.0f", metrics.swingPlaneAngle))° — too flat. Tour average is 48°.",
                rootCause: "A flat swing plane typically causes fat shots (hitting the ground first) and a slice.",
                drillName: "Plane Towel Drill",
                drillInstruction: "Place a towel over your shoulders. The towel should point at the ball at the top of your backswing. If it points inside the target line, your plane is too flat.",
                successMetric: "Swing plane between 40° and 55°"
            ))
        } else if metrics.swingPlaneAngle > TourBenchmarks.swingPlaneMax {
            insights.append(CoachingInsight(
                priority: 4,
                severity: .medium,
                finding: "Swing plane of \(String(format: "%.0f", metrics.swingPlaneAngle))° — too steep. Tour average is 48°.",
                rootCause: "A steep swing plane typically causes thin shots and hooks.",
                drillName: "The Iron Down Drill",
                drillInstruction: "Place a headcover 3 inches behind the ball. Practice swinging through without touching it. This trains a shallower bottom of the arc.",
                successMetric: "Swing plane between 40° and 55°"
            ))
        }

        return insights
    }

    private func checkClubSpeed(metrics: SwingMetrics, club: String) -> [CoachingInsight] {
        guard let clubRef = Self.clubSpeeds[club] else { return [] }
        var insights: [CoachingInsight] = []

        if metrics.clubHeadSpeed < clubRef.min {
            insights.append(CoachingInsight(
                priority: 5,
                severity: .medium,
                finding: "\(club) speed of \(String(format: "%.0f", metrics.clubHeadSpeed)) mph is \(String(format: "%.0f", clubRef.min - metrics.clubHeadSpeed)) mph below average for your club.",
                rootCause: "Lower club head speed costs significant distance.",
                drillName: "Overspeed Training",
                drillInstruction: "3 times per week, take 5 swings with a lighter club (or driver without a headcover) swinging as fast as possible. Then immediately take 5 swings with your \(club). This builds speed safely.",
                successMetric: "\(club) speed reaching \(String(format: "%.0f", clubRef.avg)) mph"
            ))
        }

        return insights
    }

    private func checkWristHinge(metrics: SwingMetrics) -> [CoachingInsight] {
        var insights: [CoachingInsight] = []

        if metrics.wristHingeTop < TourBenchmarks.wristHingeTopMin {
            insights.append(CoachingInsight(
                priority: 8,
                severity: .low,
                finding: "Wrist hinge at top of backswing is \(String(format: "%.0f", metrics.wristHingeTop))°. Minimum for power is 80°.",
                rootCause: "Insufficient wrist hinge means you're using your arms too much instead of the large muscles.",
                drillName: "Wrist Hinge Drill",
                drillInstruction: "Take your backswing and pause at the top. Your right wrist should be flat (90°) relative to your forearm. If it's cupped, you have more hinge available.",
                successMetric: "Wrist hinge at top of 80°+"
            ))
        }

        return insights
    }

    private func checkKneeFlex(metrics: SwingMetrics) -> [CoachingInsight] {
        var insights: [CoachingInsight] = []

        if metrics.kneeFlexAddress < 20 {
            insights.append(CoachingInsight(
                priority: 9,
                severity: .low,
                finding: "Knee flex of \(String(format: "%.0f", metrics.kneeFlexAddress))° is very straight. Tour average is 30-35°.",
                rootCause: "Standing too tall reduces stability and power transfer.",
                drillName: "Athletic Setup Drill",
                drillInstruction: "Address the ball as normal. Now bend your knees until your thighs are roughly parallel to the ground. Your weight should feel centered over the balls of your feet.",
                successMetric: "Knee flex between 25° and 40°"
            ))
        }

        return insights
    }

    private func checkSpineAngle(metrics: SwingMetrics) -> [CoachingInsight] {
        var insights: [CoachingInsight] = []

        if metrics.spineAngleAddress < 35 {
            insights.append(CoachingInsight(
                priority: 9,
                severity: .low,
                finding: "Spine angle of \(String(format: "%.0f", metrics.spineAngleAddress))° — too upright. Ideal is 35-50°.",
                rootCause: "Standing too tall limits hip turn and can cause a steep swing.",
                drillName: "Chest Over Knees",
                drillInstruction: "Setup with your chest directly over your knees. You should feel a slight stretch in your hamstrings. This is your ideal spine angle.",
                successMetric: "Spine angle between 35° and 50°"
            ))
        } else if metrics.spineAngleAddress > 55 {
            insights.append(CoachingInsight(
                priority: 9,
                severity: .low,
                finding: "Spine angle of \(String(format: "%.0f", metrics.spineAngleAddress))° — bent over too much. Ideal is 35-50°.",
                rootCause: "Too much spine angle can restrict hip turn and cause back strain.",
                drillName: "Chin Up Drill",
                drillInstruction: "Setup normally. Raise your chin slightly — this naturally straightens your spine to the correct angle.",
                successMetric: "Spine angle between 35° and 50°"
            ))
        }

        return insights
    }

    private func checkHeadStability(metrics: SwingMetrics) -> [CoachingInsight] {
        var insights: [CoachingInsight] = []

        if metrics.headStabilityScore < 70 {
            insights.append(CoachingInsight(
                priority: 8,
                severity: .low,
                finding: "Head moved significantly during the swing. Stability score: \(String(format: "%.0f", metrics.headStabilityScore))/100.",
                rootCause: "Head movement at impact typically costs accuracy and power.",
                drillName: "Chin to Chest Drill",
                drillInstruction: "Place your chin on your chest at address. Maintain this chin-to-chest relationship throughout the entire swing. Your head will stay stable.",
                successMetric: "Head stability score 85+"
            ))
        }

        return insights
    }

    // MARK: - Positive Insight

    private func buildPositiveInsight(metrics: SwingMetrics, club: String) -> CoachingInsight {
        // Find the best metric to praise
        var praise = "Your swing looks solid."
        var metric = ""

        if metrics.tempoRatio >= TourBenchmarks.tempoRatioMin && metrics.tempoRatio <= TourBenchmarks.tempoRatioMax {
            praise = "Your tempo is in the optimal range."
            metric = "Tempo ratio: \(String(format: "%.2f", metrics.tempoRatio)):1 (tour avg: 1.3:1)"
        } else if metrics.hipRotationTop >= TourBenchmarks.hipRotationTopMin {
            praise = "Your hip rotation is strong."
            metric = "Hip rotation: \(String(format: "%.0f", metrics.hipRotationTop))° (tour avg: 47°)"
        } else if metrics.clubHeadSpeed >= (Self.clubSpeeds[club]?.min ?? 90) {
            praise = "Your club head speed is good for a \(club)."
            metric = "\(club) speed: \(String(format: "%.0f", metrics.clubHeadSpeed)) mph"
        }

        return CoachingInsight(
            priority: 99,
            severity: .none,
            finding: praise,
            rootCause: metric,
            drillName: nil,
            drillInstruction: nil,
            successMetric: nil
        )
    }
}

// MARK: - Coaching Insight Model

struct CoachingInsight: Identifiable {
    let id = UUID()
    let priority: Int          // 1 = highest priority
    let severity: Severity
    let finding: String        // What was found
    let rootCause: String      // Why it matters
    let drillName: String?     // Named drill
    let drillInstruction: String?
    let successMetric: String?

    enum Severity {
        case high, medium, low, none

        var label: String {
            switch self {
            case .high: return "High Priority"
            case .medium: return "Medium Priority"
            case .low: return "Low Priority"
            case .none: return "Good"
            }
        }
    }
}
