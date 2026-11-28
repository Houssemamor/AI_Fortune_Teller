import Foundation

// MARK: - Gemini response model (Codable as required by the lab sheet)
struct GeminiResponse: Codable {
    let candidates: [GeminiCandidate]?
}

struct GeminiCandidate: Codable {
    let content: GeminiContent?
}

struct GeminiContent: Codable {
    let parts: [GeminiPart]?
}

struct GeminiPart: Codable {
    let text: String?
}

private struct GeminiRequest: Codable {
    let contents: [GeminiContent]
}

enum AIServiceError: Error {
    case missingAPIKey
    case invalidResponse
    case emptyPrediction
}

// Uses URLSession and an async method as required by the lab sheet.
// The key is read from build settings or the process environment, never hardcoded.
struct AIService {
    private let apiKey: String = {
        if let configured = Bundle.main.infoDictionary?["GEMINI_API_KEY"] as? String,
           !configured.isEmpty,
           configured != "YOUR_GEMINI_API_KEY" {
            return configured
        }
        return ProcessInfo.processInfo.environment["GEMINI_API_KEY"] ?? ""
    }()

    func getFortune(language: FortuneLanguage) async throws -> String {
        guard !apiKey.isEmpty else {
            throw AIServiceError.missingAPIKey
        }

        let prompt = "Act as a funny fortune teller. Generate one short, absurd, funny prediction in \(language.promptName)."
        let requestBody = GeminiRequest(contents: [
            GeminiContent(parts: [GeminiPart(text: prompt)])
        ])

        let endpoint = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=\(apiKey)"
        guard let url = URL(string: endpoint) else {
            throw AIServiceError.invalidResponse
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse,
              (200..<300).contains(http.statusCode) else {
            throw AIServiceError.invalidResponse
        }

        let decoded = try JSONDecoder().decode(GeminiResponse.self, from: data)
        guard let text = decoded.candidates?.first?.content?.parts?.first?.text,
              !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw AIServiceError.emptyPrediction
        }
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
