import Foundation

// MARK: - Channels

enum ChannelIcon: String, Codable, Hashable {
    case note
    case megaphone
    case hashtag

    var key: IconKey {
        switch self {
        case .note: return .note
        case .megaphone: return .megaphone
        case .hashtag: return .hashtag
        }
    }
}

struct Channel: Identifiable, Codable, Hashable {
    let name: String
    let icon: ChannelIcon

    var id: String { name }
}

// MARK: - Server rail

struct ServerItem: Identifiable, Hashable {
    enum Kind: Hashable {
        case home
        case server
        case divider
    }

    enum Label: Hashable {
        case emoji
        case initials
    }

    let id: String
    let glyph: String
    let badge: Int?
    let kind: Kind
    let label: Label
    let isOnline: Bool

    init(_ id: String,
         glyph: String = "",
         badge: Int? = nil,
         kind: Kind = .server,
         label: Label = .emoji,
         isOnline: Bool = false) {
        self.id = id
        self.glyph = glyph
        self.badge = badge
        self.kind = kind
        self.label = label
        self.isOnline = isOnline
    }
}

// MARK: - Messages

enum MessageKind: String, Codable, Hashable {
    case sticker
    case system
    case text
}

struct ChatMessage: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var kind: MessageKind = .text
    var author: String = ""
    var tag: String?
    var time: String = ""
    var text: String = ""
    var avatar: String?
    var colors: [String]?
    var fancy: Bool = false
}

// MARK: - Direct messages

struct DirectMessage: Identifiable, Codable, Hashable {
    let name: String
    let avatar: String
    let colors: [String]
    let preview: String
    let time: String
    var online: Bool = false
    var fancy: Bool = false

    var id: String { name }
    var shortName: String { name.split(separator: " ").first.map(String.init) ?? name }
}

// MARK: - Profile

struct Connection: Identifiable, Codable, Hashable {
    let name: String
    var verified: Bool = true

    var id: String { name }
}

struct Profile: Codable, Hashable {
    var name: String
    var tag: String
    var status: String
    var pronouns: String
    var about: String
    var memberSince: String
    var badges: [String]
    var friends: [String]
    var connections: [Connection]
    var orbBalance: Int
    var bannerColor: String
    var bannerImage: String?
}

// MARK: - A conversation the chat screen can show

struct ChatTarget: Identifiable, Hashable {
    enum Kind: Hashable {
        case directMessage
        case channel
    }

    let kind: Kind
    let key: String
    let title: String
    let avatar: String
    let channelIcon: ChannelIcon?
    let colors: [String]
    let fancy: Bool
    let subtitle: String

    var id: String { key }

    var channelName: String {
        title.replacingOccurrences(of: "# ", with: "")
    }

    static func dm(_ message: DirectMessage) -> ChatTarget {
        ChatTarget(kind: .directMessage,
                   key: message.name,
                   title: message.name,
                   avatar: message.avatar,
                   channelIcon: nil,
                   colors: message.colors,
                   fancy: message.fancy,
                   subtitle: "evefairy")
    }

    static func channel(_ channel: Channel) -> ChatTarget {
        ChatTarget(kind: .channel,
                   key: "# \(channel.name)",
                   title: "# \(channel.name)",
                   avatar: channel.icon.rawValue,
                   channelIcon: channel.icon,
                   colors: ["#4e5058", "#2b2d31"],
                   fancy: false,
                   subtitle: "Discord channel")
    }
}

// MARK: - Whose profile the sheet shows

struct ProfileTarget: Identifiable, Hashable {
    enum Kind: Hashable {
        case me
        case other
    }

    let kind: Kind
    let name: String
    let avatar: String
    let colors: [String]
    let fancy: Bool
    let memberSince: String
    let dm: DirectMessage?

    var id: String { kind == .me ? "me" : name }

    static func me() -> ProfileTarget {
        ProfileTarget(kind: .me,
                      name: "Mane",
                      avatar: "🦊",
                      colors: ["#5a2a7a", "#b44fd6"],
                      fancy: false,
                      memberSince: "Nov 13, 2024",
                      dm: nil)
    }

    static func other(_ message: DirectMessage) -> ProfileTarget {
        ProfileTarget(kind: .other,
                      name: message.name,
                      avatar: message.avatar,
                      colors: message.colors,
                      fancy: message.fancy,
                      memberSince: "Oct 23, 2026",
                      dm: message)
    }

    static func chat(_ target: ChatTarget) -> ProfileTarget {
        ProfileTarget(kind: .other,
                      name: target.title,
                      avatar: target.avatar,
                      colors: target.colors,
                      fancy: target.fancy,
                      memberSince: "Oct 23, 2026",
                      dm: nil)
    }
}

// MARK: - Seed data (mirrors the web app)

enum Seed {
    static let serverName = "Rokori | 2016-2026"
    static let memberLine = "157,337 Members"

