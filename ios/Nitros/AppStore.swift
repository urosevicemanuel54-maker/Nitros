import Foundation
import SwiftUI

struct AppState: Codable {
    var profile: Profile
    var conversations: [String: [ChatMessage]]
    var notes: [String: String]
}

/// The simple local database: everything is JSON in UserDefaults, so profile
/// edits, notes and sent messages survive relaunching the app.
final class AppStore: ObservableObject {
    @Published var profile: Profile
    @Published var conversations: [String: [ChatMessage]]
    @Published var notes: [String: String]
    @Published var toast: String?

    private static let storageKey = "nitros.ios.state.v1"
    private var toastReset: DispatchWorkItem?

    init() {
        if let data = UserDefaults.standard.data(forKey: AppStore.storageKey),
           let state = try? JSONDecoder().decode(AppState.self, from: data) {
            profile = state.profile
            conversations = state.conversations
            notes = state.notes
        } else {
            profile = Seed.defaultProfile
            conversations = Seed.defaultConversations
            notes = [:]
        }
    }

    func save() {
        let state = AppState(profile: profile,
                             conversations: conversations,
                             notes: notes)
        guard let data = try? JSONEncoder().encode(state) else { return }
        UserDefaults.standard.set(data, forKey: AppStore.storageKey)
    }

    func messages(for target: ChatTarget) -> [ChatMessage] {
        if let stored = conversations[target.key] { return stored }
        if target.kind == .channel {
            return [
                ChatMessage(kind: .text,
                            author: profile.name,
                            tag: profile.tag,
                            time: "Today at 5:26 AM",
                            text: "This is the start of the #\(target.channelName) channel.",
                            avatar: "🦊",
                            colors: ["#5a2a7a", "#b44fd6"]),
            ]
        }
        return []
    }

    func preview(for directMessage: DirectMessage) -> String {
        guard let list = conversations[directMessage.name],
              let last = list.last,
              last.kind == .text else {
            return directMessage.preview
        }
        let author = last.author.split(separator: " ").first.map(String.init) ?? "You"
        return "\(author): \(last.text.replacingOccurrences(of: "\n", with: " "))"
    }

    func send(_ text: String, to target: ChatTarget) {
        let trimmed = text.trimmedText
        guard !trimmed.isEmpty else { return }
        var list = conversations[target.key] ?? messages(for: target)
        list.append(ChatMessage(kind: .text,
                                author: profile.name.isEmpty ? "Mane" : profile.name,
                                tag: profile.tag.isEmpty ? nil : profile.tag,
                                time: "Today at 5:26 AM",
                                text: trimmed,
                                avatar: "🦊",
                                colors: ["#5a2a7a", "#b44fd6"]))
        conversations[target.key] = list
        save()
    }

    func note(for name: String) -> String {
        notes[name] ?? ""
    }

    func setNote(_ value: String, for name: String) {
        notes[name] = value
        save()
    }

    func applyBanner(image: String?) {
        profile.bannerImage = image
        save()
    }

    func applyBannerColor(_ hex: String) {
        profile.bannerColor = hex
        profile.bannerImage = nil
        save()
    }

    func showToast(_ message: String) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
            toast = message
        }
        toastReset?.cancel()
        let work = DispatchWorkItem { [weak self] in
            withAnimation(.easeOut(duration: 0.25)) {
                self?.toast = nil
            }
        }
        toastReset = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2, execute: work)
    }
}
