import SwiftUI

/// Spare's bespoke "organized home" palette — deep teal grounds the app with a sense of order,
/// warm sand and clay accents keep it feeling human rather than clinical. Deliberately distinct
/// from Whoseturn's warm marigold/coral/plum palette and from the app-factory default
/// black/white/blue combo.
enum SPColor {
    static let linen = Color(red: 0.96, green: 0.94, blue: 0.90)
    static let ink = Color(red: 0.13, green: 0.16, blue: 0.16)
    static let teal = Color(red: 0.11, green: 0.30, blue: 0.31)
    static let tealDeep = Color(red: 0.07, green: 0.20, blue: 0.21)
    static let sand = Color(red: 0.82, green: 0.66, blue: 0.45)
    static let clay = Color(red: 0.78, green: 0.42, blue: 0.32)
    static let mist = Color(red: 0.84, green: 0.89, blue: 0.88)
    static let sage = Color(red: 0.52, green: 0.62, blue: 0.53)

    /// Cycled per-zone colors for the zone-picker grid.
    static let zonePalette: [Color] = [teal, clay, sage, sand,
                                       Color(red: 0.30, green: 0.44, blue: 0.46),
                                       Color(red: 0.62, green: 0.34, blue: 0.30)]
}

enum SPFont {
    static func title(_ size: CGFloat = 28) -> Font { .system(size: size, weight: .bold, design: .rounded) }
    static func heading(_ size: CGFloat = 20) -> Font { .system(size: size, weight: .semibold, design: .rounded) }
    static func body(_ size: CGFloat = 16) -> Font { .system(size: size, weight: .regular, design: .rounded) }
}

/// Rounded, calm button style shared across the app.
struct SPButtonStyle: ButtonStyle {
    var background: Color = SPColor.teal
    var foreground: Color = .white

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(SPFont.heading(17))
            .foregroundStyle(foreground)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(background, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

/// A background view that dismisses the keyboard on tap-outside. Placed behind form content so
/// taps that land anywhere except an active control resign the responder.
struct KeyboardDismissBackground: View {
    var body: some View {
        Color.clear
            .contentShape(Rectangle())
            .onTapGesture {
                UIApplication.shared.sendAction(
                    #selector(UIResponder.resignFirstResponder),
                    to: nil, from: nil, for: nil
                )
            }
    }
}

extension View {
    /// Wraps the view with a full-size tap-to-dismiss-keyboard background. Use on any screen
    /// with a text field.
    func dismissesKeyboardOnTap() -> some View {
        self.background(KeyboardDismissBackground())
    }
}
