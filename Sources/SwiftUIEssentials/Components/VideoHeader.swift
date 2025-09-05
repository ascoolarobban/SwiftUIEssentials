//
//  VideoHeader.swift
//  SwiftUIEssentials
//
//  Created by Robin Ellingsen on 2025-09-05.
//

import SwiftUI
import AVFoundation

/// A compact, media-first video header with custom overlay controls.
/// Plays inline. Aspect fill. Rounded corners ready.
///
/// Features
/// - Center play and pause button
/// - Optional mute button
/// - Duration badge
/// - Progress bar
/// - Optional auto play
/// - Optional thumbnail until first play
///
/// Usage
/// ```swift
/// VideoHeader(
///     url: URL(string: "https://example.com/video.mp4")!,
///     autoPlay: false,
///     showMuteButton: true,
///     isMutedByDefault: true,
///     cornerRadius: 16,
///     height: 240,
///     thumbnail: Image("placeholder")
/// )
/// ```
///
/// Convenience with String
/// ```swift
/// VideoHeader(
///     urlString: "https://example.com/video.mp4",
///     autoPlay: true,
///     showMuteButton: true
/// )
/// ```
@MainActor public struct VideoHeader: View {
    private let url: URL
    private let autoPlay: Bool
    private let showMuteButton: Bool
    private let isMutedByDefault: Bool
    private let cornerRadius: CGFloat
    private let height: CGFloat
    private let thumbnail: Image?
    private let showsControls: Bool
    private let autoHideControls: Bool
    private let autoHideDelay: Double
    private let allowFullBleed: Bool

    @State private var player = AVPlayer()
    @State private var isPlaying = false
    @State private var isMuted = true
    @State private var duration: CMTime = .zero
    @State private var currentTime: CMTime = .zero
    @State private var showOverlay = true
    @State private var isReady = false
    @State private var hideTask: Task<Void, Never>?

    private let timeObserverInterval = CMTime(seconds: 0.05, preferredTimescale: 600)
    @State private var timeObserver: Any?

    public init(
        url: URL,
        autoPlay: Bool = false,
        showMuteButton: Bool = true,
        isMutedByDefault: Bool = true,
        cornerRadius: CGFloat = 16,
        height: CGFloat = 240,
        thumbnail: Image? = nil,
        showsControls: Bool = true,
        autoHideControls: Bool = true,
        autoHideDelay: Double = 2.0,
        allowFullBleed: Bool = false
    ) {
        self.url = url
        self.autoPlay = autoPlay
        self.showMuteButton = showMuteButton
        self.isMutedByDefault = isMutedByDefault
        self.cornerRadius = cornerRadius
        self.height = height
        self.thumbnail = thumbnail
        self.showsControls = showsControls
        self.autoHideControls = autoHideControls
        self.autoHideDelay = autoHideDelay
        self.allowFullBleed = allowFullBleed
    }

    public init(
        urlString: String,
        autoPlay: Bool = false,
        showMuteButton: Bool = true,
        isMutedByDefault: Bool = true,
        cornerRadius: CGFloat = 16,
        height: CGFloat = 240,
        thumbnail: Image? = nil,
        showsControls: Bool = true,
        autoHideControls: Bool = true,
        autoHideDelay: Double = 2.0,
        allowFullBleed: Bool = false
    ) {
        self.init(
            url: URL(string: urlString) ?? URL(fileURLWithPath: "/dev/null"),
            autoPlay: autoPlay,
            showMuteButton: showMuteButton,
            isMutedByDefault: isMutedByDefault,
            cornerRadius: cornerRadius,
            height: height,
            thumbnail: thumbnail,
            showsControls: showsControls,
            autoHideControls: autoHideControls,
            autoHideDelay: autoHideDelay,
            allowFullBleed: allowFullBleed
        )
    }

    public var body: some View {
        ZStack {
            PlayerLayerView(player: player)
                .modifier(ConditionalClip(cornerRadius: cornerRadius, enabled: !allowFullBleed && cornerRadius > 0))
                .overlay(alignment: .bottom) {
                    LinearGradient(
                        stops: [
                            .init(color: .black.opacity(0.6), location: 0.0),
                            .init(color: .black.opacity(0.0), location: 0.6)
                        ],
                        startPoint: .bottom,
                        endPoint: .top
                    )
                    .frame(height: height * 0.55)
                    .allowsHitTesting(false)
                }
                .overlay {
                    if thumbnailShown {
                        ZStack {
                            if let thumbnail {
                                thumbnail
                                    .resizable()
                                    .scaledToFill()
                                    .transition(.opacity)
                            } else {
                                Color.black.opacity(0.15)
                            }
                            Rectangle()
                                .fill(LinearGradient(
                                    colors: [.black.opacity(0.35), .clear],
                                    startPoint: .bottom,
                                    endPoint: .top
                                ))
                                .allowsHitTesting(false)
                        }
                        .modifier(ConditionalClip(cornerRadius: cornerRadius, enabled: !allowFullBleed && cornerRadius > 0))
                        .transition(.opacity)
                    }
                }
                .frame(height: height)

            if showsControls {
                overlayControls
                    .opacity(showOverlay ? 1 : 0)
                    .allowsHitTesting(showOverlay)
                    .animation(.easeInOut(duration: 0.2), value: showOverlay)
            }
        }
        .onTapGesture {
            guard showsControls else { return }
            showControlsAndAutoHide()
        }
        .onAppear {
            setupPlayer()
        }
        .onDisappear {
            tearDownPlayer()
        }
        .frame(height: height)
    }

