import Foundation
import SwiftData

// MARK: - Swing Session

@Model
final class SwingSession {
    var id: UUID
    var date: Date
    var club: String
    var sessionType: SessionType
    var swings: [Swing]
    var sessionNotes: String
    var coachingSummary: String

    enum SessionType: String, Codable {
        case range = "Driving Range"
        case shortGame = "Short Game"
        case putting = "Putting"
        case course = "On Course"
    }

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        club: String = "Driver",
        sessionType: SessionType = .range,
        swings: [Swing] = [],
        sessionNotes: String = "",
        coachingSummary: String = ""
    ) {
        self.id = id
        self.date = date
        self.club = club
        self.sessionType = sessionType
        self.swings = swings
        self.sessionNotes = sessionNotes
        self.coachingSummary = coachingSummary
    }
}

// MARK: - Single Swing

@Model
final class Swing {
    var id: UUID
    var videoURL: String
    var date: Date
    var club: String
    var poseData: Data?
    var coachingInsight: String?
    var drillRecommended: String?
    var drillReps: Int

    // Metrics (stored as JSON for simplicity)
    var metricsJSON: String?

    var metrics: SwingMetrics? {
        get {
            guard let json = metricsJSON else { return nil }
            return try? JSONDecoder().decode(SwingMetrics.self, from: Data(json.utf8))
        }
        set {
            if let newValue = newValue,
               let data = try? JSONEncoder().encode(newValue),
               let string = String(data: data, encoding: .utf8) {
                metricsJSON = string
            }
        }
    }

    // Ball launch data
    var ballLaunchJSON: String?
    var ballLaunch: BallLaunch? {
        get {
            guard let json = ballLaunchJSON else { return nil }
            return try? JSONDecoder().decode(BallLaunch.self, from: Data(json.utf8))
        }
        set {
            if let newValue = newValue,
               let data = try? JSONEncoder().encode(newValue),
               let string = String(data: data, encoding: .utf8) {
                ballLaunchJSON = string
            }
        }
    }

    init(
        id: UUID = UUID(),
        videoURL: String = "",
        date: Date = Date(),
        club: String = "Driver",
        poseData: Data? = nil,
        coachingInsight: String? = nil,
        drillRecommended: String? = nil,
        drillReps: Int = 0,
        metrics: SwingMetrics? = nil,
        ballLaunch: BallLaunch? = nil
    ) {
        self.id = id
        self.videoURL = videoURL
        self.date = date
        self.club = club
        self.poseData = poseData
        self.coachingInsight = coachingInsight
        self.drillRecommended = drillRecommended
        self.drillReps = drillReps
        if let m = metrics { self.metrics = m }
        if let b = ballLaunch { self.ballLaunch = b }
    }
}

// MARK: - Swing Metrics

struct SwingMetrics: Codable, Equatable {
    // Timing
    var backswingTime: Double        // seconds
    var downswingTime: Double       // seconds
    var tempoRatio: Double          // backswing:downswing

    // Rotation
    var hipRotationTop: Double      // degrees
    var shoulderRotationTop: Double // degrees
    var xFactor: Double             // differential degrees
    var pelvisRotationAtImpact: Double
    var upperBodyRotationAtImpact: Double

    // Plane
    var swingPlaneAngle: Double      // degrees from vertical
    var armPlaneAngle: Double       // degrees

    // Position
    var weightDistributionAddress: Double  // % on lead foot at address
    var weightTransferPeak: Double         // % on lead foot at mid-downswing
    var weightTransferImpact: Double       // % on lead foot at impact
    var kneeFlexAddress: Double            // degrees
    var spineAngleAddress: Double          // degrees from vertical
    var headStabilityScore: Double         // 0-100 (100 = perfectly stable)
    var wristHingeTop: Double              // degrees at top of backswing

    // Impact
    var handHeightAtImpact: Double   // relative to shoulder height
    var shaftLeanAtImpact: Double    // degrees
    var hipRotationAtImpact: Double

