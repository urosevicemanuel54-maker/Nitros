import SwiftUI

/// The ⋯ menu on your own profile opens this: banner colour, presets and every
/// picture in the bundled `banners` folder. Everything here is free.
struct BannerPickerSheet: View {
    @ObservedObject var store: AppStore
    var onClose: () -> Void

    @State private var assets: [BannerAsset] = BannerLibrary.all

    private let presets = ["#413737", "#3b2f5e", "#1f4d52", "#5a2d3a", "#2b3f68"]

    private var colorBinding: Binding<Color> {
        Binding(
            get: { Color(hex: store.profile.bannerColor) },
            set: { store.applyBannerColor($0.hexString) }
        )
    }

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(Color.white.opacity(0.18))
                .frame(width: 40, height: 4)
                .padding(.top, 8)
                .padding(.bottom, 10)

            HStack {
                Text("Profile Banner")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Palette.text)
                Spacer()
                CircleIconButton(key: .close, diameter: 28, action: onClose)
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 8)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    colorSection
                    addSection
                    gallerySection
                    addButton
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 28)
            }
        }
        .background(Palette.panel)
    }

    // MARK: - Sections

    private var colorSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            ColorPicker(selection: colorBinding, supportsOpacity: false) {
                HStack(spacing: 8) {
                    Text("Banner Color")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Palette.text)
                    Spacer()
                    Circle()
                        .fill(Color(hex: store.profile.bannerColor))
                        .frame(width: 20, height: 20)
                        .overlay(Circle().strokeBorder(Color.white.opacity(0.2), lineWidth: 1))
                    Text(store.profile.bannerColor.uppercased())
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundStyle(Palette.textMuted)
                    IconView(key: .chevronRight, size: 11)
                        .foregroundStyle(Palette.textDim)
                }
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Palette.surface))

            HStack(spacing: 12) {
                ForEach(presets, id: \.self) { hex in
                    let selected = store.profile.bannerImage == nil && store.profile.bannerColor == hex
                    Button {
                        store.applyBannerColor(hex)
                    } label: {
                        Circle()
                            .fill(Color(hex: hex))
                            .frame(width: 34, height: 34)
                            .overlay(
                                Circle().strokeBorder(selected ? Palette.greenBright : Color.white.opacity(0.12),
                                                      lineWidth: selected ? 2.5 : 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
                Spacer(minLength: 0)
            }
        }
    }

    private var addSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Add Banner")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Palette.text)
                Spacer()
                IconView(key: .nitro, size: 16)
                    .foregroundStyle(Palette.accent)
            }
            Text("Every picture in the banners folder — all free.")
                .font(.system(size: 12))
                .foregroundStyle(Palette.textDim)
            HStack {
                Text("Banners in folder")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Palette.textMuted)
                    .textCase(.uppercase)
                Spacer()
                Text("\(assets.count) images")
                    .font(.system(size: 11))
                    .foregroundStyle(Palette.textDim)
            }
            .padding(.top, 6)
        }
    }

    private var gallerySection: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)],
                  spacing: 10) {
            ForEach(assets) { asset in
                let selected = store.profile.bannerImage == asset.file
                Button {
                    select(asset)
                } label: {
                    ZStack(alignment: .bottomLeading) {
                        BannerArtView(colorHex: "#413737", file: asset.file)
                            .frame(height: 78)
                            .frame(maxWidth: .infinity)
                            .clipped()
                        LinearGradient(colors: [.clear, .black.opacity(0.6)],
                                       startPoint: .top,
                                       endPoint: .bottom)
                        Text(asset.name)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .padding(6)
                    }
                    .frame(height: 78)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(selected ? Palette.greenBright : Color.clear, lineWidth: 2)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var addButton: some View {
        Button {
            applyNext()
        } label: {
            HStack(spacing: 8) {
                IconView(key: .image, size: 16)
                Text("Add Image Banner — Free")
                    .font(.system(size: 15, weight: .semibold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 46)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Palette.green))
        }
        .buttonStyle(.plain)
        .padding(.top, 4)
    }

    // MARK: - Actions

    private func select(_ asset: BannerAsset) {
        store.applyBanner(image: asset.file)
        store.showToast("\(asset.name) banner applied — free")
        onClose()
    }

    private func applyNext() {
        guard !assets.isEmpty else {
            store.showToast("No pictures in the banners folder yet")
            return
        }
        let current = assets.firstIndex { $0.file == store.profile.bannerImage } ?? -1
        let next = assets[(current + 1) % assets.count]
        select(next)
    }
}
