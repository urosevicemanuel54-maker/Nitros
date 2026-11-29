import SwiftUI

struct ChatView: View {
    @ObservedObject var store: AppStore
    let target: ChatTarget
    var onBack: () -> Void
    var onProfile: (ProfileTarget) -> Void

    @State private var draft = ""
    @State private var showEmoji = false

    private let emojis = ["🎀", "🔥", "🌽", "💜", "😂", "👍", "🎉", "🐱", "👋", "✨", "🍕", "💬"]
    private let bottomAnchor = "bottom"

    private var messages: [ChatMessage] { store.messages(for: target) }

    var body: some View {
        VStack(spacing: 0) {
            header
            messageList
            composer
        }
        .background(Palette.surfaceHigh)
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 10) {
            Button(action: onBack) {
                HStack(spacing: 3) {
                    IconView(key: .chevronLeft, size: 18)
                        .foregroundStyle(Palette.text)
                    Text("99")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(Palette.accent))
                }
            }
            .buttonStyle(.plain)

            Button {
                onProfile(.chat(target))
            } label: {
                AvatarView(emoji: target.avatar,
                           colors: target.colors,
                           size: 32,
                           corner: 16,
                           iconKey: target.channelIcon?.key)
            }
            .buttonStyle(.plain)

            HStack(spacing: 4) {
                Text(target.title)
                    .font(target.fancy
                          ? .system(size: 15, weight: .bold, design: .serif)
                          : .system(size: 15, weight: .semibold))
                    .foregroundStyle(Palette.text)
                    .lineLimit(1)
                IconView(key: .chevronRight, size: 11)
                    .foregroundStyle(Palette.textMuted)
            }

            Spacer(minLength: 0)

