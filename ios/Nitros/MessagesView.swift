import SwiftUI

struct MessagesView: View {
    @ObservedObject var store: AppStore
    var onOpenChat: (ChatTarget) -> Void
    var onProfile: (ProfileTarget) -> Void

    @State private var query = ""
    @State private var searchOpen = false
    @State private var selected = "Ticket King"

    private var friends: [DirectMessage] {
        Array(Seed.directMessages.prefix(8))
    }

    private var filtered: [DirectMessage] {
        let needle = query.trimmedText.lowercased()
        guard !needle.isEmpty else { return Seed.directMessages }
        return Seed.directMessages.filter {
            $0.name.lowercased().contains(needle) || store.preview(for: $0).lowercased().contains(needle)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 12) {
                    header
                    if searchOpen {
                        searchField
                    }
                    carousel
                    SectionDivider()
                    dmList
                }
                .padding(.horizontal, 12)
                .padding(.top, 10)
                .padding(.bottom, 24)
            }

            UserBarView(store: store,
                        onProfile: { onProfile(.me()) },
                        onBell: { store.showToast("Notifications — demo action") })
        }
        .background(Palette.panel)
    }

    private var header: some View {
        HStack(spacing: 10) {
            Text("Messages")
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(Palette.text)
            Spacer(minLength: 0)
            HStack(spacing: 8) {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        searchOpen.toggle()
                        if !searchOpen { query = "" }
                    }
                } label: {
                    IconView(key: .search, size: 17)
                        .foregroundStyle(Palette.text)
                        .frame(width: 38, height: 38)
                        .background(Circle().fill(Palette.surfaceLow))
                }
                .buttonStyle(.plain)

                Button {
                    store.showToast("Add Friends — demo action")
                } label: {
                    HStack(spacing: 6) {
                        IconView(key: .personAdd, size: 15)
                        Text("Add Friends")
                            .font(.system(size: 13, weight: .semibold))
                    }
                    .foregroundStyle(Palette.text)
                    .padding(.horizontal, 12)
                    .frame(height: 38)
                    .background(Capsule().fill(Palette.surfaceLow))
                }
                .buttonStyle(.plain)

                Button {
                    store.showToast("New direct message — demo action")
                } label: {
                    IconView(key: .plus, size: 17)
                        .foregroundStyle(.white)
                        .frame(width: 38, height: 38)
                        .background(Circle().fill(Palette.accent))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            IconView(key: .search, size: 15)
                .foregroundStyle(Palette.textMuted)
            TextField("Search Messages", text: $query)
                .font(.system(size: 15))
                .foregroundStyle(Palette.text)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
        }
        .padding(.horizontal, 12)
        .frame(height: 38)
        .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Palette.surfaceLow))
        .transition(.opacity.combined(with: .move(edge: .top)))
    }

    private var carousel: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: 14) {
                ForEach(friends) { friend in
                    Button {
                        onOpenChat(.dm(friend))
                    } label: {
                        VStack(spacing: 6) {
                            ZStack(alignment: .bottomTrailing) {
                                AvatarView(emoji: friend.avatar,
                                           colors: friend.colors,
                                           size: 54,
                                           corner: 27)
                                if friend.online {
                                    StatusDot(online: true, size: 13)
                                }
                            }
                            Text(friend.shortName)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(Palette.textMuted)
                                .lineLimit(1)
                                .frame(width: 62)
                        }
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button("View Profile") { onProfile(.other(friend)) }
                    }
                }
            }
            .padding(.vertical, 4)
            .padding(.horizontal, 2)
        }
    }

    private var dmList: some View {
        VStack(spacing: 2) {
            ForEach(filtered) { message in
                dmRow(message)
            }
        }
    }

    private func dmRow(_ message: DirectMessage) -> some View {
        let isSelected = message.name == selected
        return HStack(spacing: 10) {
            Button {
                selected = message.name
                onOpenChat(.dm(message))
            } label: {
                HStack(spacing: 10) {
                    ZStack(alignment: .bottomTrailing) {
                        AvatarView(emoji: message.avatar,
                                   colors: message.colors,
                                   size: 44,
                                   corner: 22)
                        if message.online {
                            StatusDot(online: true, size: 12)
                        }
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(message.name)
                            .font(message.fancy
                                  ? .system(size: 14, weight: .semibold, design: .serif)
                                  : .system(size: 14, weight: .semibold))
                            .foregroundStyle(Palette.text)
                            .lineLimit(1)
                        Text(store.preview(for: message))
                            .font(.system(size: 12))
                            .foregroundStyle(Palette.textDim)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            VStack(spacing: 4) {
                Text(message.time)
                    .font(.system(size: 11))
                    .foregroundStyle(Palette.textDim)
                Button {
                    onProfile(.other(message))
                } label: {
                    IconView(key: .info, size: 15)
                        .foregroundStyle(Palette.textMuted)
                        .frame(width: 28, height: 22)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 7)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(isSelected ? Palette.surface : Color.clear)
        )
    }
}
