import SwiftUI
import PhotosUI

struct HomeView: View {
    @StateObject private var cameraViewModel = CameraViewModel()
    @StateObject private var recommendationViewModel = RecommendationViewModel()
    @State private var showingSettings = false
    @State private var showingCamera = false
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var navigateToResults = false

    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [
                        Constants.Colors.gradientStart.opacity(0.1),
                        Constants.Colors.gradientEnd.opacity(0.05)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 32) {
                        // Header
                        headerSection

                        // Main action card
                        scanCard

                        // Recent scans / saved cards
                        if !recommendationViewModel.savedCards.isEmpty {
                            savedCardsSection
                        }

                        // How it works
                        howItWorksSection
                    }
                    .padding()
                }
            }
            .navigationTitle("CardMatch")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView(viewModel: recommendationViewModel)
            }
            .fullScreenCover(isPresented: $showingCamera) {
                CameraView(
                    viewModel: cameraViewModel,
                    onCapture: handleCapturedImage
                )
            }
            .onChange(of: selectedPhotoItem) { _, newValue in
                Task {
                    await cameraViewModel.handleSelectedPhoto(newValue)
                    if let image = cameraViewModel.capturedImage {
                        await handleCapturedImage(image)
                    }
                }
            }
            .navigationDestination(isPresented: $navigateToResults) {
                RecommendationsView(viewModel: recommendationViewModel)
            }
        }
    }

    // MARK: - Header Section

    private var headerSection: some View {
        VStack(spacing: 8) {
            Text("Find the Best Card")
                .font(.title)
                .fontWeight(.bold)

            Text("Snap a photo of any product to get personalized credit card recommendations")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top)
    }

    // MARK: - Scan Card

    private var scanCard: some View {
        VStack(spacing: 20) {
            // Camera button
            Button {
                if cameraViewModel.isCameraAuthorized {
                    showingCamera = true
                } else {
                    cameraViewModel.checkCameraAuthorization()
                }
            } label: {
                VStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(Constants.Colors.primary.opacity(0.1))
                            .frame(width: 100, height: 100)

                        Image(systemName: "camera.fill")
                            .font(.system(size: 40))
                            .foregroundColor(Constants.Colors.primary)
                    }

                    Text("Scan Product")
                        .font(.headline)
                        .foregroundColor(.primary)

                    Text("Take a photo to identify")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
            }

            Divider()

            // Photo picker
            PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                HStack {
                    Image(systemName: "photo.on.rectangle")
                        .foregroundColor(Constants.Colors.primary)

                    Text("Choose from Library")
                        .foregroundColor(.primary)

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
            }
        }
        .cardStyle()
    }

    // MARK: - Saved Cards Section

    private var savedCardsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Saved Cards")
                    .font(.headline)

                Spacer()

                Button("See All") {
                    // Navigate to saved cards
                }
                .font(.subheadline)
                .foregroundColor(Constants.Colors.primary)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(recommendationViewModel.savedCards.prefix(5)) { card in
                        CreditCardView(card: card, rank: nil, isCompact: true)
                            .frame(width: 180)
                    }
                }
            }
        }
    }

    // MARK: - How It Works

    private var howItWorksSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("How It Works")
                .font(.headline)

            VStack(spacing: 12) {
                StepRow(number: 1, title: "Scan", description: "Take a photo of the product you want to buy", icon: "camera")
                StepRow(number: 2, title: "Analyze", description: "AI identifies the product and price", icon: "cpu")
                StepRow(number: 3, title: "Recommend", description: "Get the best credit cards for your purchase", icon: "creditcard")
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(Constants.Layout.cornerRadius)
    }

    // MARK: - Handle Capture

    private func handleCapturedImage(_ image: UIImage) async {
        showingCamera = false
        await recommendationViewModel.processImage(image)
        navigateToResults = true
    }
}

// MARK: - Step Row

struct StepRow: View {
    let number: Int
    let title: String
    let description: String
    let icon: String

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Constants.Colors.primary.opacity(0.1))
                    .frame(width: 44, height: 44)

                Image(systemName: icon)
                    .foregroundColor(Constants.Colors.primary)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)

                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
    }
}

// MARK: - Settings View

struct SettingsView: View {
    @ObservedObject var viewModel: RecommendationViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var apiKey: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("API Configuration") {
                    SecureField("Claude API Key", text: $apiKey)
                        .textContentType(.password)

                    if !apiKey.isEmpty {
                        Button("Save API Key") {
                            viewModel.setAPIKey(apiKey)
                            HapticFeedback.success()
                        }
                        .foregroundColor(Constants.Colors.primary)
                    }

                    if viewModel.hasAPIKey {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("API Key configured")
                                .foregroundColor(.secondary)
                        }
                    }
                }

                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                apiKey = Constants.API.claudeAPIKey
            }
        }
    }
}

// MARK: - Preview

#Preview {
    HomeView()
}
