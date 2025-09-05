//
//  File.swift
//  SwiftUIEssentials
//
//  Created by Robin Ellingsen on 2025-09-05.
//

import Foundation
import SwiftUI

/// SwiftUIEssentials – Buttons
///
/// A small collection of opinionated button primitives and helpers for SwiftUI.
///
/// Contents:
/// - `RoundedButtonStyle`: A highly configurable `ButtonStyle` with loading, disabled, icon, chevron, and centered label support.
/// - `RoundedButtonRow`: Two side-by-side buttons with equal widths for common primary and secondary actions.
/// - `.essentialButtonStyle(...)`: A convenience modifier that applies `RoundedButtonStyle` with sensible defaults.
///
/// Platform: iOS 16+
/// Thread-safety: Pure SwiftUI view values. No shared mutable state.
/// Accessibility: Uses `Button` semantics. Honors disabled state. Label text remains readable when loading by default.

/// A rounded, full-width button style with support for loading, disabled, icons, chevrons, and centered labels.
///
/// Usage:
/// ```swift
/// Button("Continue") { submit() }
///     .buttonStyle(
///         RoundedButtonStyle(
///             background: .blue,
///             foreground: .white,
///             cornerRadius: 12,
///             isLoading: viewModel.isSubmitting,
///             isDisabled: !viewModel.isValid,
///             icon: Image(systemName: "arrow.right"),
///             showChevron: true,
///             centerText: false
///         )
///     )
/// ```
///
/// Design notes:
/// - Expands to full width by default using `.frame(maxWidth: .infinity)`.
/// - Applies a light press animation and background dim while pressed.
/// - Disables interaction when `isLoading` or `isDisabled` is true.
/// - When `centerText` is true, the label (and optional icon/chevron) is centered.
/// - When `isLoading` is true, a `ProgressView` replaces the content.
struct RoundedButtonStyle: ButtonStyle {
    /// Background fill color for the button.
    var background: Color = .blue
    /// Foreground color for text and symbols.
    var foreground: Color = .white
    /// Corner radius applied to the rounded rectangle.
    var cornerRadius: CGFloat = 12
    /// Shows a spinner and disables the button when true.
    var isLoading: Bool = false
    /// Additional explicit disabled flag, combined with `isLoading`.
    var isDisabled: Bool = false
    /// Optional leading icon shown before the label.
    var icon: Image? = nil
    /// Appends a trailing chevron when true.
    var showChevron: Bool = false
    /// Override image for the trailing chevron.
    var chevron: Image = Image(systemName: "chevron.right")
    /// Centers the label within the button. Icon and chevron remain but are centered.
    var centerText: Bool = false
    
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            if isLoading {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle())
                    .frame(maxWidth: .infinity)
            } else if centerText {
                Spacer()
                if let icon = icon {
                    icon
                }
                configuration.label
                Spacer()
                if showChevron {
                    chevron
                }
            } else {
                if let icon = icon {
                    icon
                }
                configuration.label
                if showChevron {
                    Spacer()
                    chevron
                }
            }
        }
        .font(.headline)
        .padding()
        .frame(maxWidth: .infinity)
        .foregroundStyle(foreground)
        .background(background.opacity(configuration.isPressed ? 0.7 : 1))
        .opacity(1)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
        .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
        .disabled(isLoading || isDisabled)
        .opacity((isLoading || isDisabled) ? 0.5 : 1)
    }
}

/// Convenience presets for `RoundedButtonStyle`.
/// - `.primary`: Solid emphasis button.
/// - `.secondary`: Low-emphasis button with subtle background.
extension ButtonStyle where Self == RoundedButtonStyle {
    static var primary: RoundedButtonStyle {
        RoundedButtonStyle(background: .blue, foreground: .white)
    }
    
    static var secondary: RoundedButtonStyle {
        RoundedButtonStyle(background: .gray.opacity(0.2), foreground: .primary)
    }
}

#Preview {
    VStack(spacing: 16) {
        Button("Primary") {}
            .buttonStyle(.primary)
        
        Button("Secondary") {}
            .buttonStyle(.secondary)
        
        Button("Custom Green") {}
            .buttonStyle(RoundedButtonStyle(background: .green, foreground: .white, cornerRadius: 24))
        
        Button("Loading") {}
            .buttonStyle(RoundedButtonStyle(isLoading: true))
        
        Button("With Icon") {}
            .buttonStyle(RoundedButtonStyle(icon: Image(systemName: "star.fill")))
        
        Button("With Chevron") {}
            .buttonStyle(RoundedButtonStyle(showChevron: true))
        
        Button("Icon & Chevron") {}
            .buttonStyle(RoundedButtonStyle(icon: Image(systemName: "star.fill"), showChevron: true))
    }
    .padding()
    .background(Color.black.opacity(0.9))
}

// MARK: - RoundedButtonRow

