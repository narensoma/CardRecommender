import SwiftUI
import AVFoundation

struct CameraView: View {
    @ObservedObject var viewModel: CameraViewModel
    @Environment(\.dismiss) private var dismiss
    var onCapture: (UIImage) async -> Void

    var body: some View {
        ZStack {
            // Camera preview
            CameraPreviewView(session: viewModel.setupCaptureSession())
                .ignoresSafeArea()

            // Overlay
            VStack {
                // Top bar
                topBar

                Spacer()

                // Viewfinder frame
                viewfinderFrame

                Spacer()

                // Bottom controls
                bottomControls
            }

            // Captured image preview
            if let image = viewModel.capturedImage {
                capturedImagePreview(image)
            }
        }
        .onAppear {
            viewModel.startSession()
        }
        .onDisappear {
            viewModel.stopSession()
        }
        .alert("Error", isPresented: .constant(viewModel.error != nil)) {
            Button("OK") {
                viewModel.error = nil
            }
        } message: {
            Text(viewModel.error ?? "")
        }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.title3)
                    .foregroundColor(.white)
                    .padding(12)
                    .background(Color.black.opacity(0.5))
                    .clipShape(Circle())
            }

            Spacer()

            Button {
                viewModel.toggleFlash()
            } label: {
                Image(systemName: viewModel.isFlashOn ? "bolt.fill" : "bolt.slash.fill")
                    .font(.title3)
                    .foregroundColor(viewModel.isFlashOn ? .yellow : .white)
                    .padding(12)
                    .background(Color.black.opacity(0.5))
                    .clipShape(Circle())
            }
        }
        .padding()
    }

    // MARK: - Viewfinder Frame

    private var viewfinderFrame: some View {
        RoundedRectangle(cornerRadius: 16)
            .strokeBorder(style: StrokeStyle(lineWidth: 3, dash: [10, 5]))
            .foregroundColor(.white.opacity(0.8))
            .frame(width: 280, height: 280)
            .overlay(
                VStack {
                    Text("Position product in frame")
                        .font(.subheadline)
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color.black.opacity(0.6))
                        .cornerRadius(8)
                        .offset(y: -160)
                }
            )
    }

    // MARK: - Bottom Controls

    private var bottomControls: some View {
        HStack(spacing: 60) {
            // Photo library (placeholder)
            Circle()
                .fill(Color.white.opacity(0.3))
                .frame(width: 50, height: 50)
                .overlay(
                    Image(systemName: "photo")
                        .foregroundColor(.white)
                )

            // Capture button
            Button {
                viewModel.capturePhoto()
            } label: {
                ZStack {
                    Circle()
                        .strokeBorder(Color.white, lineWidth: 4)
                        .frame(width: 80, height: 80)

                    Circle()
                        .fill(Color.white)
                        .frame(width: 68, height: 68)
                }
            }

            // Switch camera
            Button {
                viewModel.switchCamera()
            } label: {
                Circle()
                    .fill(Color.white.opacity(0.3))
                    .frame(width: 50, height: 50)
                    .overlay(
                        Image(systemName: "camera.rotate")
                            .foregroundColor(.white)
                    )
            }
        }
        .padding(.bottom, 40)
    }

    // MARK: - Captured Image Preview

    private func capturedImagePreview(_ image: UIImage) -> some View {
        ZStack {
            Color.black.ignoresSafeArea()

            Image(uiImage: image)
                .resizable()
                .scaledToFit()

            VStack {
                Spacer()

                HStack(spacing: 40) {
                    // Retake
                    Button {
                        viewModel.clearCapturedImage()
                    } label: {
                        VStack(spacing: 8) {
                            Circle()
                                .fill(Color.white.opacity(0.2))
                                .frame(width: 60, height: 60)
                                .overlay(
                                    Image(systemName: "arrow.counterclockwise")
                                        .font(.title2)
                                        .foregroundColor(.white)
                                )

                            Text("Retake")
                                .font(.subheadline)
                                .foregroundColor(.white)
                        }
                    }

                    // Use photo
                    Button {
                        Task {
                            await onCapture(image)
                        }
                    } label: {
                        VStack(spacing: 8) {
                            Circle()
                                .fill(Constants.Colors.primary)
                                .frame(width: 60, height: 60)
                                .overlay(
                                    Image(systemName: "checkmark")
                                        .font(.title2)
                                        .foregroundColor(.white)
                                )

                            Text("Use Photo")
                                .font(.subheadline)
                                .foregroundColor(.white)
                        }
                    }
                }
                .padding(.bottom, 60)
            }
        }
    }
}

// MARK: - Camera Preview UIViewRepresentable

struct CameraPreviewView: UIViewRepresentable {
    let session: AVCaptureSession?

    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        view.backgroundColor = .black

        guard let session = session else { return view }

        let previewLayer = AVCaptureVideoPreviewLayer(session: session)
        previewLayer.videoGravity = .resizeAspectFill
        previewLayer.frame = UIScreen.main.bounds
        view.layer.addSublayer(previewLayer)

        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        if let layer = uiView.layer.sublayers?.first as? AVCaptureVideoPreviewLayer {
            layer.frame = uiView.bounds
        }
    }
}

// MARK: - Preview

#Preview {
    CameraView(
        viewModel: CameraViewModel(),
        onCapture: { _ in }
    )
}
