import Foundation
import Combine

// Portfolio sample: this file models the core flows documented in this archive.
// It is not the original production source code for the FalaComigo application.

enum CommunicationMode: String, CaseIterable, Identifiable {
    case voiceInput = "Voice input"
    case librasAvatar = "Libras avatar"
    case textToSpeech = "Text to speech"
    case accessibleLocations = "Accessible locations"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .voiceInput: "Speak your message"
        case .librasAvatar: "See it in Libras"
        case .textToSpeech: "Listen to the message"
        case .accessibleLocations: "Find accessible places"
        }
    }

    var accessibilityHint: String {
        switch self {
        case .voiceInput: "Converts a spoken phrase into text."
        case .librasAvatar: "Sends written content to a Libras avatar provider."
        case .textToSpeech: "Reads written content aloud."
        case .accessibleLocations: "Shows nearby locations with accessibility information."
        }
    }
}

struct CommunicationRequest: Identifiable {
    let id = UUID()
    let message: String
    let mode: CommunicationMode
    let createdAt: Date

    init(message: String, mode: CommunicationMode, createdAt: Date = .now) {
        self.message = message.trimmingCharacters(in: .whitespacesAndNewlines)
        self.mode = mode
        self.createdAt = createdAt
    }

    var isValid: Bool {
        !message.isEmpty
    }
}

protocol LibrasAvatarProviding {
    func avatarURL(for message: String) async throws -> URL
}

@MainActor
final class CommunicationViewModel: ObservableObject {
    @Published private(set) var request: CommunicationRequest?
    @Published private(set) var feedbackMessage = ""

    func prepare(message: String, mode: CommunicationMode) {
        let newRequest = CommunicationRequest(message: message, mode: mode)
        guard newRequest.isValid else {
            feedbackMessage = "Enter or speak a message before continuing."
            return
        }

        request = newRequest
        feedbackMessage = mode.accessibilityHint
    }
}