/// A horizontal row with two equal-width buttons, typically used for Secondary and Primary actions.
///
/// The left button is styled as secondary. The right button is styled as primary.
///
/// Example:
/// ```swift
/// RoundedButtonRow(
///     primaryTitle: "Save",
///     primaryAction: save,
///     primaryIsLoading: viewModel.isSaving,
///     primaryIcon: Image(systemName: "checkmark"),
///     secondaryTitle: "Cancel",
///     secondaryAction: cancel
/// )
/// ```
/// - Parameters:
///   - primaryTitle: Title of the primary button.
///   - primaryAction: Action for the primary button.
///   - primaryIsLoading: Show spinner and disable the primary button.
///   - primaryIcon: Optional leading icon for the primary button.
///   - secondaryTitle: Title of the secondary button.
///   - secondaryAction: Action for the secondary button.
///   - secondaryIsLoading: Show spinner and disable the secondary button.
///   - secondaryIcon: Optional leading icon for the secondary button.
///   - spacing: Horizontal spacing between buttons.
///   - cornerRadius: Corner radius for both buttons.
struct RoundedButtonRow: View {
    let primaryTitle: String
    let primaryAction: () -> Void
    var primaryIsLoading: Bool = false
    var primaryIcon: Image? = nil
    
    let secondaryTitle: String
    let secondaryAction: () -> Void
    var secondaryIsLoading: Bool = false
    var secondaryIcon: Image? = nil
    
    var spacing: CGFloat = 12
    var cornerRadius: CGFloat = 12
    
    var body: some View {
        HStack(spacing: spacing) {
            Button(action: secondaryAction) {
                Text(secondaryTitle)
            }
            .buttonStyle(
                RoundedButtonStyle(
                    background: .gray.opacity(0.2),
                    foreground: .primary,
                    cornerRadius: cornerRadius,
                    isLoading: secondaryIsLoading,
                    icon: secondaryIcon
                )
            )
            .frame(maxWidth: .infinity)
            
            Button(action: primaryAction) {
                Text(primaryTitle)
            }
            .buttonStyle(
                RoundedButtonStyle(
                    background: .blue,
                    foreground: .white,
                    cornerRadius: cornerRadius,
                    isLoading: primaryIsLoading,
                    icon: primaryIcon
                )
            )
            .frame(maxWidth: .infinity)
        }
    }
}

/// Applies `RoundedButtonStyle` with convenient parameters.
///
/// Example:
/// ```swift
/// Button("Continue") { submit() }
///     .essentialButtonStyle(
///         background: .accentColor,
///         foreground: .white,
///         cornerRadius: 14,
///         isLoading: viewModel.isSubmitting,
///         isDisabled: !viewModel.isValid,
///         icon: Image(systemName: "arrow.right"),
///         showChevron: true,
///         centerText: false
///     )
/// ```
/// - Parameters:
///   - background: Background fill color for the button.
///   - foreground: Foreground color for text and symbols.
///   - cornerRadius: Corner radius applied to the rounded rectangle.
///   - isLoading: Shows a spinner and disables the button when true.
///   - isDisabled: Additional explicit disabled flag. Combined with `isLoading`.
///   - icon: Optional leading icon.
///   - showChevron: Appends a trailing chevron when true.
///   - chevron: Override image for the trailing chevron.
///   - centerText: Centers the label and optional icon/chevron within the button.
extension View {
    func essentialButtonStyle(
        background: Color = .blue,
        foreground: Color = .white,
        cornerRadius: CGFloat = 12,
        isLoading: Bool = false,
        isDisabled: Bool = false,
        icon: Image? = nil,
        showChevron: Bool = false,
        chevron: Image = Image(systemName: "chevron.right"),
        centerText: Bool = false
    ) -> some View {
        self.buttonStyle(
            RoundedButtonStyle(
                background: background,
                foreground: foreground,
                cornerRadius: cornerRadius,
                isLoading: isLoading,
                isDisabled: isDisabled,
                icon: icon,
                showChevron: showChevron,
                chevron: chevron,
                centerText: centerText
            )
        )
    }
}

#Preview("EssentialButtonStyle") {
    VStack(spacing: 16) {
        Button("Default") {}
            .essentialButtonStyle()
        
        Button("Custom Colors") {}
            .essentialButtonStyle(background: .green, foreground: .black)
        
        Button("With Icon") {}
            .essentialButtonStyle(icon: Image(systemName: "heart.fill"))
        
        Button("Loading") {}
            .essentialButtonStyle(isLoading: true)
        
        Button("Rounded Corners") {}
            .essentialButtonStyle(cornerRadius: 24)
        
        Button("With Chevron") {}
            .essentialButtonStyle(showChevron: true)
        Button("With Chevron & Icon") {}
            .essentialButtonStyle(icon: Image(systemName: "heart.fill"),showChevron: true)
        Button("With Centered text") {}
            .essentialButtonStyle(icon: Image(systemName: "heart.fill"),showChevron: true, centerText: true)
        Button("Disabled") {}
            .essentialButtonStyle(isDisabled: true)
    }
    .padding()
}
