//
//  StretchyHeader.swift
//  SwiftUIEssentials
//
//  Created by Robin Ellingsen on 2025-09-05.
//

import Foundation
import SwiftUI

/// A reusable stretchy header for scrollable layouts.
///
/// `StretchyHeader` makes a child view expand when the user pulls down,
/// and gently zooms the content up to a configurable limit.
/// Attach it to resizable content such as `Image(...).resizable()`.
///
/// - Important: Works best inside a `ScrollView` placed at the top of the content.
/// - Requires: iOS 16 or later.
public struct StretchyHeader: View {
    /// Configuration for `StretchyHeader`.
    ///
    /// Use this to control initial height, maximum zoom factor, and anchor.
    public struct Config: Sendable, Hashable {
        /// The edge that behaves as the attachment point for the stretchy effect.
        /// - top: Header attached to the top of the screen.
        /// - bottom: Header attached to the bottom of the screen.
        public enum Anchor: Sendable, Hashable { case top, bottom }
        public var initialHeight: CGFloat
        public var maxZoomFactor: CGFloat
        public var anchor: Anchor

        /// Creates a configuration.
        /// - Parameters:
        ///   - initialHeight: The starting height of the header in points.
        ///   - maxZoomFactor: The maximum scale applied when pulling beyond the top. Use values above 1.0.
        ///   - anchor: Which edge the header is attached to.
        public init(
            initialHeight: CGFloat = 300,
            maxZoomFactor: CGFloat = 1.12,
            anchor: Anchor = .top
        ) {
            self.initialHeight = initialHeight
            self.maxZoomFactor = maxZoomFactor
            self.anchor = anchor
        }
    }

    /// The content to render and stretch.
    private let content: AnyView
    /// The configuration to apply to the stretchy behavior.
    private let config: Config

    /// Creates a `StretchyHeader` with content.
    /// - Parameters:
    ///   - config: A `Config` value that controls behavior.
    ///   - content: A view builder that produces the header content. Pass a resizable view, for example an image.
    public init<C: View>(config: Config = .init(), @ViewBuilder content: () -> C) {
        self.config = config
        self.content = AnyView(content())
    }

    /// The view hierarchy that applies stretching, offset, and zoom based on scroll position.
    public var body: some View {
        GeometryReader { proxy in
            let frame = proxy.frame(in: .global)
            let deltaY: CGFloat = {
                switch config.anchor {
                case .top: return frame.minY
                case .bottom:
                    return UIScreen.main.bounds.height - frame.maxY
                }
            }()

            let height = config.initialHeight + max(0, deltaY)
            let offsetY = config.anchor == .top ? min(0, -frame.minY) : 0
            let zoom = zoomFactor(for: frame.minY)

            Color.clear
                .overlay(
                    content
                        .aspectRatio(contentMode: .fill)
                        .scaleEffect(zoom)
                )
                .clipped()
                .frame(height: height)
                .offset(y: offsetY)
        }
        .frame(height: config.initialHeight)
    }

    /// Computes the current zoom factor.
    /// - Parameter minY: The current minimum Y value from the geometry proxy.
    /// - Returns: A clamped scale between 1 and `config.maxZoomFactor`.
    private func zoomFactor(for minY: CGFloat) -> CGFloat {
        guard minY > 0 else { return 1 }
        let extra = (config.maxZoomFactor - 1)
        let progress = minY / max(config.initialHeight, 1)
        return min(config.maxZoomFactor, 1 + progress * extra)
    }
}

public extension View {
    /// Applies a stretchy header effect to the receiver.
    ///
    /// Use this on a resizable view at the top of a scrollable layout.
    ///
    /// ```
    /// ScrollView {
    ///   Image("hero")
    ///     .resizable()
    ///     .stretchyHeader(initialHeight: 320, maxZoomFactor: 1.12, anchor: .top)
    ///   // Content...
    /// }
    /// .ignoresSafeArea(edges: .top)
    /// ```
    ///
    /// - Parameters:
    ///   - initialHeight: The starting height in points.
    ///   - maxZoomFactor: The maximum zoom when over-scrolling.
    ///   - anchor: The edge used as attachment point.
    /// - Returns: A view with the stretchy modifier applied.
    func stretchyHeader(
        initialHeight: CGFloat = 300,
        maxZoomFactor: CGFloat = 1.12,
        anchor: StretchyHeader.Config.Anchor = .top
    ) -> some View {
        StretchyHeader(
            config: .init(
                initialHeight: initialHeight,
                maxZoomFactor: maxZoomFactor,
                anchor: anchor
            )
        ) { self }
    }
}
