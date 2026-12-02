import SwiftUI

public extension Color {
    /// Creates a color from a hexadecimal RGB string.
    ///
    /// - Parameter hex: A color in `#RRGGBB` format. The `#` is optional.
    ///   Invalid input produces black.
    init(hex: String) {
        let digits = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        let value = UInt64(digits, radix: 16) ?? 0
        self.init(
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255
        )
    }
}
