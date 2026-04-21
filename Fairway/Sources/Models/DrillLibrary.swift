import Foundation

// MARK: - Core Drill Library

/// 50 essential drills covering all major skill areas.
/// Text-only: no video production required.
struct DrillLibrary {

    static let coreDrills: [Drill] = [
        // MARK: - Tempo & Rhythm (8 drills)

        Drill(
            name: "The 1-2-3 Count",
            category: .tempo,
            subcategory: "Backswing",
            setupInstructions: "Address the ball normally. In your takeaway, count 'one' aloud. At the top of your backswing, count 'two.' Through impact, count 'three.'",
            coachingCue: "Keep the ratio smooth. The pause at 'two' trains a controlled transition.",
            repScheme: "10 reps, 3 sets",
            successCriteria: "Tempo ratio between 1.2:1 and 1.4:1",
            drillDescription: "The most fundamental tempo drill. The counting creates a natural pause at the top and regulates the downswing pace.",
            difficulty: .beginner
        ),

        Drill(
            name: "The Stop Drill",
            category: .tempo,
            subcategory: "Transition",
            setupInstructions: "Take your normal backswing. At the top, pause for exactly 2 seconds before starting down.",
            coachingCue: "The pause eliminates any rushing at transition. Focus on feeling your weight load into your right side.",
            repScheme: "8 reps, 2 sets",
            successCriteria: "Consistent 2-second pause at top of backswing",
            difficulty: .intermediate
        ),

        Drill(
            name: "The 80% Swing",
            category: .tempo,
            subcategory: "Speed Control",
            setupInstructions: "Swing at 80% speed with full focus on rhythm. The goal is smooth, not powerful.",
            coachingCue: "Speed comes from sequence and technique, not effort. 80% effort with great technique beats 100% with poor technique.",
            repScheme: "10 reps, 2 sets",
            successCriteria: "Smooth tempo maintained at reduced speed",
            difficulty: .beginner
        ),

        Drill(
            name: "Metronome Drill",
            category: .tempo,
            subcategory: "Rhythm",
            setupInstructions: "Set a metronome to 60-70 BPM. Match your takeaway and follow-through to the beat.",
            coachingCue: "Each beat is one direction change: takeaway = 1, top = 2, impact = 3, finish = 4.",
            repScheme: "15 reps continuous",
            successCriteria: "Swing synchronized with metronome for 15 consecutive reps",
            difficulty: .beginner
        ),

        Drill(
            name: "Shadow Swings",
            category: .tempo,
            subcategory: "Feel",
            setupInstructions: "No club, no ball. Make slow, deliberate swings focusing on the sound of your feet shifting weight.",
            coachingCue: "The quietest swing is usually the smoothest. Listen for balance.",
            repScheme: "10 slow reps, focus on silence",
            successCriteria: "No shuffling feet, smooth weight transfer audible",
            difficulty: .beginner
        ),

        Drill(
            name: "The Step Drill",
            category: .tempo,
            subcategory: "Transition",
            setupInstructions: "Take a small step forward with your right foot before starting your swing. This forces weight transfer.",
            coachingCue: "The step loads your left side and creates a natural trigger for the downswing.",
            repScheme: "8 reps with step, 8 without",
            successCriteria: "Feel the step loading your left hip",
            difficulty: .intermediate
        ),

        Drill(
            name: "Pause at the Top",
            category: .tempo,
            subcategory: "Backswing",
            setupInstructions: "Normal backswing. Hold at the top for 3 seconds. Then swing through.",
            coachingCue: "A 3-second hold reveals if you're rushing or tensing. Stay relaxed.",
            repScheme: "6 reps with 3-second hold",
            successCriteria: "3-second hold feels comfortable, not strained",
            difficulty: .intermediate
        ),

        Drill(
            name: "The Reverse Drill",
            category: .tempo,
            subcategory: "Downswing",
            setupInstructions: "Start from the top of your backswing. Make only the downswing and follow-through. Repeat 5 times, then take a full swing.",
            coachingCue: "Separating the downswing builds muscle memory for the correct sequence.",
            repScheme: "5 downswing-only + 5 full swings, 2 sets",
            successCriteria: "Downswing feels faster than the backswing",
            difficulty: .advanced
        ),

        // MARK: - Rotation & Power (10 drills)

        Drill(
            name: "Hip Turn to the Wall",
            category: .rotation,
            subcategory: "Hip Rotation",
            setupInstructions: "Stand with your back 6 inches from a wall. Turn your right hip toward the wall without letting it touch. Feel a stretch in your left hip flexor.",
            coachingCue: "The hip turn should feel like you're hiding your belt buckle from the target.",
            repScheme: "10 reps, hold 2 seconds, 3 sets",
            successCriteria: "Hip rotation reaching 45°+ at top of backswing",
            difficulty: .beginner
        ),

        Drill(
            name: "X-Factor Stretch",
            category: .rotation,
            subcategory: "Separation",
            setupInstructions: "Address ball normally. Without moving your hips, turn your shoulders as far as you can. Feel the stretch in your right hip flexor.",
            coachingCue: "Your shoulders should rotate 90° while your hips rotate less than 45°. That's the X-factor.",
            repScheme: "Hold 3 seconds, 10 reps, daily",
            successCriteria: "Shoulder-hip differential of 45°+",
            difficulty: .beginner
        ),

        Drill(
            name: "Hip Rotation with Alignment Stick",
            category: .rotation,
            subcategory: "Hip Rotation",
            setupInstructions: "Place an alignment stick across your hips. At the top of your backswing, the stick should point at 2 o'clock for a right-handed golfer.",
            coachingCue: "If the stick points inside 2 o'clock, you're not turning enough. Outside 3 o'clock means you're over-rotating.",
            repScheme: "10 reps with stick alignment check",
            successCriteria: "Alignment stick pointing at 2 o'clock consistently",
            difficulty: .intermediate
        ),

        Drill(
            name: "Right Hip Flexor Stretch",
            category: .rotation,
            subcategory: "Flexibility",
            setupInstructions: "Standing, cross your right foot behind your left. Push your right hip forward until you feel a stretch in your right groin. Hold 30 seconds.",
            coachingCue: "Tight hip flexors restrict hip rotation. This daily stretch improves range over weeks.",
            repScheme: "30-second hold, 3 reps each side, daily",
            successCriteria: "Increased hip rotation range of motion",
            difficulty: .beginner
        ),

        Drill(
            name: "Seated Hip Rotation",
            category: .rotation,
            subcategory: "Hip Rotation",
            setupInstructions: "Sit on a chair with feet flat. Rotate your right knee outward while keeping your left foot planted. Feel the left hip flexor stretch.",
            coachingCue: "This isolates the hip flexor stretch without back strain.",
            repScheme: "Hold 30 seconds, 3 reps each side",
            successCriteria: "Improved hip rotation without back pain",
            difficulty: .beginner
        ),

        Drill(
            name: "The Bottle Drill",
            category: .rotation,
            subcategory: "Shoulder Turn",
            setupInstructions: "Place a water bottle under your right arm. Address the ball. At the top of your backswing, the bottle should stay pressed under your arm.",
            coachingCue: "If the bottle drops, your arms are separating from your body. Keep the triangle intact.",
            repScheme: "10 reps, checking bottle retention",
            successCriteria: "Bottle stays under arm for full backswing",
            difficulty: .intermediate
        ),

        Drill(
            name: "Swing Plane Gate",
            category: .rotation,
            subcategory: "Plane",
            setupInstructions: "Place two alignment sticks in the ground forming a narrow gate slightly wider than your club head. Swing through the gate.",
            coachingCue: "The gate forces the correct swing plane. Hitting the sticks means you're too steep or flat.",
            repScheme: "10 reps through the gate",
            successCriteria: "Club passes through gate without touching",
            difficulty: .intermediate
        ),

        Drill(
            name: "The Pump Drill",
            category: .rotation,
            subcategory: "Sequencing",
            setupInstructions: "Without a ball, make slow swings. At the top, pause 1 second. Then pump your arms down and through 3 times before completing the follow-through.",
            coachingCue: "The pumps reinforce the correct downswing sequence: hips lead, arms follow.",
            repScheme: "8 reps with 3 pumps each",
            successCriteria: "Feel hips opening before arms release",
            difficulty: .advanced
        ),

        Drill(
            name: "Weighted Club Drill",
            category: .rotation,
            subcategory: "Power",
            setupInstructions: "Use a heavier club (or add weight to your driver). Make slow, deliberate swings focusing on hip-shoulder sequencing.",
            coachingCue: "The heavier club forces you to use your body rather than arms. This builds proper sequencing.",
            repScheme: "10 reps with heavy club, then 5 with normal",
            successCriteria: "Smooth sequence felt with normal club",
            difficulty: .intermediate
        ),

        Drill(
            name: "One-Plane Swing",
            category: .rotation,
            subcategory: "Plane",
            setupInstructions: "Address with your lead shoulder, hips, and the ball all aligned on the same plane line. Swing along this single plane.",
            coachingCue: "On-plane swings are more consistent and powerful. The shoulder plane is your guide.",
            repScheme: "10 reps maintaining single plane",
            successCriteria: "Club travels on consistent plane angle",
            difficulty: .advanced
        ),

        // MARK: - Weight Transfer (6 drills)

        Drill(
            name: "Weight Shift Drill",
            category: .weightTransfer,
            subcategory: "Address",
            setupInstructions: "At address, place 70% of your weight on your lead foot. Feel your weight centered over the ball of your lead foot.",
            coachingCue: "Proper address weight distribution makes the backswing load and downswing transfer easier.",
            repScheme: "Hold address position for 10 seconds, 10 reps",
            successCriteria: "Weight feels centered over lead foot at address",
            difficulty: .beginner
        ),

        Drill(
            name: "Step-Into-Impact",
            category: .weightTransfer,
            subcategory: "Downswing",
            setupInstructions: "Make a slow swing. At impact, feel your weight shift onto your lead foot as if stepping into it.",
            coachingCue: "Impact should feel like you're jumping onto your lead leg. The trail heel lifts naturally.",
            repScheme: "15 slow reps focusing on impact weight",
            successCriteria: "Weight 55%+ on lead foot at impact",
            difficulty: .beginner
        ),

        Drill(
            name: "Trail Heel Lift",
            category: .weightTransfer,
            subcategory: "Finish",
            setupInstructions: "Address normally. At the follow-through, your trail heel should rise naturally. If it doesn't, you're not transferring weight.",
            coachingCue: "The heel lift is a symptom of proper weight transfer, not a cause. Don't force it.",
            repScheme: "10 reps with focus on natural heel lift",
            successCriteria: "Trail heel rises to ankle height at finish",
            difficulty: .beginner
        ),

        Drill(
            name: "Balance Test",
            category: .weightTransfer,
            subcategory: "Assessment",
            setupInstructions: "Make a full swing and hold your finish position. Have a friend observe where your weight is centered.",
            coachingCue: "Balance at the finish indicates proper weight transfer. If you stumble, something is off.",
            repScheme: "5 held finishes, self-assessment",
            successCriteria: "Can hold finish for 3 seconds without wobbling",
            difficulty: .beginner
        ),

        Drill(
            name: "Lateral Move Drill",
            category: .weightTransfer,
            subcategory: "Backswing",
            setupInstructions: "Address with feet together. Make a small lateral move toward the target with your lead foot (2 inches). Then swing.",
            coachingCue: "The lateral move loads the trail side and creates room for the downswing weight shift.",
            repScheme: "10 reps with lateral move",
            successCriteria: "Feels like loading a spring",
            difficulty: .intermediate
        ),

        Drill(
            name: "Post-Drill",
            category: .weightTransfer,
            subcategory: "Finish",
            setupInstructions: "Stand with your back to a post or wall. Make a full swing. Your follow-through should bring your back against the post.",
            coachingCue: "The post gives immediate feedback if you're not turning through.",
            repScheme: "10 reps with back-to-post contact",
            successCriteria: "Back contacts post in follow-through",
            difficulty: .intermediate
        ),

        // MARK: - Impact Position (6 drills)

        Drill(
            name: "Impact Position Check",
            category: .impact,
            subcategory: "Position",
            setupInstructions: "Address the ball. Pause at impact. Have a friend photograph or observe: hands ahead of clubhead, shaft leaning toward target, hips open 45°.",
            coachingCue: "The impact position determines ball flight. Hands ahead = compressed strike. Shaft lean = power.",
            repScheme: "10 pause-and-check reps",
            successCriteria: "Hands ahead of clubhead, shaft leaning target-ward",
            difficulty: .beginner
        ),

        Drill(
            name: "Lead Hand Finish",
            category: .impact,
            subcategory: "Release",
            setupInstructions: "After impact, your lead hand should be facing the target. Practice swinging through to a position where the back of your lead hand faces downrange.",
            coachingCue: "If your lead hand turns over at impact, you're releasing too early. Let the club release naturally.",
            repScheme: "15 reps holding lead hand position through impact",
            successCriteria: "Lead hand palm faces target at finish",
            difficulty: .intermediate
        ),

        Drill(
            name: "Shaft Lean Drill",
            category: .impact,
            subcategory: "Lean",
            setupInstructions: "Address the ball. Place a coin 3 inches ahead of the ball. Compress the ground at impact — you should hear the turf compress.",
            coachingCue: "Shaft lean creates dynamic loft. Shaft lean at impact = forward handle at address.",
            repScheme: "10 reps with ground compression focus",
            successCriteria: "Audible turf compression at impact",
            difficulty: .intermediate
        ),

        Drill(
            name: "Lag Drill",
            category: .impact,
            subcategory: "Release",
            setupInstructions: "Make swings focusing on keeping the club head behind your hands as long as possible into the downswing.",
            coachingCue: "Lag is the angle between your lead arm and the shaft. Preserving it into impact creates speed.",
            repScheme: "10 slow reps focusing on lag retention",
            successCriteria: "Feels like club is chasing your hands",
            difficulty: .advanced
        ),

        Drill(
            name: "Right Wrist Flat at Impact",
            category: .impact,
            subcategory: "Release",
            setupInstructions: "At address, your right wrist is cupped relative to the lead arm. At impact, it should be flat or slightly bowed.",
            coachingCue: "If your right wrist stays cupped (cupped wrist), you're flipping. Flat = proper release.",
            repScheme: "10 reps, pause at impact to check right wrist",
            successCriteria: "Right wrist flat or slightly bowed at impact",
            difficulty: .advanced
        ),

        Drill(
            name: "Halfway Down Drill",
            category: .impact,
            subcategory: "Downswing",
            setupInstructions: "Stop your downswing halfway. Have a friend observe: weight on lead foot, hands dropping below shoulders, club on plane.",
            coachingCue: "Halfway down is where most swing faults originate. A correct position here leads to correct impact.",
            repScheme: "10 pause-and-check reps",
            successCriteria: "Weight 60%+ on lead foot at halfway down",
            difficulty: .intermediate
        ),

        // MARK: - Setup & Address (6 drills)

        Drill(
            name: "Chest Over Knees",
            category: .setup,
            subcategory: "Spine Angle",
            setupInstructions: "Address the ball. Your chest should be directly over your knees. Feel a slight hamstring stretch.",
            coachingCue: "Correct spine angle creates the foundation for the entire swing. Too upright = limited turn. Too bent = back strain.",
            repScheme: "Hold address for 10 seconds, 10 reps",
            successCriteria: "Chest over knees, slight hamstring stretch felt",
            difficulty: .beginner
        ),

        Drill(
            name: "Chin Up Drill",
            category: .setup,
            subcategory: "Head Position",
            setupInstructions: "Address normally. Raise your chin slightly. This naturally straightens your spine to the correct angle.",
            coachingCue: "Tucking the chin restricts rotation. A slight chin raise creates the correct spine angle and head position.",
            repScheme: "10 reps with chin-raised setup",
            successCriteria: "Head position stable, chin slightly raised",
            difficulty: .beginner
        ),

        Drill(
            name: "Athletic Setup",
            category: .setup,
            subcategory: "Posture",
            setupInstructions: "Imagine you're about to catch a baseball. Bend from the hips, flex your knees slightly, weight balanced.",
            coachingCue: "Golf is an athletic motion. An athletic setup creates readiness and balance.",
            repScheme: "5 slow practice setups, feeling athleticism",
            successCriteria: "Feels ready to move in any direction",
            difficulty: .beginner
        ),

        Drill(
            name: "Ball Position Check",
            category: .setup,
            subcategory: "Ball Position",
            setupInstructions: "Driver: ball opposite your lead heel. Iron: ball opposite center of stance. Shorter clubs = more center.",
            coachingCue: "Ball position controls attack angle. Forward = steeper, backward = shallower.",
            repScheme: "Check ball position at address for each club",
            successCriteria: "Ball opposite correct position for each club",
            difficulty: .beginner
        ),

        Drill(
            name: "Weight Distribution Check",
            category: .setup,
            subcategory: "Balance",
            setupInstructions: "Address normally. Have a friend confirm your weight is slightly favor of your lead foot (55-60%).",
            coachingCue: "Favoring the lead foot slightly creates readiness and promotes forward swing path.",
            repScheme: "5 reps with weight distribution check",
            successCriteria: "Weight 55-60% on lead foot",
            difficulty: .beginner
        ),

        Drill(
            name: "Grip Pressure Check",
            category: .setup,
            subcategory: "Grip",
            setupInstructions: "Address normally. Grip the club with minimum pressure. Now squeeze until your knuckles turn white. That's maximum pressure. Use 4 out of 10.",
            coachingCue: "Grip pressure affects the entire swing. Too tight = tension. Too loose = control loss. 4/10 is the feel.",
            repScheme: "Practice grip pressure at 4/10 consistently",
            successCriteria: "Can maintain 4/10 pressure through entire swing",
            difficulty: .beginner
        ),

        // MARK: - Short Game (8 drills)

        Drill(
            name: "Pound the Peg",
            category: .shortGame,
            subcategory: "Chipping",
            setupInstructions: "Place a tee in the ground near your ball. Chip so the clubhead passes the tee without hitting it.",
            coachingCue: "A clean strike produces crisp contact. Hitting the tee means you're bottoming out too early.",
            repScheme: "10 chips without hitting the tee",
            successCriteria: "Club passes tee cleanly on 8+ chips",
            difficulty: .beginner
        ),

        Drill(
            name: "Clock Face",
            category: .shortGame,
            subcategory: "Distance Control",
            setupInstructions: "Imagine a clock face around the hole. Put a ball at 12 o'clock (3 feet), 3 o'clock (6 feet), and 6 o'clock (9 feet). Lag putts to each.",
            coachingCue: "Distance control is 90% of putting. The clock face creates a reference system.",
            repScheme: "3 balls at each position (9 total)",
            successCriteria: "All balls finish within 3 feet of target",
            difficulty: .beginner
        ),

        Drill(
            name: "Gate Drill",
            category: .shortGame,
            subcategory: "Start Line",
            setupInstructions: "Place two tees forming a narrow gate just wider than your putter head. Putt through the gate.",
            coachingCue: "The gate reveals start line errors. If you hit a tee, your start line was off.",
            repScheme: "10 putts through the gate",
            successCriteria: "Start line accurate enough to miss neither tee",
            difficulty: .intermediate
        ),

        Drill(
            name: "Two Balls, One Cup",
            category: .shortGame,
            subcategory: "3-Putt Prevention",
            setupInstructions: "Practice 20-foot putts. Once both balls are within 3 feet, finish with one putt each.",
            coachingCue: "The goal is to 2-putt from anywhere. Getting both balls close is the key skill.",
            repScheme: "10 rounds of 2 balls from 20 feet",
            successCriteria: "Both balls holed or within 3 feet on 8+ rounds",
            difficulty: .intermediate
        ),

        Drill(
            name: "Flop Shot Gate",
            category: .shortGame,
            subcategory: "Flop Shots",
            setupInstructions: "Open the face, swing steep, let the club go under the ball. Practice with a gate of two tees.",
            coachingCue: "The flop shot requires face open, stance open, and steep swing. All three must be present.",
            repScheme: "10 flop shots through the gate",
            successCriteria: "Ball pops up high and lands softly",
            difficulty: .advanced
        ),

        Drill(
            name: "Bunker Rhythm",
            category: .shortGame,
            subcategory: "Bunker Shots",
            setupInstructions: "In a bunker, focus on a 1-2-3 rhythm: swing through the sand in three equal parts.",
            coachingCue: "Bunker shots require acceleration through the sand. A constant rhythm produces consistent results.",
            repScheme: "10 bunker shots with 1-2-3 rhythm",
            successCriteria: "Consistent explosion and ball flight",
            difficulty: .intermediate
        ),

        Drill(
            name: "Recovery Shot Stance",
            category: .shortGame,
            subcategory: "Recovery",
            setupInstructions: "Play from difficult lies (rough, slope, etc.). Focus on a wider stance for stability.",
            coachingCue: "Difficult lies require a lower center of gravity. Widen your stance and shorten your swing.",
            repScheme: "5 recovery shots from various difficult lies",
            successCriteria: "Stable through the difficult lie",
            difficulty: .intermediate
        ),

        Drill(
            name: "The Launch Drill",
            category: .shortGame,
            subcategory: "Pitching",
            setupInstructions: "From 30-40 yards, hit shots that land on a specific spot and check how they release.",
            coachingCue: "Pitching is about launch angle and spin. Steeper angle = more spin. Shallower = more roll.",
            repScheme: "10 pitches with varying launch angles",
            successCriteria: "Can control launch angle on command",
            difficulty: .advanced
        ),

        // MARK: - Putting (6 drills)

        Drill(
            name: "String Drill",
            category: .putting,
            subcategory: "Start Line",
            setupInstructions: "Tie a string from the hole to your ball. The string represents the start line. Putt along the string.",
            coachingCue: "The string gives immediate feedback on start line. Ball rolling off the string means incorrect start.",
            repScheme: "10 putts along the string",
            successCriteria: "Ball tracks along string for full distance",
            difficulty: .beginner
        ),

        Drill(
            name: "Arm Width Drill",
            category: .putting,
            subcategory: "Stability",
            setupInstructions: "Address a putt with your arms hanging naturally. Without moving your body, spread your arms apart slightly. Hold this width through the stroke.",
            coachingCue: "Constant arm width creates a pendulum stroke. Arms spreading apart causes inconsistency.",
            repScheme: "10 reps maintaining arm width",
            successCriteria: "Arms maintain constant distance throughout stroke",
            difficulty: .beginner
        ),

        Drill(
            name: "Eyes Over the Ball",
            category: .putting,
            subcategory: "Alignment",
            setupInstructions: "Address a putt. Close your eyes. Make your stroke. Open your eyes. Check if the ball rolled on your intended line.",
            coachingCue: "Eyes over the ball creates the best perspective for start line. Moving your eyes distorts alignment.",
            repScheme: "10 reps with eyes closed, verify results",
            successCriteria: "Ball rolls on intended line 7+ times",
            difficulty: .intermediate
        ),

        Drill(
            name: "Speed Ladder",
            category: .putting,
            subcategory: "Speed Control",
            setupInstructions: "Place tees at 3, 6, 9, and 12 feet from the hole. Putt to each distance, trying to stop the ball at the tee.",
            coachingCue: "Speed control is putting's primary skill. Distance control on the ladder builds this.",
            repScheme: "5 balls at each distance (20 total)",
            successCriteria: "Ball stops at or past the tee 80%+ of the time",
            difficulty: .intermediate
        ),

        Drill(
            name: "The 90-Degree Rule",
            category: .putting,
            subcategory: "Walking",
            setupInstructions: "After holing out, walk at a 90-degree angle from the hole to your next shot.",
            coachingCue: "Walking straight back can distort your feel for the previous putt's distance.",
            repScheme: "Apply to every green during a round",
            successCriteria: "Maintains distance feel from previous putt",
            difficulty: .beginner
        ),

        Drill(
            name: "Read the Green Twice",
            category: .putting,
            subcategory: "Reading",
            setupInstructions: "Read every putt twice: once from behind the ball, once from the side. Compare the reads.",
            coachingCue: "Two perspectives confirm or adjust your read. Most amateurs read from one angle only.",
            repScheme: "Apply to every putt during practice",
            successCriteria: "Consistent reads from both angles",
            difficulty: .intermediate
        ),

        // MARK: - Speed Training (5 drills)

        Drill(
            name: "Overspeed Drill",
            category: .speed,
            subcategory: "Speed Building",
            setupInstructions: "3 times per week: 5 swings with a lighter club (driver without headcover or swing speed trainer) as fast as possible. Then 5 swings with your normal driver.",
            coachingCue: "Overspeed training activates fast-twitch fibers. The 3-5 minute protocol is enough.",
            repScheme: "5 overspeed + 5 normal, 3x per week",
            successCriteria: "Normal swings feel controlled and faster",
            difficulty: .intermediate
        ),

        Drill(
            name: "Resistance Band Swing",
            category: .speed,
            subcategory: "Explosiveness",
            setupInstructions: "Attach a resistance band to a post. Make swings against the resistance. Focus on explosive acceleration.",
            coachingCue: "The resistance forces a more explosive hip and hand release. This builds power.",
            repScheme: "10 swings against resistance, 2 sets",
            successCriteria: "Swing feels faster without resistance",
            difficulty: .intermediate
        ),

        Drill(
            name: "Medicine Ball Rotations",
            category: .speed,
            subcategory: "Hip Power",
            setupInstructions: "Stand with feet shoulder-width. Hold a medicine ball. Rotate through the hips as if throwing a baseball.",
            coachingCue: "The golf swing is a rotational sport. Medicine ball rotations build the hip speed that drives the swing.",
            repScheme: "15 rotations each side, 3 sets",
            successCriteria: "Hip speed and range improve",
            difficulty: .beginner
        ),

        Drill(
            name: "Parachute Drill",
            category: .speed,
            subcategory: "Resistance",
            setupInstructions: "If available, use a golf swing parachute. Make swings with the chute deployed. The resistance builds speed.",
            coachingCue: "Parachute resistance forces a longer swing path and faster hand speed.",
            repScheme: "10 swings with chute, 5 without, compare feel",
            successCriteria: "Without-chute swings feel faster",
            difficulty: .advanced
        ),

        Drill(
            name: "Jump Squats",
            category: .speed,
            subcategory: "Leg Power",
            setupInstructions: "Stand with feet shoulder-width. Squat down and explode upward into a jump. Land softly and repeat.",
            coachingCue: "Leg power transfers to the swing. Jump squats build the leg explosive power that adds yards.",
            repScheme: "10 jumps, 3 sets, 3x per week",
            successCriteria: "Jump height improves over 4 weeks",
            difficulty: .intermediate
        ),
    ]
}
