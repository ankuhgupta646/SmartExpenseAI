//
//  GeminiResponse.swift
//  SmartExpenseAI
//
//  Created by Ankush Gupta on 05/12/26.
//



import Foundation

struct GeminiResponse: Decodable {

    struct Candidate: Decodable {

        struct Content: Decodable {

            struct Part: Decodable {
                let text: String?
            }

            let parts: [Part]
        }

        let content: Content
    }

    let candidates: [Candidate]
}

enum GeminiError: LocalizedError {
    case missingAPIKey
    case invalidURL
    case invalidResponse
    case noResponse

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "Gemini API key is missing."
        case .invalidURL:
            return "Invalid Gemini API URL."
        case .invalidResponse:
            return "Gemini returned an invalid response."
        case .noResponse:
            return "Gemini did not return any text."
        }
    }
}

final class GeminiService {

    private let apiKey: String
    // MARK: - Gemini Model Configuration
    // Model used for AI-powered expense insights.
    private let modelName = "gemini-flash-lite-latest"

    init() {
        // MARK: - Gemini API Configuration
        // Add your Gemini API key locally for testing.
        self.apiKey = ""
//        Bundle.main.object(
//            forInfoDictionaryKey: "GEMINI_API_KEY"
//        ) as? String ?? ""
    }

    func generateResponse(prompt: String) async throws -> String {

        guard !apiKey.isEmpty else {
            throw GeminiError.missingAPIKey
        }

        let urlString =
        "https://generativelanguage.googleapis.com/v1beta/models/\(modelName):generateContent"

        guard let url = URL(string: urlString) else {
            throw GeminiError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )

        request.setValue(
            apiKey,
            forHTTPHeaderField: "x-goog-api-key"
        )

        let body: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        ["text": prompt]
                    ]
                ]
            ]
        ]

        request.httpBody = try JSONSerialization.data(
            withJSONObject: body
        )

        let (data, response) = try await URLSession.shared.data(
            for: request
        )

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw GeminiError.invalidResponse
        }

        let result = try JSONDecoder().decode(
            GeminiResponse.self,
            from: data
        )

        guard let text = result.candidates.first?
            .content.parts.compactMap({ $0.text }).first else {
            throw GeminiError.noResponse
        }

        return text
    }
}
