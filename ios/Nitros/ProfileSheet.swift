import SwiftUI

struct ProfileNavItem: Identifiable {
    let id: String
    let icon: IconKey
    let label: String
}

struct ProfileSheet: View {
    @ObservedObject var store: AppStore
    let target: ProfileTarget
    var onClose: () -> Void
    var onBanner: () -> Void
    var onMessage: (DirectMessage) -> Void

    @State private var editing = false
    @State private var tab = "Main"
    @State private var badgesText = ""
    @State private var noteDraft = ""
    @State private var noteOpen = false

    private let navItems: [ProfileNavItem] = [
        ProfileNavItem(id: "quests", icon: .flag, label: "Quests"),
        ProfileNavItem(id: "shop", icon: .shop, label: "Shop"),
        ProfileNavItem(id: "nitro", icon: .nitro, label: "Nitro"),
        ProfileNavItem(id: "settings", icon: .gear, label: "Settings"),
    ]

    private var isMe: Bool { target.kind == .me }
    private var displayName: String { isMe ? store.profile.name : target.name }
    private var subtitle: String { isMe ? store.profile.pronouns : "evefairy" }
    private var bannerColor: String { isMe ? store.profile.bannerColor : "#4a3f3a" }
    private var bannerFile: String? { isMe ? store.profile.bannerImage : nil }
    private var quote: String { isMe ? store.profile.about : "🎀 Reason for the season 🎀" }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(Palette.surface)
    }

    var body: some View {
        VStack(spacing: 0) {
            bannerHeader
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    avatarBlock
                    identity
                    actionRow
                    tabsRow
                    if editing && isMe {
                        editor
                    } else {
                        details
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 30)
            }
        }
        .background(Palette.panel)
        .onAppear {
            badgesText = store.profile.badges.joined(separator: " ")
        }
        .alert("Note", isPresented: $noteOpen) {
            TextField("Note for \(target.name)", text: $noteDraft)
            Button("Save") {
                store.setNote(noteDraft, for: target.name)
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    // MARK: - Header

    private var bannerHeader: some View {
        ZStack(alignment: .top) {
            BannerArtView(colorHex: bannerColor, file: bannerFile)
                .frame(height: 120)
                .frame(maxWidth: .infinity)
                .clipped()
            HStack {
                CircleIconButton(key: .close, action: onClose)
                Spacer()
                CircleIconButton(key: .more) {
                    if isMe {
                        onBanner()
                    } else {
                        store.showToast("Profile menu — demo action")
                    }
                }
            }
            .padding(12)
        }
        .frame(height: 120)
    }

    private var avatarBlock: some View {
        HStack(alignment: .top) {
            ZStack(alignment: .bottomTrailing) {
                AvatarView(emoji: target.avatar,
                           colors: target.colors,
                           size: 78,
                           corner: 39)
                StatusDot(online: true, size: 16)
                    .offset(x: 3, y: 3)
            }
            QuotePill(text: quote)
                .padding(.bottom, 6)
        }
        .offset(y: -34)
        .padding(.bottom, -30)
    }

    private var identity: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(displayName)
                .font(target.fancy
                      ? .system(size: 22, weight: .bold, design: .serif)
                      : .system(size: 22, weight: .bold))
                .foregroundStyle(Palette.text)
            Text(subtitle)
                .font(.system(size: 13))
                .foregroundStyle(Palette.textMuted)
            if isMe && !store.profile.tag.isEmpty {
                Text(store.profile.tag)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Palette.text)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(Palette.surface))
                    .padding(.top, 2)
            }
            if !isMe {
                HStack(spacing: 6) {
                    ForEach(Seed.defaultProfile.badges, id: \.self) { badge in
                        Text(badge)
                            .font(.system(size: 13))
                            .frame(width: 24, height: 24)
                            .background(Circle().fill(Palette.surface))
                    }
                }
                .padding(.top, 2)
            }
        }
    }

    @ViewBuilder
    private var actionRow: some View {
        if isMe {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) { editing.toggle() }
            } label: {
                HStack(spacing: 8) {
                    IconView(key: .pencil, size: 14)
                    Text(editing ? "Editing…" : "Edit Profile")
                        .font(.system(size: 15, weight: .semibold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 42)
                .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Palette.accent))
            }
            .buttonStyle(.plain)
        } else {
            HStack(spacing: 10) {
                Button {
                    store.showToast("Friend request sent to \(target.name)")
                } label: {
                    HStack(spacing: 8) {
                        IconView(key: .personAdd, size: 16)
                        Text("Add Friend")
                            .font(.system(size: 15, weight: .semibold))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 42)
                    .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Palette.accent))
                }
                .buttonStyle(.plain)

                if let message = target.dm {
                    iconAction(.chat) {
                        onMessage(message)
                    }
                    iconAction(.phone) {
                        store.showToast("Calling \(target.name) — demo action")
                    }
                }
            }
        }
    }

    private func iconAction(_ icon: IconKey, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            IconView(key: icon, size: 18)
                .foregroundStyle(Palette.text)
                .frame(width: 42, height: 42)
                .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Palette.surface))
        }
        .buttonStyle(.plain)
    }

    private var tabsRow: some View {
        HStack(spacing: 0) {
            ForEach(["Main", "Activity", "Wishlist"], id: \.self) { name in
                Button {
                    tab = name
                    if name != "Main" {
                        store.showToast("\(name) tab — demo content")
                    }
                } label: {
                    VStack(spacing: 6) {
                        Text(name)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(tab == name ? Palette.text : Palette.textMuted)
                        Rectangle()
                            .fill(tab == name ? Palette.accent : Color.clear)
                            .frame(height: 2)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 4)
                }
                .buttonStyle(.plain)
            }
        }
        .background(SectionDivider(), alignment: .bottom)
    }

    // MARK: - Details

    private var details: some View {
        VStack(alignment: .leading, spacing: 12) {
            if isMe {
                HStack {
                    Text("Orbs Balance")
                        .font(.system(size: 14))
                        .foregroundStyle(Palette.textMuted)
                    Spacer()
                    HStack(spacing: 5) {
                        IconView(key: .orb, size: 15)
                            .foregroundStyle(Palette.text)
                        Text("\(store.profile.orbBalance)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Palette.text)
                    }
                }
                .padding(14)
                .background(cardBackground)
            }

            sectionTitle("Member Since")
            detailLine(.person, isMe ? store.profile.memberSince : target.memberSince)

            if isMe {
                sectionTitle("Connections")
                VStack(spacing: 0) {
                    ForEach(store.profile.connections) { connection in
                        HStack(spacing: 10) {
                            IconView(key: .link, size: 15)
                                .foregroundStyle(Palette.textMuted)
                            Text(connection.name)
                                .font(.system(size: 14))
                                .foregroundStyle(Palette.text)
                            Spacer(minLength: 0)
                            if connection.verified {
                                IconView(key: .check, size: 13)
                                    .foregroundStyle(Palette.greenBright)
                            }
                            IconView(key: .chevronRight, size: 11)
                                .foregroundStyle(Palette.textDim)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        if connection.id != store.profile.connections.last?.id {
                            SectionDivider()
                        }
                    }
                }
                .background(cardBackground)

                sectionTitle("Friends")
                HStack(spacing: 8) {
                    HStack(spacing: -6) {
                        ForEach(store.profile.friends, id: \.self) { face in
                            Text(face)
                                .font(.system(size: 15))
                                .frame(width: 30, height: 30)
                                .background(Circle().fill(Palette.surfaceLow))
                                .overlay(Circle().stroke(Palette.panel, lineWidth: 2))
                        }
                    }
                    Spacer(minLength: 0)
                    IconView(key: .chevronRight, size: 11)
                        .foregroundStyle(Palette.textDim)
                }
                .padding(14)
                .background(cardBackground)
            } else {
                sectionTitle("Note (only visible to you)")
                Button {
                    noteDraft = store.note(for: target.name)
                    noteOpen = true
                } label: {
                    HStack(spacing: 10) {
                        Text(store.note(for: target.name).isEmpty ? "Add a note" : store.note(for: target.name))
                            .font(.system(size: 14))
                            .foregroundStyle(Palette.text)
                            .lineLimit(2)
                        Spacer(minLength: 0)
                        IconView(key: .note, size: 15)
                            .foregroundStyle(Palette.textDim)
                    }
                    .padding(14)
                    .background(cardBackground)
                }
                .buttonStyle(.plain)
            }

            navRow
        }
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .bold))
            .foregroundStyle(Palette.textDim)
            .textCase(.uppercase)
            .padding(.top, 4)
    }

    private func detailLine(_ icon: IconKey, _ text: String) -> some View {
        HStack(spacing: 10) {
            IconView(key: icon, size: 15)
                .foregroundStyle(Palette.textMuted)
            Text(text)
                .font(.system(size: 14))
                .foregroundStyle(Palette.text)
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(cardBackground)
    }

    private var navRow: some View {
        HStack(spacing: 0) {
            ForEach(navItems) { item in
                Button {
                    store.showToast("\(item.label) — demo action")
                } label: {
                    VStack(spacing: 6) {
                        IconView(key: item.icon, size: 19)
                            .foregroundStyle(Palette.text)
                        Text(item.label)
                            .font(.system(size: 11))
                            .foregroundStyle(Palette.textMuted)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
                .buttonStyle(.plain)
            }
        }
        .background(cardBackground)
        .padding(.top, 4)
    }

    // MARK: - Editor

    private var editor: some View {
        VStack(alignment: .leading, spacing: 12) {
            editorField("Display name", text: $store.profile.name)
            editorField("Tag", text: $store.profile.tag)
            editorField("Pronouns / subtitle", text: $store.profile.pronouns)
            editorField("About me / quote", text: $store.profile.about)
            editorField("Member since", text: $store.profile.memberSince)
            editorField("Badges (space separated)", text: $badgesText)
                .onChange(of: badgesText) { value in
                    store.profile.badges = value.split(separator: " ").map(String.init)
                }

            Button {
                store.profile.badges = badgesText.split(separator: " ").map(String.init)
                store.save()
                withAnimation(.easeInOut(duration: 0.2)) { editing = false }
                store.showToast("Profile saved")
            } label: {
                HStack(spacing: 8) {
                    IconView(key: .check, size: 14)
                    Text("Done")
                        .font(.system(size: 15, weight: .semibold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Palette.green))
            }
            .buttonStyle(.plain)
        }
    }

    private func editorField(_ label: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Palette.textDim)
                .textCase(.uppercase)
            TextField(label, text: text)
                .font(.system(size: 15))
                .foregroundStyle(Palette.text)
                .padding(.horizontal, 12)
                .frame(height: 40)
                .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Palette.surface))
        }
    }
}

struct QuotePill: View {
    let text: String

    var body: some View {
        HStack(spacing: 6) {
            IconView(key: .plus, size: 10)
                .foregroundStyle(Palette.textMuted)
            Text(text)
                .font(.system(size: 12))
                .foregroundStyle(Palette.text)
                .lineLimit(2)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(Capsule().fill(Palette.surface))
        .overlay(Capsule().strokeBorder(Color.white.opacity(0.06), lineWidth: 1))
    }
}