    // Speed
    var clubHeadSpeed: Double       // mph

    init(
        backswingTime: Double = 0,
        downswingTime: Double = 0,
        tempoRatio: Double = 0,
        hipRotationTop: Double = 0,
        shoulderRotationTop: Double = 0,
        xFactor: Double = 0,
        pelvisRotationAtImpact: Double = 0,
        upperBodyRotationAtImpact: Double = 0,
        swingPlaneAngle: Double = 0,
        armPlaneAngle: Double = 0,
        weightDistributionAddress: Double = 50,
        weightTransferPeak: Double = 50,
        weightTransferImpact: Double = 50,
        kneeFlexAddress: Double = 0,
        spineAngleAddress: Double = 0,
        headStabilityScore: Double = 100,
        wristHingeTop: Double = 0,
        handHeightAtImpact: Double = 0,
        shaftLeanAtImpact: Double = 0,
        hipRotationAtImpact: Double = 0,
        clubHeadSpeed: Double = 0
    ) {
        self.backswingTime = backswingTime
        self.downswingTime = downswingTime
        self.tempoRatio = tempoRatio
        self.hipRotationTop = hipRotationTop
        self.shoulderRotationTop = shoulderRotationTop
        self.xFactor = xFactor
        self.pelvisRotationAtImpact = pelvisRotationAtImpact
        self.upperBodyRotationAtImpact = upperBodyRotationAtImpact
        self.swingPlaneAngle = swingPlaneAngle
        self.armPlaneAngle = armPlaneAngle
        self.weightDistributionAddress = weightDistributionAddress
        self.weightTransferPeak = weightTransferPeak
        self.weightTransferImpact = weightTransferImpact
        self.kneeFlexAddress = kneeFlexAddress
        self.spineAngleAddress = spineAngleAddress
        self.headStabilityScore = headStabilityScore
        self.wristHingeTop = wristHingeTop
        self.handHeightAtImpact = handHeightAtImpact
        self.shaftLeanAtImpact = shaftLeanAtImpact
        self.hipRotationAtImpact = hipRotationAtImpact
        self.clubHeadSpeed = clubHeadSpeed
    }
}

// MARK: - Ball Launch

struct BallLaunch: Codable, Equatable {
    var launchDirection: Double      // degrees (0 = straight, negative = left, positive = right)
    var launchAngle: Double          // degrees from horizontal
    var carryDistance: Double        // yards
    var totalDistance: Double       // yards
    var estimatedBallSpeed: Double   // mph (estimated from club speed)
    var smashFactor: Double
    var flightShape: FlightShape

    enum FlightShape: String, Codable, CaseIterable {
        case pull = "Pull"           // Intentional left
        case draw = "Draw"            // Slight left-to-right
        case straight = "Straight"
        case fade = "Fade"            // Slight right-to-left
        case slice = "Slice"          // Severe right
        case hook = "Hook"            // Intentional right-to-left severe

        var displayName: String { rawValue }
    }
}

// MARK: - Drill

@Model
final class Drill {
    var id: UUID
    var name: String
    var category: DrillCategory
    var subcategory: String
    var club: String?
    var setupInstructions: String
    var coachingCue: String
    var repScheme: String
    var successCriteria: String
    var drillDescription: String
    var difficulty: Difficulty

    enum DrillCategory: String, Codable, CaseIterable {
        case setup = "Setup & Address"
        case tempo = "Tempo & Rhythm"
        case rotation = "Rotation & Power"
        case weightTransfer = "Weight Transfer"
        case impact = "Impact Position"
        case shortGame = "Short Game"
        case putting = "Putting"
        case speed = "Speed Training"
    }

    enum Difficulty: String, Codable, CaseIterable {
        case beginner = "Beginner"
        case intermediate = "Intermediate"
        case advanced = "Advanced"
    }

