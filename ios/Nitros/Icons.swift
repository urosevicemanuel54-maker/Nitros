import SwiftUI

/// The interface icons, drawn with SF Symbols — the iOS counterpart of the
/// SVG set the web version uses.
enum IconKey: String, Hashable {
    case search
    case chevronDown
    case chevronRight
    case chevronLeft
    case plus
    case close
    case more
    case hashtag
    case megaphone
    case list
    case star
    case person
    case personAdd
    case info
    case phone
    case video
    case microphone
    case send
    case gift
    case emoji
    case chat
    case bell
    case pencil
    case note
    case flag
    case shop
    case nitro
    case gear
    case orb
    case link
    case check
    case image

    var symbol: String {
        switch self {
        case .search: return "magnifyingglass"
        case .chevronDown: return "chevron.down"
        case .chevronRight: return "chevron.right"
        case .chevronLeft: return "chevron.left"
        case .plus: return "plus"
        case .close: return "xmark"
        case .more: return "ellipsis"
        case .hashtag: return "number"
        case .megaphone: return "megaphone.fill"
        case .list: return "list.bullet"
        case .star: return "star.fill"
        case .person: return "person.fill"
        case .personAdd: return "person.badge.plus"
        case .info: return "info.circle"
        case .phone: return "phone.fill"
        case .video: return "video.fill"
        case .microphone: return "mic.fill"
        case .send: return "paperplane.fill"
        case .gift: return "gift"
        case .emoji: return "face.smiling"
        case .chat: return "bubble.left.fill"
        case .bell: return "bell.fill"
        case .pencil: return "square.and.pencil"
        case .note: return "note.text"
        case .flag: return "flag.fill"
        case .shop: return "bag.fill"
        case .nitro: return "sparkles"
        case .gear: return "gearshape.fill"
        case .orb: return "circle.hexagongrid.fill"
        case .link: return "link"
        case .check: return "checkmark"
        case .image: return "photo.fill"
        }
    }
}

struct IconView: View {
    let key: IconKey
    var size: CGFloat = 18
    var weight: Font.Weight = .semibold

    var body: some View {
        Image(systemName: key.symbol)
            .font(.system(size: size, weight: weight))
    }
}
