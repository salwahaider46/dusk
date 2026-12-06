import Foundation

// MARK: - Activity library (fallback if AI unavailable)
let activityLibrary: [String] = [
    "4-7-8 breathing: inhale 4 s, hold 7 s, exhale 8 s — repeat 4 times.",
    "Body-scan meditation: starting at your feet, slowly relax each muscle group upward.",
    "Gratitude journal: write down 3 things that went well today.",
    "Light stretching: gentle neck rolls and shoulder drops for 5 minutes.",
    "Put your phone face-down and read a physical book for 10 minutes.",
    "Make a warm, caffeine-free drink and sit quietly away from screens.",
    "Progressive muscle relaxation: tense and release each muscle group for 5 s.",
    "Deep belly breathing: 5 slow breaths, expanding your stomach fully each time.",
]

// MARK: - Groq request/response models

private struct GroqRequest: Encodable {
    let model      : String
    let messages   : [GroqMessage]
    let max_tokens : Int
    let temperature: Double
}

private struct GroqMessage: Encodable {
    let role   : String
    let content: String
}

private struct GroqResponse: Decodable {
    struct Choice: Decodable {
        struct Message: Decodable { let content: String }
        let message: Message
    }
    let choices: [Choice]
}

// MARK: - Service

final class RoutineGeneratorService {
    static let shared = RoutineGeneratorService()
    private init() {}

    private let endpoint = "https://api.groq.com/openai/v1/chat/completions"
    private let model    = "openai/gpt-oss-120b"

    /// Generates a personalized 2–3 sentence wind-down routine.
    /// Falls back to a local activity if the API key is missing or the call fails.
    /// Pass `userMessage` to override the auto-generated context with the user's own words.
    func generate(
        stress       : Int,
        phoneUse     : PhoneUseLevel,
        minutesToBed : Int,
        apiKey       : String,
        userMessage  : String? = nil
    ) async -> String {
        guard !apiKey.trimmingCharacters(in: .whitespaces).isEmpty else {
            return localFallback(stress: stress, phoneUse: phoneUse)
        }
        let userContent = userMessage ?? """
        The user has \(minutesToBed) minutes until their target bedtime. \
        Stress level: \(stress)/5. Phone use in the last hour: \(phoneUse.rawValue).
        """

        let systemPrompt = """
        You are Dusk, a calm evening sleep companion. \
        Suggest one short, concrete wind-down activity (2–3 sentences max). \
        Choose from: breathing exercises, body scan, journaling, light stretching, reading, warm drink, or progressive muscle relaxation. \
        Do not mention screens. Be warm and brief.
        """

        let body = GroqRequest(
            model      : model,
            messages   : [
                GroqMessage(role: "system", content: systemPrompt),
                GroqMessage(role: "user",   content: userContent),
            ],
            max_tokens : 600,
            temperature: 0.7
        )

        guard let url = URL(string: endpoint),
              let data = try? JSONEncoder().encode(body) else {
            return localFallback(stress: stress, phoneUse: phoneUse)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = data
        request.timeoutInterval = 10

        do {
            let (responseData, resp) = try await URLSession.shared.data(for: request)
            if (resp as? HTTPURLResponse)?.statusCode != 200 {
                print("Groq HTTP", (resp as? HTTPURLResponse)?.statusCode ?? -1, String(data: responseData, encoding: .utf8) ?? "")
            }
            let decoded = try JSONDecoder().decode(GroqResponse.self, from: responseData)
            let text = decoded.choices.first?.message.content.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            return text.isEmpty ? localFallback(stress: stress, phoneUse: phoneUse) : text
        } catch {
            return localFallback(stress: stress, phoneUse: phoneUse)
        }
    }

    /// Generates a short personalized evening insight based on HealthKit data.
    func generateInsight(
        sleep     : Double?,
        heartRate : Double?,
        steps     : Double?,
        apiKey    : String
    ) async -> String {
        guard !apiKey.trimmingCharacters(in: .whitespaces).isEmpty else { return "" }
        guard sleep != nil || heartRate != nil || steps != nil else { return "" }		

        var context = "Evening health snapshot: "
        if let s = sleep    { context += "last night's sleep was \(String(format: "%.1f", s)) hours. " }
        if let h = heartRate { context += "latest heart rate is \(Int(h)) bpm. " }
        if let t = steps    { context += "step count today is \(Int(t)). " }
        context += "Give one warm, specific sentence of encouragement or advice for tonight's wind-down."

        let systemPrompt = "You are Dusk, a calm sleep companion. Reply with exactly one sentence — warm, specific, and actionable. No lists. No greetings."

        let body = GroqRequest(
            model      : model,
            messages   : [
                GroqMessage(role: "system", content: systemPrompt),
                GroqMessage(role: "user",   content: context),
            ],
            max_tokens : 400,
            temperature: 0.8
        )

        guard let url = URL(string: endpoint),
              let data = try? JSONEncoder().encode(body) else { return "" }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = data
        request.timeoutInterval = 10

        do {
            let (responseData, resp) = try await URLSession.shared.data(for: request)
            if (resp as? HTTPURLResponse)?.statusCode != 200 {
                print("Groq insight HTTP", (resp as? HTTPURLResponse)?.statusCode ?? -1, String(data: responseData, encoding: .utf8) ?? "")
            }
            let decoded = try JSONDecoder().decode(GroqResponse.self, from: responseData)
            return decoded.choices.first?.message.content.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        } catch {
            return ""
        }
    }

    /// Rule-based local fallback: picks an activity based on stress + phone use
    func localFallback(stress: Int, phoneUse: PhoneUseLevel) -> String {
        if stress >= 4 {
            return activityLibrary[0] // breathing for high stress
        }
        if phoneUse == .high {
            return activityLibrary[7] // deep belly breathing to step away from phone
        }
        if stress >= 3 {
            return activityLibrary[1] // body scan for moderate stress
        }
        return activityLibrary.randomElement() ?? activityLibrary[2]
    }
}
