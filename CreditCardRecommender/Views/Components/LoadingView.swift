import SwiftUI

struct LoadingView: View {
    let state: LoadingState

    var body: some View {
        VStack(spacing: 24) {
            // Animated icon
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 4)
                    .frame(width: 80, height: 80)

                Circle()
                    .trim(from: 0, to: 0.7)
                    .stroke(
                        LinearGradient(
                            colors: [Constants.Colors.primary, Constants.Colors.secondary],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 4, lineCap: .round)
                    )
                    .frame(width: 80, height: 80)
                    .rotationEffect(.degrees(isAnimating ? 360 : 0))

                Image(systemName: iconName)
                    .font(.title)
                    .foregroundColor(Constants.Colors.primary)
            }

            VStack(spacing: 8) {
                Text(state.message)
                    .font(.headline)
                    .foregroundColor(.primary)

                if state.isLoading {
                    Text(subtitleText)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(40)
        .background(Color(.systemBackground))
        .cornerRadius(Constants.Layout.cornerRadius)
        .shadow(color: .black.opacity(0.1), radius: 20, x: 0, y: 10)
        .onAppear {
            withAnimation(.linear(duration: 1).repeatForever(autoreverses: false)) {
                isAnimating = true
            }
        }
    }

    @State private var isAnimating = false

    private var iconName: String {
        switch state {
        case .recognizingProduct:
            return "camera.viewfinder"
        case .fetchingRecommendations:
            return "creditcard"
        case .completed:
            return "checkmark.circle.fill"
        case .error:
            return "exclamationmark.triangle.fill"
        default:
            return "circle"
        }
    }

    private var subtitleText: String {
        switch state {
        case .recognizingProduct:
            return "Using AI to identify your product"
        case .fetchingRecommendations:
            return "Analyzing the best credit cards"
        default:
            return ""
        }
    }
}

// MARK: - Skeleton Loading

struct SkeletonCardView: View {
    @State private var isAnimating = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header skeleton
            HStack {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 100, height: 16)

                Spacer()

                Circle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 32, height: 32)
            }

            // Title skeleton
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.gray.opacity(0.3))
                .frame(height: 24)

            // Description skeleton
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.gray.opacity(0.3))
                .frame(height: 16)
                .frame(maxWidth: .infinity, alignment: .leading)

            Spacer()

            // Bottom section
            HStack {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 80, height: 20)

                Spacer()

                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 60, height: 20)
            }
        }
        .padding(16)
        .aspectRatio(Constants.Layout.cardAspectRatio, contentMode: .fit)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(Constants.Layout.cardCornerRadius)
        .shimmer()
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 40) {
        LoadingView(state: .recognizingProduct)

        SkeletonCardView()
            .frame(height: 200)
            .padding()
    }
}
