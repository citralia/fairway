import SwiftUI
import AVFoundation

struct RecordView: View {
    @StateObject private var viewModel = RecordViewModel()
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        NavigationStack {
            ZStack {
                // Camera preview
                CameraPreviewView(cameraService: viewModel.cameraService)
                    .ignoresSafeArea()

                // Overlays
                VStack(spacing: 0) {
                    // Top bar
                    topBar

                    Spacer()

                    // Camera angle feedback
                    cameraAngleIndicator

                    Spacer()

                    // Bottom controls
                    bottomControls
                }

                // Countdown overlay
                if viewModel.showCountdown {
                    countdownOverlay
                }

                // Analysis overlay
                if viewModel.isAnalyzing {
                    analysisOverlay
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    clubPicker
                }
            }
            .sheet(isPresented: $viewModel.showAnalysisResult) {
                if let result = viewModel.analysisResult {
                    AnalysisResultView(
                        result: result,
                        club: viewModel.selectedClub.displayName,
                        onDismiss: { viewModel.reset() }
                    )
                }
            }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "An error occurred")
            }
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack(spacing: 16) {
            // Mode picker
            ForEach(RecordViewModel.RecordingMode.allCases, id: \.self) { mode in
                modeButton(mode)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial, in: Capsule())
        .padding(.top, 8)
    }

    private func modeButton(_ mode: RecordViewModel.RecordingMode) -> some View {
        Button {
            viewModel.recordingMode = mode
        } label: {
            HStack(spacing: 4) {
                Image(systemName: mode.icon)
                Text(mode.rawValue)
                    .font(.caption)
            }
            .foregroundStyle(viewModel.recordingMode == mode ? Color.accentColor : .secondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                viewModel.recordingMode == mode
                    ? Color.accentColor.opacity(0.15)
                    : Color.clear
            )
            .clipShape(Capsule())
        }
    }

    // MARK: - Camera Angle Indicator

    private var cameraAngleIndicator: some View {
        HStack(spacing: 12) {
            Image(systemName: viewModel.cameraAngleAcceptable ? "checkmark.circle.fill" : "arrow.left.and.right.circle")
                .foregroundStyle(viewModel.cameraAngleAcceptable ? .green : .orange)
                .font(.title3)

            Text(viewModel.cameraFeedback)
                .font(.subheadline)
                .foregroundStyle(.primary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial, in: Capsule())
        .padding(.horizontal, 40)
    }

    // MARK: - Bottom Controls

    private var bottomControls: some View {
        VStack(spacing: 20) {
            // Recording indicator
            if viewModel.isRecording {
                HStack(spacing: 8) {
                    Circle()
                        .fill(.red)
                        .frame(width: 8, height: 8)
                    Text("Recording...")
                        .font(.caption)
                        .foregroundStyle(.primary)
                }
            }

            // Record button
            recordButton
        }
        .padding(.bottom, 40)
    }

    private var recordButton: some View {
        Button {
            if viewModel.isRecording {
                viewModel.stopRecording()
            } else {
                viewModel.startRecording()
            }
        } label: {
            ZStack {
                Circle()
                    .strokeBorder(.white, lineWidth: 4)
                    .frame(width: 72, height: 72)

                if viewModel.isRecording {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(.red)
                        .frame(width: 28, height: 28)
                } else {
                    Circle()
                        .fill(.red)
                        .frame(width: 58, height: 58)
                }
            }
        }
        .disabled(viewModel.showCountdown || viewModel.isAnalyzing)
    }

    // MARK: - Club Picker

    private var clubPicker: some View {
        Menu {
            ForEach(RecordViewModel.ClubType.allCases, id: \.self) { club in
                Button(club.displayName) {
                    viewModel.selectedClub = club
                }
            }
        } label: {
            HStack(spacing: 4) {
                Text(viewModel.selectedClub.displayName)
                    .font(.subheadline)
                Image(systemName: "chevron.down")
                    .font(.caption2)
            }
            .foregroundStyle(.primary)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(.ultraThinMaterial, in: Capsule())
        }
    }

    // MARK: - Countdown Overlay

    private var countdownOverlay: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()

            Text("\(viewModel.countdownValue)")
                .font(.system(size: 120, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .contentTransition(.numericText())
        }
    }

    // MARK: - Analysis Overlay

    private var analysisOverlay: some View {
        ZStack {
            Color.black.opacity(0.7)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                ProgressView()
                    .progressViewStyle(.circular)
                    .scaleEffect(1.5)
                    .tint(.white)

                Text("Analyzing your swing...")
                    .font(.headline)
                    .foregroundStyle(.white)

                Text("\(Int(viewModel.analysisProgress * 100))%")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

// MARK: - Camera Preview

struct CameraPreviewView: UIViewRepresentable {
    let cameraService: CameraService

    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        view.backgroundColor = .black

        DispatchQueue.main.maintainInteractiveTransitionUnsafe {
            if let previewLayer = cameraService.previewLayer {
                previewLayer.frame = UIScreen.main.bounds
                view.layer.addSublayer(previewLayer)
            }
        }

        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        DispatchQueue.main.maintainInteractiveTransitionUnsafe {
            if let previewLayer = cameraService.previewLayer {
                previewLayer.frame = uiView.bounds
            }
        }
    }
}

#Preview {
    RecordView()
        .modelContainer(for: [SwingSession.self, Swing.self, Drill.self], inMemory: true)
}
