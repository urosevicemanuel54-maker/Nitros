import SwiftUI

struct AvatarView: View {
    let emoji: String
    let colors: [String]
    var size: CGFloat = 44
    var corner: CGFloat = 16
    var iconKey: IconKey? = nil

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .fill(LinearGradient(colors: colors.colorList,
                                     startPoint: .topLeading,
                                     endPoint: .bottomTrailing))
            if let iconKey {
                IconView(key: iconKey, size: size * 0.46)
                    .foregroundStyle(Palette.text)
            } else {
                Text(emoji)
                    .font(.system(size: size * 0.46))
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
    }
}

struct StatusDot: View {
    var online: Bool = true
    var size: CGFloat = 12

    var body: some View {
        Circle()
            .fill(online ? Palette.online : Palette.textDim)
            .frame(width: size, height: size)
            .overlay(Circle().stroke(Palette.panel, lineWidth: 2.5))
    }
}

struct SectionDivider: View {
    var body: some View {
        Rectangle()
            .fill(Palette.divider)
            .frame(height: 1)
    }
}

struct CircleIconButton: View {
    let key: IconKey
    var diameter: CGFloat = 30
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            IconView(key: key, size: diameter * 0.46)
                .foregroundStyle(Palette.text)
                .frame(width: diameter, height: diameter)
                .background(Circle().fill(Color.black.opacity(0.38)))
        }
        .buttonStyle(.plain)
    }
}

struct ToastView: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(Palette.text)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Palette.surfaceHigh.opacity(0.97))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.35), radius: 18, y: 8)
            .padding(.horizontal, 24)
    }
}

/// The bar above the server and DM lists — tap the avatar or name for your profile.
struct UserBarView: View {
    @ObservedObject var store: AppStore
    var onProfile: () -> Void
    var onBell: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Button(action: onProfile) {
                HStack(spacing: 10) {
                    ZStack(alignment: .bottomTrailing) {
                        AvatarView(emoji: "🦊",
                                   colors: ["#5a2a7a", "#b44fd6"],
                                   size: 36,
                                   corner: 12)
                        StatusDot(online: true, size: 11)
                            .offset(x: 2, y: 2)
                    }
                    VStack(alignment: .leading, spacing: 1) {
                        HStack(spacing: 4) {
                            Text(store.profile.name)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(Palette.text)
                            if !store.profile.tag.isEmpty {
                                Text(store.profile.tag)
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(Palette.textMuted)
                            }
                        }
                        Text(store.profile.status)
                            .font(.system(size: 12))
                            .foregroundStyle(Palette.textMuted)
                    }
                }
            }
            .buttonStyle(.plain)

            Spacer(minLength: 4)

            IconView(key: .chevronDown, size: 13)
                .foregroundStyle(Palette.textMuted)

            Button(action: onBell) {
                IconView(key: .bell, size: 18)
                    .foregroundStyle(Palette.textMuted)
                    .frame(width: 34, height: 34)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Palette.surfaceLow)
    }
}