            HStack(spacing: 12) {
                headerButton(.phone, "Starting a voice call — demo action")
                headerButton(.video, "Starting a video call — demo action")
                headerButton(.search, "Search in conversation — demo action")
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Palette.panel)
    }

    private func headerButton(_ icon: IconKey, _ message: String) -> some View {
        Button {
            store.showToast(message)
        } label: {
            IconView(key: icon, size: 17)
                .foregroundStyle(Palette.text)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Messages

    private var messageList: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    introCard
                    dateSeparator
                    systemMessage
                    ForEach(messages) { message in
                        row(for: message)
                    }
                    Color.clear
                        .frame(height: 1)
                        .id(bottomAnchor)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 14)
            }
            .onAppear {
                proxy.scrollTo(bottomAnchor, anchor: .bottom)
            }
            .onChange(of: messages.count) { _ in
                withAnimation(.easeOut(duration: 0.25)) {
                    proxy.scrollTo(bottomAnchor, anchor: .bottom)
                }
            }
        }
    }

    private var introCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            AvatarView(emoji: target.avatar,
                       colors: target.colors,
                       size: 72,
                       corner: 36,
                       iconKey: target.channelIcon?.key)
            Text(target.title)
                .font(target.fancy
                      ? .system(size: 22, weight: .bold, design: .serif)
                      : .system(size: 22, weight: .bold))
                .foregroundStyle(Palette.text)
            Text(target.subtitle)
                .font(.system(size: 13))
                .foregroundStyle(Palette.textMuted)
            Text("This is the very beginning of your legendary conversation with \(target.title).")
                .font(.system(size: 14))
                .foregroundStyle(Palette.textMuted)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 10) {
                introButton("Send Friend Request", background: Palette.green, foreground: .white)
                introButton("Block", background: Palette.surface, foreground: Palette.text)
                introButton("Report Spam", background: Palette.redDim, foreground: Palette.red)
            }
        }
    }

    private func introButton(_ title: String, background: Color, foreground: Color) -> some View {
        Button {
            store.showToast("\(title) — demo action")
        } label: {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(foreground)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .padding(.horizontal, 10)
                .frame(maxWidth: .infinity)
                .frame(height: 34)
                .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(background))
        }
        .buttonStyle(.plain)
    }

    private var dateSeparator: some View {
        HStack(spacing: 10) {
            SectionDivider()
            Text("27 October 2026")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(Palette.textDim)
                .fixedSize()
            SectionDivider()
        }
        .padding(.vertical, 4)
    }

    private var systemMessage: some View {
        HStack(spacing: 8) {
            IconView(key: .person, size: 14)
                .foregroundStyle(Palette.textMuted)
                .frame(width: 26, height: 26)
                .background(Circle().fill(Palette.surface))
            Text("\(target.title) accepted your friend request.")
                .font(.system(size: 13))
                .foregroundStyle(Palette.textMuted)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }

    @ViewBuilder
    private func row(for message: ChatMessage) -> some View {
        switch message.kind {
        case .sticker:
            sticker
        case .system:
            systemRow(message.text)
        case .text:
            textRow(message)
        }
    }

    private var sticker: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(LinearGradient(colors: [Color(hex: "#5e9ce0"), Color(hex: "#2f5f96")],
                                     startPoint: .topLeading,
                                     endPoint: .bottomTrailing))
            Text("🐱")
                .font(.system(size: 92))
        }
        .frame(width: 172, height: 172)
    }

    private func systemRow(_ text: String) -> some View {
        HStack(spacing: 8) {
            IconView(key: .person, size: 14)
                .foregroundStyle(Palette.textMuted)
                .frame(width: 26, height: 26)
                .background(Circle().fill(Palette.surface))
            Text(text)
                .font(.system(size: 13))
                .foregroundStyle(Palette.textMuted)
            Spacer(minLength: 0)
        }
    }

    private func textRow(_ message: ChatMessage) -> some View {
        HStack(alignment: .top, spacing: 10) {
            AvatarView(emoji: message.avatar ?? target.avatar,
                       colors: message.colors ?? target.colors,
                       size: 40,
                       corner: 20)
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(message.author)
                        .font(message.fancy
                              ? .system(size: 15, weight: .bold, design: .serif)
                              : .system(size: 15, weight: .semibold))
                        .foregroundStyle(Palette.text)
                    if let tag = message.tag, !tag.isEmpty {
                        Text(tag)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(RoundedRectangle(cornerRadius: 4, style: .continuous).fill(Palette.accent))
                    }
                    Text(message.time)
                        .font(.system(size: 11))
                        .foregroundStyle(Palette.textDim)
                        .lineLimit(1)
                }
                Text(message.text)
                    .font(.system(size: 15))
                    .foregroundStyle(Palette.text)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
    }

    // MARK: - Composer

    private var composer: some View {
        VStack(spacing: 0) {
            if showEmoji {
                emojiPicker
            }
            HStack(spacing: 10) {
                Button {
                    store.showToast("Attach a file — demo action")
                } label: {
                    IconView(key: .plus, size: 20)
                        .foregroundStyle(Palette.textMuted)
                }
                .buttonStyle(.plain)

                HStack(spacing: 8) {
                    TextField("Message", text: $draft)
                        .font(.system(size: 15))
                        .foregroundStyle(Palette.text)
                        .submitLabel(.send)
                        .onSubmit { send() }
                    Button {
                        store.showToast("Send a gift — demo action")
                    } label: {
                        IconView(key: .gift, size: 17)
                            .foregroundStyle(Palette.textMuted)
                    }
                    .buttonStyle(.plain)
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                            showEmoji.toggle()
                        }
                    } label: {
                        IconView(key: .emoji, size: 17)
                            .foregroundStyle(showEmoji ? Palette.accent : Palette.textMuted)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 12)
                .frame(height: 40)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Palette.surface))

                Button(action: sendOrRecord) {
                    IconView(key: draft.trimmedText.isEmpty ? .microphone : .send, size: 18)
                        .foregroundStyle(draft.trimmedText.isEmpty ? Palette.textMuted : Palette.accent)
                        .frame(width: 40, height: 40)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
        }
        .background(Palette.panel)
    }

    private var emojiPicker: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 6)
        return LazyVGrid(columns: columns, spacing: 6) {
            ForEach(emojis, id: \.self) { emoji in
                Button {
                    draft += emoji
                } label: {
                    Text(emoji)
                        .font(.system(size: 22))
                        .frame(maxWidth: .infinity)
                        .frame(height: 38)
                        .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Palette.surface))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 10)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    private func sendOrRecord() {
        if draft.trimmedText.isEmpty {
            store.showToast("Hold to record a voice message")
            return
        }
        send()
    }

    private func send() {
        let text = draft.trimmedText
        guard !text.isEmpty else { return }
        store.send(text, to: target)
        draft = ""
        showEmoji = false
    }
}