    private var overlayControls: some View {
        ZStack {
            // Center play and pause
            Button(action: togglePlay) {
                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(18)
                    .background(.black.opacity(0.35))
                    .clipShape(Circle())
            }

            // Top row
            HStack {
                Spacer()
                if showMuteButton {
                    Button(action: toggleMute) {
                        Image(systemName: isMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(.black.opacity(0.35))
                            .clipShape(Capsule())
                    }
                }
            }
            .padding([.top, .trailing], 12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)

            // Bottom row with progress and duration
            VStack(spacing: 8) {
                progressBar
                HStack {
                    Spacer()
                    Text(formatted(duration))
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.black.opacity(0.35))
                        .clipShape(Capsule())
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        }
        .padding(4)
        .contentShape(Rectangle())
        .allowsHitTesting(true)
    }

    private var progressBar: some View {
        GeometryReader { geo in
            let total = max(duration.seconds, 0.001)
            let progress = min(max(currentTime.seconds / total, 0), 1)
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.25))
                Capsule()
                    .fill(Color.white)
                    .frame(width: geo.size.width * progress)
            }
            .frame(height: 3)
            .clipShape(Capsule())
        }
        .frame(height: 3)
        .accessibilityHidden(true)
    }

    private var thumbnailShown: Bool {
        !isPlaying && currentTime.seconds < 0.2
    }

    private func showControlsAndAutoHide(after seconds: Double = 2.0) {
        withAnimation(.easeInOut(duration: 0.15)) { showOverlay = true }
        guard autoHideControls else { return }
        hideTask?.cancel()
        hideTask = Task {
            try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
            await MainActor.run {
                if isPlaying {
                    withAnimation(.easeInOut(duration: 0.2)) { showOverlay = false }
                }
            }
        }
    }

    private func setupPlayer() {
        let item = AVPlayerItem(url: url)
        player.replaceCurrentItem(with: item)
        player.isMuted = isMutedByDefault
        isMuted = isMutedByDefault

        observeDuration(for: item)
        addTimeObserver()

        NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { _ in
            Task { @MainActor in
                hideTask?.cancel()
                player.seek(to: .zero)
                isPlaying = false
                withAnimation(.easeInOut(duration: 0.15)) { showOverlay = true }
            }
        }

        if autoPlay {
            togglePlay()
        }
        if autoPlay && showsControls && autoHideControls {
            showControlsAndAutoHide(after: autoHideDelay)
        }
    }

    private func tearDownPlayer() {
        hideTask?.cancel()
        hideTask = nil
        if let timeObserver {
            player.removeTimeObserver(timeObserver)
            self.timeObserver = nil
        }
        NotificationCenter.default.removeObserver(self)
        player.pause()
        isPlaying = false
    }

    private func togglePlay() {
        if isPlaying {
            player.pause()
            isPlaying = false
            hideTask?.cancel()
            withAnimation(.easeInOut(duration: 0.15)) { showOverlay = true }
        } else {
            player.play()
            isPlaying = true
            if showsControls { showControlsAndAutoHide(after: autoHideDelay) }
        }
    }

    private func toggleMute() {
        isMuted.toggle()
        player.isMuted = isMuted
    }

    private func observeDuration(for item: AVPlayerItem) {
        let asset = item.asset
        Task {
            do {
                let newDuration = try await asset.load(.duration)
                self.duration = newDuration
                self.isReady = true
            } catch {
                // Keep default zero duration on failure
            }
        }
    }

    private func addTimeObserver() {
        timeObserver = player.addPeriodicTimeObserver(forInterval: timeObserverInterval, queue: .main) { t in
            Task { @MainActor in
                currentTime = t
            }
        }
    }

    private func formatted(_ time: CMTime) -> String {
        guard time.isNumeric else { return "00:00" }
        let total = Int(CMTimeGetSeconds(time).rounded())
        let minutes = total / 60
        let seconds = total % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

private struct PlayerLayerView: UIViewRepresentable {
    let player: AVPlayer

    func makeUIView(context: Context) -> PlayerView {
        let view = PlayerView()
        view.playerLayer.player = player
        view.playerLayer.videoGravity = .resizeAspectFill
        view.clipsToBounds = true
        return view
    }

    func updateUIView(_ uiView: PlayerView, context: Context) {
        uiView.playerLayer.player = player
    }
}

private final class PlayerView: UIView {
    override class var layerClass: AnyClass { AVPlayerLayer.self }
    var playerLayer: AVPlayerLayer { layer as! AVPlayerLayer }
}

private struct ConditionalClip: ViewModifier {
    let cornerRadius: CGFloat
    let enabled: Bool
    func body(content: Content) -> some View {
        if enabled {
            content.clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        } else {
            content
        }
    }
}

// MARK: Preview

#Preview("VideoHeader") {
    VStack(spacing: 16) {
        VideoHeader(
            urlString: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4",
            autoPlay: false,
            showMuteButton: true,
            isMutedByDefault: true,
            cornerRadius: 16,
            height: 220,
            thumbnail: Image(systemName: "film")
                .resizable()
        )
        .padding()

        VideoHeader(
            urlString: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4",
            autoPlay: true,
            showMuteButton: false,
            isMutedByDefault: true,
            cornerRadius: 16,
            height: 180,
            showsControls: true,
            autoHideControls: true
        )
        .padding()
        
        // Full-bleed promo banner without controls or rounded corners
        VideoHeader(
            urlString: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoyrides.mp4",
            autoPlay: true,
            showMuteButton: false,
            isMutedByDefault: true,
            cornerRadius: 0,
            height: 160,
            thumbnail: nil,
            showsControls: false,
            allowFullBleed: true
        )
    }
    .preferredColorScheme(.dark)
}
