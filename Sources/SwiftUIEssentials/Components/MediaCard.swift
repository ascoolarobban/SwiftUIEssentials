//
//  MediaCard.swift
//  SwiftUIEssentials
//
//  A reusable, center-cropped image card with gradient, top-left badges,
//  and a bottom bar overlay. Works with Kingfisher if available, otherwise AsyncImage.
//
//
//  Created by Robin Ellingsen on 2025-09-05.
//

import SwiftUI
#if canImport(Kingfisher)
import Kingfisher
#endif

// MARK: - MediaCard

public struct MediaCard<TopLeading: View, BottomOverlay: View>: View {
    private let imageURL: URL?
    private let height: CGFloat
    private let cornerRadius: CGFloat
    private let gradient: LinearGradient?
    private let onTap: (() -> Void)?
    private let topLeading: () -> TopLeading
    private let bottomOverlay: () -> BottomOverlay

    public init(
        imageURL: URL?,
        height: CGFloat = 240,
        cornerRadius: CGFloat = 16,
        gradient: LinearGradient? = LinearGradient(
            colors: [.black.opacity(0.8), .clear, .clear],
            startPoint: .bottom, endPoint: .top
        ),
        onTap: (() -> Void)? = nil,
        @ViewBuilder topLeading: @escaping () -> TopLeading,
        @ViewBuilder bottomOverlay: @escaping () -> BottomOverlay
    ) {
        self.imageURL = imageURL
        self.height = height
        self.cornerRadius = cornerRadius
        self.gradient = gradient
        self.onTap = onTap
        self.topLeading = topLeading
        self.bottomOverlay = bottomOverlay
    }

    // Overload accepting String? for imageURL
    public init(
        imageURL stringURL: String?,
        height: CGFloat = 240,
        cornerRadius: CGFloat = 16,
        gradient: LinearGradient? = LinearGradient(
            colors: [.black.opacity(0.8), .clear, .clear],
            startPoint: .bottom, endPoint: .top
        ),
        onTap: (() -> Void)? = nil,
        @ViewBuilder topLeading: @escaping () -> TopLeading,
        @ViewBuilder bottomOverlay: @escaping () -> BottomOverlay
    ) {
        self.init(
            imageURL: URL(string: stringURL ?? ""),
            height: height,
            cornerRadius: cornerRadius,
            gradient: gradient,
            onTap: onTap,
            topLeading: topLeading,
            bottomOverlay: bottomOverlay
        )
    }

    public var body: some View {
        ZStack(alignment: .topLeading) {
            cardImage
                .frame(maxWidth: .infinity, maxHeight: height)
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
                .overlay(
                    ZStack(alignment: .bottom) {
                        if let gradient {
                            gradient
                                .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
                        }
                        bottomOverlay()
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .bottom)
                    }
                )

            topLeading()
                .padding()
        }
        .contentShape(RoundedRectangle(cornerRadius: cornerRadius))
        .onTapGesture {
            onTap?()
        }
    }

    @ViewBuilder
    private var cardImage: some View {
        #if canImport(Kingfisher)
        if let url = imageURL {
            KFImage(url)
                .placeholder { Color.secondary.opacity(0.2) }
                .resizable()
                .aspectRatio(contentMode: .fill)
        } else {
            Color.secondary.opacity(0.2)
        }
        #else
        if let url = imageURL {
            AsyncImage(url: url) { phase in
                switch phase {
                case .empty:
                    Color.secondary.opacity(0.2)
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                case .failure:
                    Color.secondary.opacity(0.2)
                @unknown default:
                    Color.secondary.opacity(0.2)
                }
            }
        } else {
            Color.secondary.opacity(0.2)
        }
        #endif
    }
}

// MARK: - Convenience API for simple cards

public struct SimpleMediaCard: View {
    public struct Badge: Hashable {
        public let text: String
        public let color: Color
        public init(text: String, color: Color) { self.text = text; self.color = color }
    }

    private let imageURL: URL?
    private let title: String
    private let subtitleItems: [String]
    private let badge: Badge?
    private let height: CGFloat
    private let cornerRadius: CGFloat
    private let showMaterialBar: Bool
    private let onTap: (() -> Void)?

    public init(
        imageURL: URL?,
        title: String,
        subtitleItems: [String],
        badge: Badge? = nil,
        height: CGFloat = 240,
        cornerRadius: CGFloat = 16,
        showMaterialBar: Bool = true,
        onTap: (() -> Void)? = nil
    ) {
        self.imageURL = imageURL
        self.title = title
        self.subtitleItems = subtitleItems
        self.badge = badge
        self.height = height
        self.cornerRadius = cornerRadius
        self.showMaterialBar = showMaterialBar
        self.onTap = onTap
    }

    // Overload accepting String? for imageURL
    public init(
        imageURL stringURL: String?,
        title: String,
        subtitleItems: [String],
        badge: Badge? = nil,
        height: CGFloat = 240,
        cornerRadius: CGFloat = 16,
        showMaterialBar: Bool = true,
        onTap: (() -> Void)? = nil
    ) {
        self.init(
            imageURL: URL(string: stringURL ?? ""),
            title: title,
            subtitleItems: subtitleItems,
            badge: badge,
            height: height,
            cornerRadius: cornerRadius,
            showMaterialBar: showMaterialBar,
            onTap: onTap
        )
    }

    public var body: some View {
        MediaCard(
            imageURL: imageURL,
            height: height,
            cornerRadius: cornerRadius,
            onTap: onTap, topLeading: {
                HStack(spacing: 8) {
                    if let badge = badge {
                        Text(badge.text)
                            .font(.caption.bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(badge.color.opacity(0.2)))
                            .foregroundStyle(badge.color)
                    }
                    Spacer(minLength: 0)
                }
            },
            bottomOverlay: {
                HStack(alignment: .center, spacing: 12) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 6) {
                            Text(title)
                                .font(.headline)
                                .foregroundStyle(.white)
                                .lineLimit(2)
                                .shadow(radius: 4)
                        }
                        HStack(spacing: 12) {
                            ForEach(subtitleItems, id: \.self) { text in
                                HStack(spacing: 4) {
                                    Circle().frame(width: 4, height: 4).opacity(0.6)
                                    Text(text)
                                        .font(.caption)
                                        .foregroundStyle(.white.opacity(0.9))
                                }
                            }
                        }
                        .shadow(radius: 3)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.black)
                        .padding(10)
                        .background(Circle().fill(Color.accentColor))
                }
                .padding()
                .background {
                    if showMaterialBar {
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(.ultraThinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
                    }
                }
            }
        )
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 16) {
        SimpleMediaCard(
            imageURL: URL(string: "https://images.unsplash.com/photo-1546483875-ad9014c88eba?w=1600"),
            title: "Six Week Program",
            subtitleItems: ["6 weeks", "4 days per week"],
            badge: .init(text: "Coming up", color: .mint),
            onTap: { print("Tapped") }
        )
        .preferredColorScheme(.dark)

        MediaCard(
            imageURL: URL(string: "https://images.unsplash.com/photo-1517836357463-d25dfeac3438?w=1600"),
            topLeading: {
                HStack {
                    Text("Custom overlay")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Spacer()
                }
            },
            bottomOverlay: {
                HStack {
                    Text("Custom overlay")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Spacer()
                }
                .padding()
            }
        )
        .preferredColorScheme(.dark)
    }
    .padding()
}
