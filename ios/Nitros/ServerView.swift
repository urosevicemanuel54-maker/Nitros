import SwiftUI

struct ServerView: View {
    @ObservedObject var store: AppStore
    var onOpenChannel: (ChatTarget) -> Void
    var onProfile: () -> Void

    @State private var query = ""
    @State private var channelsOpen = true
    @State private var selectedChannel = "rules"

    private var filteredChannels: [Channel] {
        let needle = query.trimmedText.lowercased()
        guard !needle.isEmpty else { return Seed.channels }
        return Seed.channels.filter { $0.name.lowercased().contains(needle) }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    banner
                    VStack(alignment: .leading, spacing: 14) {
                        titleRow
                        memberLine
                        searchRow
                        boostRow
                        SectionDivider()
                        channelsRolesRow
                        SectionDivider()
                        categoryToggle
                        if channelsOpen {
                            channelList
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.top, 14)
                    .padding(.bottom, 26)
                }
            }

            UserBarView(store: store,
                        onProfile: onProfile,
                        onBell: { store.showToast("Notifications — demo action") })
        }
        .background(Palette.panel)
    }

    // MARK: - Pieces

    private var banner: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: "#4a2b5c"), Color(hex: "#7c3f3c"), Color(hex: "#2b2b33")],
                           startPoint: .topLeading,
                           endPoint: .bottomTrailing)
            Circle()
                .fill(Color(hex: "#e0a06a").opacity(0.35))
                .frame(width: 170)
                .blur(radius: 32)
                .offset(x: 96, y: -52)
            Circle()
                .fill(Color(hex: "#6c46c8").opacity(0.35))
                .frame(width: 150)
                .blur(radius: 36)
                .offset(x: -98, y: 46)
            Text("ROKORI")
                .font(.system(size: 34, weight: .heavy, design: .rounded))
                .tracking(5)
                .foregroundStyle(.white.opacity(0.94))
        }
        .frame(height: 132)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .padding(.horizontal, 12)
        .padding(.top, 8)
    }

    private var titleRow: some View {
        HStack(spacing: 6) {
            Text(Seed.serverName)
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(Palette.text)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            IconView(key: .star, size: 13)
                .foregroundStyle(Palette.greenBright)
            IconView(key: .chevronRight, size: 13)
                .foregroundStyle(Palette.textMuted)
            Spacer(minLength: 0)
        }
    }

    private var memberLine: some View {
        HStack(spacing: 6) {
            Text(Seed.memberLine)
                .font(.system(size: 13))
                .foregroundStyle(Palette.textMuted)
            Text("•")
                .font(.system(size: 13))
                .foregroundStyle(Palette.textDim)
            Text("Community")
                .font(.system(size: 13))
                .foregroundStyle(Palette.textMuted)
            Spacer(minLength: 0)
        }
    }

    private var searchRow: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                IconView(key: .search, size: 15)
                    .foregroundStyle(Palette.textMuted)
                TextField("Search", text: $query)
                    .font(.system(size: 15))
                    .foregroundStyle(Palette.text)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
            }
            .padding(.horizontal, 12)
            .frame(height: 40)
            .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Palette.surfaceLow))

            Button {
                store.showToast("Invite people — demo action")
            } label: {
                IconView(key: .personAdd, size: 18)
                    .foregroundStyle(Palette.text)
                    .frame(width: 40, height: 40)
                    .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Palette.surfaceLow))
            }
            .buttonStyle(.plain)
        }
    }

    private var boostRow: some View {
        HStack {
            Text("Boost Goal 🎉")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Palette.text)
            Spacer()
            HStack(spacing: 2) {
                Text("343 Boosts")
                    .font(.system(size: 13))
                    .foregroundStyle(Palette.textMuted)
                IconView(key: .chevronRight, size: 11)
                    .foregroundStyle(Palette.textMuted)
            }
        }
    }

    private var channelsRolesRow: some View {
        HStack(spacing: 8) {
            IconView(key: .list, size: 14)
                .foregroundStyle(Palette.textMuted)
            Text("Channels & Roles")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Palette.textMuted)
            Spacer()
        }
    }

    private var categoryToggle: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) { channelsOpen.toggle() }
        } label: {
            HStack(spacing: 6) {
                IconView(key: .megaphone, size: 16)
                    .foregroundStyle(Palette.textMuted)
                IconView(key: .chevronDown, size: 12)
                    .foregroundStyle(Palette.textMuted)
                    .rotationEffect(.degrees(channelsOpen ? 0 : -90))
                Spacer()
            }
        }
        .buttonStyle(.plain)
    }

    private var channelList: some View {
        VStack(spacing: 2) {
            ForEach(filteredChannels) { channel in
                let isSelected = channel.name == selectedChannel
                Button {
                    selectedChannel = channel.name
                    onOpenChannel(.channel(channel))
                } label: {
                    HStack(spacing: 10) {
                        IconView(key: channel.icon.key, size: 15)
                            .foregroundStyle(isSelected ? Palette.text : Palette.textDim)
                        Text(channel.name)
                            .font(.system(size: 15, weight: isSelected ? .semibold : .regular))
                            .foregroundStyle(isSelected ? Palette.text : Palette.textMuted)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 10)
                    .frame(height: 40)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(isSelected ? Palette.surface : Color.clear)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }
}
