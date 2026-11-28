import SwiftUI

// Languages requested by the lab sheet. rawValue is also the prompt language code.
enum FortuneLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case french = "fr"
    case spanish = "es"
    case arabic = "ar"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .english: return "English"
        case .french: return "Français"
        case .spanish: return "Español"
        case .arabic: return "العربية"
        }
    }

    var promptName: String {
        switch self {
        case .english: return "English"
        case .french: return "French"
        case .spanish: return "Spanish"
        case .arabic: return "Arabic"
        }
    }
}

struct ContentView: View {
    // State required by the lab: displayed prediction, loading flag and chosen language.
    @State private var fortune = ""
    @State private var isLoading = false
    @State private var selectedLanguage: FortuneLanguage = .english
    @State private var predictionID = UUID()

    private let service = AIService()

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.20, green: 0.05, blue: 0.38), .black],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 28) {
                Text("AI Fortune Teller")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)

                magicBall
                predictionView
                languagePicker
                predictButton
            }
            .padding(.horizontal, 24)
        }
    }

    // Pulsing radial-gradient ball; the pulse runs only while the API call is active.
    private var magicBall: some View {
        Circle()
            .fill(
                RadialGradient(
                    gradient: Gradient(colors: [.purple, .blue, .black]),
                    center: .center,
                    startRadius: 8,
                    endRadius: 130
                )
            )
            .frame(width: 240, height: 240)
            .shadow(color: .purple.opacity(0.8), radius: isLoading ? 40 : 18)
            .scaleEffect(isLoading ? 1.08 : 1.0)
            .animation(
                .easeInOut(duration: 1.1).repeatForever(autoreverses: true),
                value: isLoading
            )
            .overlay(
                Image(systemName: "sparkles")
                    .font(.system(size: 44))
                    .foregroundStyle(.white.opacity(0.7))
            )
    }

    // Empty before the first prediction; appears with combined opacity and scale animation.
    @ViewBuilder
    private var predictionView: some View {
        if !fortune.isEmpty {
            Text(fortune)
                .font(.title3)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .environment(\.layoutDirection, selectedLanguage == .arabic ? .rightToLeft : .leftToRight)
                .id(predictionID)
                .transition(.opacity.combined(with: .scale))
                .animation(.easeOut(duration: 0.45), value: fortune)
                .frame(minHeight: 90)
        } else {
            Text("")
                .frame(minHeight: 90)
        }
    }

    private var languagePicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(FortuneLanguage.allCases) { language in
                    Button {
                        selectedLanguage = language
                    } label: {
                        Text(language.label)
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                    }
                    .background(selectedLanguage == language ? Color.purple : Color.white.opacity(0.15))
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 4)
        }
        .frame(height: 44)
    }

    private var predictButton: some View {
        Button {
            Task { await predict() }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "wand.and.stars")
                Text("Predict My Future").bold()
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                LinearGradient(
                    colors: [.pink, .purple, .blue],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .shadow(color: .purple.opacity(0.5), radius: 12, y: 6)
        }
        .disabled(isLoading)
    }

    @MainActor
    private func predict() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let generated = try await service.getFortune(language: selectedLanguage)
            fortune = generated
            predictionID = UUID()
        } catch {
            fortune = "The magic ball is offline: \(error.localizedDescription)"
            predictionID = UUID()
        }
    }
}