    init(
        id: UUID = UUID(),
        name: String,
        category: DrillCategory,
        subcategory: String = "",
        club: String? = nil,
        setupInstructions: String,
        coachingCue: String,
        repScheme: String,
        successCriteria: String,
        drillDescription: String = "",
        difficulty: Difficulty = .beginner
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.subcategory = subcategory
        self.club = club
        self.setupInstructions = setupInstructions
        self.coachingCue = coachingCue
        self.repScheme = repScheme
        self.successCriteria = successCriteria
        self.drillDescription = drillDescription
        self.difficulty = difficulty
    }
}

// MARK: - Practice Plan

@Model
final class PracticePlan {
    var id: UUID
    var weekStartDate: Date
    var priorityArea: String
    var rootCause: String
    var drillIDs: [UUID]
    var progressTarget: String
    var isCompleted: Bool
    var completionNotes: String?

    init(
        id: UUID = UUID(),
        weekStartDate: Date = Date(),
        priorityArea: String,
        rootCause: String,
        drillIDs: [UUID] = [],
        progressTarget: String,
        isCompleted: Bool = false,
        completionNotes: String? = nil
    ) {
        self.id = id
        self.weekStartDate = weekStartDate
        self.priorityArea = priorityArea
        self.rootCause = rootCause
        self.drillIDs = drillIDs
        self.progressTarget = progressTarget
        self.isCompleted = isCompleted
        self.completionNotes = completionNotes
    }
}

// MARK: - Round & Hole Score

@Model
final class Round {
    var id: UUID
    var date: Date
    var courseName: String
    var coursePar: Int
    var holeScores: [HoleScore]
    var totalScore: Int
    var fairwaysHit: Int
    var fairwaysTotal: Int
    var greensInRegulation: Int
    var totalPutts: Int

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        courseName: String = "",
        coursePar: Int = 72,
        holeScores: [HoleScore] = [],
        totalScore: Int = 0,
        fairwaysHit: Int = 0,
        fairwaysTotal: Int = 14,
        greensInRegulation: Int = 0,
        totalPutts: Int = 0
    ) {
        self.id = id
        self.date = date
        self.courseName = courseName
        self.coursePar = coursePar
        self.holeScores = holeScores
        self.totalScore = totalScore
        self.fairwaysHit = fairwaysHit
        self.fairwaysTotal = fairwaysTotal
        self.greensInRegulation = greensInRegulation
        self.totalPutts = totalPutts
    }
}

@Model
final class HoleScore {
    var holeNumber: Int
    var par: Int
    var score: Int
    var putts: Int
    var fairwayHit: Bool
    var greenInRegulation: Bool
    var clubUsedOffTee: String?
    var notes: String?

    var scoreToPar: Int {
        score - par
    }

    init(
        holeNumber: Int,
        par: Int,
        score: Int,
        putts: Int = 0,
        fairwayHit: Bool = false,
        greenInRegulation: Bool = false,
        clubUsedOffTee: String? = nil,
        notes: String? = nil
    ) {
        self.holeNumber = holeNumber
        self.par = par
        self.score = score
        self.putts = putts
        self.fairwayHit = fairwayHit
        self.greenInRegulation = greenInRegulation
        self.clubUsedOffTee = clubUsedOffTee
        self.notes = notes
    }
}

// MARK: - Saved Course Location

@Model
final class SavedLocation {
    var id: UUID
    var name: String
    var latitude: Double
    var longitude: Double
    var locationType: LocationType
    var holeNumber: Int?

    enum LocationType: String, Codable {
        case course = "Course"
        case clubhouse = "Clubhouse"
        case drivingRange = "Driving Range"
        case practiceArea = "Practice Area"
        case favoriteTee = "Favorite Tee"
    }

    init(
        id: UUID = UUID(),
        name: String,
        latitude: Double,
        longitude: Double,
        locationType: LocationType,
        holeNumber: Int? = nil
    ) {
        self.id = id
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
        self.locationType = locationType
        self.holeNumber = holeNumber
    }
}
