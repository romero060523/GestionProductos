//
//  View+BrutalStyle.swift
//  GestionProductos
//

import SwiftUI

enum BrutalTheme {
    // Tinta oscura (no negro puro) para bordes y sombra sólida.
    static let ink = Color(red: 0.16, green: 0.15, blue: 0.20)
    static let background = Color(red: 0.97, green: 0.96, blue: 0.92)
    static let surface = Color.white

    static let borderWidth: CGFloat = 2
    static let cornerRadius: CGFloat = 16
    static let shadowOffset: CGFloat = 5
}

private struct BrutalCardModifier: ViewModifier {
    var cornerRadius: CGFloat = BrutalTheme.cornerRadius
    var accent: Color = BrutalTheme.surface

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(accent)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(BrutalTheme.ink, lineWidth: BrutalTheme.borderWidth)
            )
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(BrutalTheme.ink.opacity(0.9))
                    .offset(x: BrutalTheme.shadowOffset, y: BrutalTheme.shadowOffset)
            )
    }
}

struct BrutalButtonStyle: ButtonStyle {
    var accent: Color = BrutalTheme.surface
    var cornerRadius: CGFloat = 12

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.body, design: .rounded, weight: .heavy))
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(accent)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(BrutalTheme.ink, lineWidth: BrutalTheme.borderWidth)
            )
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(BrutalTheme.ink.opacity(0.9))
                    .offset(
                        x: configuration.isPressed ? 0 : BrutalTheme.shadowOffset,
                        y: configuration.isPressed ? 0 : BrutalTheme.shadowOffset
                    )
            )
            .offset(
                x: configuration.isPressed ? BrutalTheme.shadowOffset : 0,
                y: configuration.isPressed ? BrutalTheme.shadowOffset : 0
            )
            .animation(.easeOut(duration: 0.08), value: configuration.isPressed)
    }
}

extension View {
    func brutalCard(cornerRadius: CGFloat = BrutalTheme.cornerRadius, accent: Color = BrutalTheme.surface) -> some View {
        modifier(BrutalCardModifier(cornerRadius: cornerRadius, accent: accent))
    }

    func brutalBadge(color: Color) -> some View {
        self
            .font(.system(.caption, design: .rounded, weight: .black))
            .textCase(.uppercase)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(
                Capsule().fill(color)
            )
            .overlay(
                Capsule().stroke(BrutalTheme.ink, lineWidth: 1.5)
            )
    }
}