    static let servers: [ServerItem] = [
        ServerItem("home", glyph: "💬", kind: .home),
        ServerItem("turtle", glyph: "🐢", badge: 1),
        ServerItem("diamond", glyph: "🔷", badge: 1),
        ServerItem("swords", glyph: "⚔️"),
        ServerItem("planet", glyph: "🪐"),
        ServerItem("smile", glyph: "🙂", badge: 1),
        ServerItem("car", glyph: "🏎️", badge: 3),
        ServerItem("divider-1", kind: .divider),
        ServerItem("n", glyph: "N", label: .initials),
        ServerItem("reaper", glyph: "☠️"),
        ServerItem("ncs", glyph: "NCS", badge: 1, label: .initials),
        ServerItem("cat", glyph: "🐈"),
        ServerItem("bunny", glyph: "🐰", badge: 415),
        ServerItem("wolf", glyph: "🐺", badge: 1, isOnline: true),
    ]

    static let channels: [Channel] = [
        Channel(name: "rules", icon: .note),
        Channel(name: "news", icon: .megaphone),
        Channel(name: "codes", icon: .megaphone),
        Channel(name: "donate", icon: .hashtag),
        Channel(name: "giveaways", icon: .megaphone),
        Channel(name: "teasers", icon: .megaphone),
        Channel(name: "updates", icon: .megaphone),
        Channel(name: "item-drops", icon: .megaphone),
        Channel(name: "item-drop-proof", icon: .hashtag),
        Channel(name: "photos", icon: .megaphone),
        Channel(name: "general", icon: .hashtag),
        Channel(name: "support", icon: .hashtag),
    ]

    static let directMessages: [DirectMessage] = [
        DirectMessage(name: "TRSRock", avatar: "👨‍🚀", colors: ["#7d5145", "#3a2622"], preview: "You: https://discord.gg/JVFtfRqhd", time: "5d"),
        DirectMessage(name: "kale 🌽", avatar: "🌽", colors: ["#6d7f3d", "#2f3820"], preview: "You: https://discord.gg/JVFtfRqhd", time: "5d"),
        DirectMessage(name: "Ticket King", avatar: "🎫", colors: ["#6b5424", "#2d2412"], preview: "/help | ticketing.xyz", time: "5d", online: true),
        DirectMessage(name: "Nearlyenough", avatar: "🧑", colors: ["#4b6079", "#252f3b"], preview: "Nearlyenough: Yup", time: "5d"),
        DirectMessage(name: "Appy", avatar: "📋", colors: ["#3b7d78", "#1d3c3a"], preview: "Appy: Support Staff", time: "20d", online: true),
        DirectMessage(name: "Carl-bot", avatar: "🤖", colors: ["#4a5069", "#232636"], preview: "Carl-bot: TO GET EARLY ACCESS TO FILE", time: "20d", online: true),
        DirectMessage(name: "Dyno", avatar: "💙", colors: ["#355ca8", "#1b2d54"], preview: "Dyno: ✨ Chào mừng bạn tới với SUPPORT...", time: "24d", online: true),
        DirectMessage(name: "🎀 Berry 🎀", avatar: "🐱", colors: ["#5d5f66", "#35363c"], preview: "You: U?", time: "1mo", fancy: true),
        DirectMessage(name: "Hecker (Accept friend request)", avatar: "🦁", colors: ["#7a6337", "#312819"], preview: "You: Mb didn’t see it", time: "1mo"),
        DirectMessage(name: "Gaius Blue", avatar: "🔵", colors: ["#355a83", "#1a2c40"], preview: "Gaius Blue: NOTE: Your message has been de...", time: "1mo"),
        DirectMessage(name: "Marvin's Folder Bot", avatar: "📁", colors: ["#5d6b7d", "#2b323b"], preview: "gg/marvinsfolder", time: "1mo"),
        DirectMessage(name: "Mane 🔥hell", avatar: "🦊", colors: ["#5a2a7a", "#b44fd6"], preview: "You: Wsp", time: "1mo", online: true),
    ]

    static let defaultProfile = Profile(
        name: "Mane",
        tag: "🔥hell",
        status: "Online",
        pronouns: "2aoma · He/him",
        about: "What have you been reading?",
        badges: ["🔥", "🌿", "⚙️", "💠"],
        friends: ["🧑‍🚀", "🌽", "🎫", "🐱", "🦁"],
        connections: [
            Connection(name: "Mane01733", verified: true),
            Connection(name: "Emanuel Urosevic", verified: true),
        ],
        orbBalance: 130,
        bannerColor: "#413737",
        bannerImage: nil
    )

    static let defaultConversations: [String: [ChatMessage]] = [
        "🎀 Berry 🎀": [
            ChatMessage(kind: .sticker),
            ChatMessage(kind: .text, author: "Mane", tag: "🔥hell", time: "27/10/2026, 10:06 am", text: "Wsp", avatar: "🦊", colors: ["#5a2a7a", "#b44fd6"]),
            ChatMessage(kind: .text, author: "🎀 Berry 🎀", tag: nil, time: "27/10/2026, 10:06 am", text: "noth much\nage from?", avatar: "🐱", colors: ["#5d5f66", "#35363c"], fancy: true),
            ChatMessage(kind: .text, author: "Mane", tag: "🔥hell", time: "27/10/2026, 10:06 am", text: "Im 15 serbia\nU?", avatar: "🦊", colors: ["#5a2a7a", "#b44fd6"]),
        ],
    ]
}
