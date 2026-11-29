import SwiftUI

struct RootView: View {
    enum Screen: Hashable {
        case server
        case messages
        case chat
    }

    @StateObject private var store = AppStore()
    @State private var screen: Screen = .server
    @State private var selectedServer = "turtle"
    @State private var chat: ChatTarget?
    @State private var chatReturn: Screen = .messages
    @State private var profile: ProfileTarget?
    @State private var bannerPickerOpen = false

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                HStack(spacing: 0) {
                    ServerRailView(selected: selectedServer, onSelect: select)
                    ZStack {
                        if screen == .server {
                            ServerView(store: store,
                                       onOpenChannel: openChat,
                                       onProfile: { profile = .me() })
                                .transition(.move(edge: .leading))
                        } else if screen == .messages {
                            MessagesView(store: store,
                                         onOpenChat: openChat,
                                         onProfile: { profile = $0 })
                                .transition(.move(edge: .leading))
                        } else if screen == .chat, let chat {
                            ChatView(store: store,
                                     target: chat,
                                     onBack: goBack,
                                     onProfile: { profile = $0 })
                                .transition(.move(edge: .trailing))
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                toastLayer
            }
            .background(Palette.rail.ignoresSafeArea())
            .animation(.spring(response: 0.42, dampingFraction: 0.88), value: screen)
            .overlay(profileOverlay(height: geometry.size.height))
            .overlay(bannerOverlay(height: geometry.size.height))
        }
    }

    // MARK: - Layers

    private var toastLayer: some View {
        Group {
            if let toast = store.toast {
                ToastView(text: toast)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .padding(.bottom, 92)
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: store.toast)
        .allowsHitTesting(false)
    }

    private func profileOverlay(height: CGFloat) -> some View {
        ZStack(alignment: .bottom) {
            if let profile {
                Color.black.opacity(0.55)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .onTapGesture { closeProfile() }

                ProfileSheet(store: store,
                             target: profile,
                             onClose: closeProfile,
                             onBanner: {
                                 bannerPickerOpen = true
                             },
                             onMessage: { message in
                                 closeProfile()
                                 openChat(.dm(message))
                             })
                    .frame(height: height * 0.86)
                    .clipShape(RoundedCorner(radius: 22, corners: [.topLeft, .topRight]))
                    .transition(.move(edge: .bottom))
            }
        }
        .animation(.spring(response: 0.42, dampingFraction: 0.9), value: profile?.id)
    }

    private func bannerOverlay(height: CGFloat) -> some View {
        ZStack(alignment: .bottom) {
            if bannerPickerOpen {
                Color.black.opacity(0.5)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .onTapGesture { closeBannerPicker() }

                BannerPickerSheet(store: store, onClose: closeBannerPicker)
                    .frame(height: height * 0.68)
                    .clipShape(RoundedCorner(radius: 22, corners: [.topLeft, .topRight]))
                    .transition(.move(edge: .bottom))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.9), value: bannerPickerOpen)
    }

    // MARK: - Actions

    private func select(_ server: ServerItem) {
        selectedServer = server.id
        if server.kind == .home {
            screen = .messages
        } else {
            screen = .server
        }
    }

    private func openChat(_ target: ChatTarget) {
        chatReturn = screen == .server ? .server : .messages
        chat = target
        screen = .chat
    }

    private func goBack() {
        screen = chatReturn == .server ? .server : .messages
    }

    private func closeProfile() {
        bannerPickerOpen = false
        profile = nil
    }

    private func closeBannerPicker() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.9)) {
            bannerPickerOpen = false
        }
    }
}

struct ServerRailView: View {
    let selected: String
    var onSelect: (ServerItem) -> Void

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 9) {
                ForEach(Seed.servers) { server in
                    if server.kind == .divider {
                        Rectangle()
                            .fill(Palette.divider)
                            .frame(width: 32, height: 1)
                    } else {
                        railButton(for: server)
                    }
                }
            }
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
        }
        .frame(width: 68)
        .background(Palette.surfaceLow)
    }

    private func railButton(for server: ServerItem) -> some View {
        let isSelected = server.id == selected
        return HStack(spacing: 6) {
            Capsule()
                .fill(Color.white)
                .frame(width: 4, height: isSelected ? 26 : 0)
            ZStack(alignment: .bottomTrailing) {
                RoundedRectangle(cornerRadius: isSelected ? 15 : 22, style: .continuous)
                    .fill(server.kind == .home ? Palette.surfaceHigh : Palette.surface)
                    .frame(width: 46, height: 46)
                    .overlay(
                        Text(server.glyph)
                            .font(.system(size: server.label == .initials ? 16 : 21,
                                          weight: .bold,
                                          design: server.label == .initials ? .serif : .default))
                            .foregroundStyle(Palette.text)
                    )
                if let badge = server.badge {
                    Text("\(badge)")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 5)
                        .frame(minWidth: 18, minHeight: 18)
                        .background(Capsule().fill(Palette.badge))
                        .overlay(Capsule().stroke(Palette.surfaceLow, lineWidth: 2))
                        .offset(x: 7, y: 4)
                }
                if server.isOnline {
                    Circle()
                        .fill(Palette.online)
                        .frame(width: 10, height: 10)
                        .overlay(Circle().stroke(Palette.surfaceLow, lineWidth: 2))
                        .offset(x: 5, y: -5)
                }
            }
            .frame(width: 46, height: 46)
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isSelected)
        .contentShape(Rectangle())
        .onTapGesture { onSelect(server) }
    }
}
