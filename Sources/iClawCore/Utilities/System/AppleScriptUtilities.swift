import Foundation

/// Utilities for safe AppleScript generation.
public enum AppleScriptUtilities {
    /// Escapes a string for use within an AppleScript string literal.
    ///
    /// Replaces backslashes, double quotes, and control characters with their
    /// AppleScript-compatible escape sequences.
    ///
    /// - Parameter string: The raw string to escape.
    /// - Returns: The escaped string safe for use as: "..."
    public static func escapeString(_ string: String) -> String {
        return string
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
            .replacingOccurrences(of: "\n", with: "\\n")
            .replacingOccurrences(of: "\r", with: "\\r")
    }
}
