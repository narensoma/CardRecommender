import SwiftUI
import AVFoundation
import PhotosUI

@MainActor
class CameraViewModel: NSObject, ObservableObject {
    @Published var capturedImage: UIImage?
    @Published var isShowingCamera = false
    @Published var isShowingPhotoPicker = false
    @Published var isFlashOn = false
    @Published var cameraPosition: AVCaptureDevice.Position = .back
    @Published var error: String?
    @Published var isCameraAuthorized = false

    private var captureSession: AVCaptureSession?
    private var photoOutput: AVCapturePhotoOutput?
    private var previewLayer: AVCaptureVideoPreviewLayer?

    override init() {
        super.init()
        checkCameraAuthorization()
    }

    // MARK: - Authorization

    func checkCameraAuthorization() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            isCameraAuthorized = true
        case .notDetermined:
            requestCameraAccess()
        case .denied, .restricted:
            isCameraAuthorized = false
            error = "Camera access is required to scan products. Please enable it in Settings."
        @unknown default:
            isCameraAuthorized = false
        }
    }

    private func requestCameraAccess() {
        AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
            Task { @MainActor in
                self?.isCameraAuthorized = granted
                if !granted {
                    self?.error = "Camera access denied. Please enable in Settings."
                }
            }
        }
    }

    // MARK: - Camera Session

    func setupCaptureSession() -> AVCaptureSession? {
        let session = AVCaptureSession()
        session.sessionPreset = .photo

        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: cameraPosition) else {
            error = "Camera not available"
            return nil
        }

        do {
            let input = try AVCaptureDeviceInput(device: device)
            if session.canAddInput(input) {
                session.addInput(input)
            }

            let output = AVCapturePhotoOutput()
            if session.canAddOutput(output) {
                session.addOutput(output)
                photoOutput = output
            }

            captureSession = session
            return session

        } catch {
            self.error = "Failed to setup camera: \(error.localizedDescription)"
            return nil
        }
    }

    func startSession() {
        guard let session = captureSession, !session.isRunning else { return }
        DispatchQueue.global(qos: .userInitiated).async {
            session.startRunning()
        }
    }

    func stopSession() {
        guard let session = captureSession, session.isRunning else { return }
        DispatchQueue.global(qos: .userInitiated).async {
            session.stopRunning()
        }
    }

    // MARK: - Capture Photo

    func capturePhoto() {
        guard let photoOutput = photoOutput else {
            error = "Camera not ready"
            return
        }

        var settings = AVCapturePhotoSettings()

        if photoOutput.availablePhotoCodecTypes.contains(.hevc) {
            settings = AVCapturePhotoSettings(format: [AVVideoCodecKey: AVVideoCodecType.hevc])
        }

        settings.flashMode = isFlashOn ? .on : .off

        photoOutput.capturePhoto(with: settings, delegate: self)
        HapticFeedback.medium()
    }

    // MARK: - Camera Controls

    func toggleFlash() {
        isFlashOn.toggle()
        HapticFeedback.light()
    }

    func switchCamera() {
        cameraPosition = cameraPosition == .back ? .front : .back

        guard let session = captureSession else { return }

        session.beginConfiguration()

        // Remove existing input
        if let currentInput = session.inputs.first as? AVCaptureDeviceInput {
            session.removeInput(currentInput)
        }

        // Add new input
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: cameraPosition),
              let input = try? AVCaptureDeviceInput(device: device) else {
            session.commitConfiguration()
            return
        }

        if session.canAddInput(input) {
            session.addInput(input)
        }

        session.commitConfiguration()
        HapticFeedback.light()
    }

    // MARK: - Photo Picker

    func handleSelectedPhoto(_ item: PhotosPickerItem?) async {
        guard let item = item else { return }

        do {
            if let data = try await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                capturedImage = image
                HapticFeedback.success()
            }
        } catch {
            self.error = "Failed to load image: \(error.localizedDescription)"
            HapticFeedback.error()
        }
    }

    // MARK: - Clear

    func clearCapturedImage() {
        capturedImage = nil
    }
}

// MARK: - AVCapturePhotoCaptureDelegate

extension CameraViewModel: AVCapturePhotoCaptureDelegate {
    nonisolated func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        Task { @MainActor in
            if let error = error {
                self.error = "Failed to capture: \(error.localizedDescription)"
                HapticFeedback.error()
                return
            }

            guard let imageData = photo.fileDataRepresentation(),
                  let image = UIImage(data: imageData) else {
                self.error = "Failed to process image"
                HapticFeedback.error()
                return
            }

            self.capturedImage = image
            HapticFeedback.success()
        }
    }
}
