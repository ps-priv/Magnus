import Foundation
import UIKit

public enum HtmlHelper {

    /// Czy HTML zawiera widoczny tekst (po usunięciu znaczników, encji spacji i białych znaków).
    public static func hasVisibleText(_ html: String?) -> Bool {
        guard let html else { return false }
        return !plainText(fromHTML: html).isEmpty
    }

    /// Czy treść zawiera znaczniki HTML (w przeciwnym razie to zwykły tekst z łamaniem linii).
    public static func containsHTMLTags(_ text: String) -> Bool {
        text.range(of: "<[a-zA-Z/][^>]*>", options: .regularExpression) != nil
    }

    /// Tekst bez znaczników HTML – fallback, gdy parsowanie się nie uda.
    /// Zwykły tekst (bez znaczników) zachowuje łamanie linii.
    public static func plainText(fromHTML html: String) -> String {
        guard containsHTMLTags(html) else {
            return html.replacingOccurrences(of: "\r\n", with: "\n")
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return html.replacingOccurrences(of: "<[^>]+>", with: " ", options: .regularExpression)
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Renderuje HTML do `AttributedString` z podaną czcionką i kolorem tekstu.
    /// Parser HTML `NSAttributedString` wymaga głównego wątku.
    @MainActor
    public static func attributedString(fromHTML html: String,
                                        fontFamily: String,
                                        fontSize: CGFloat,
                                        colorHex: String) -> AttributedString? {
        // Zwykły tekst: escapujemy znaki specjalne i zamieniamy nowe linie na <br>,
        // bo parser HTML zamienia je na spacje.
        let body = containsHTMLTags(html) ? html : html
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\n", with: "<br>")
        let styled = """
        <style>body{font-family:'\(fontFamily)',-apple-system;font-size:\(Int(fontSize))px;color:#\(colorHex);}</style>\(body)
        """
        guard let data = styled.data(using: .utf8),
              let ns = try? NSMutableAttributedString(
                data: data,
                options: [.documentType: NSAttributedString.DocumentType.html,
                          .characterEncoding: String.Encoding.utf8.rawValue],
                documentAttributes: nil)
        else { return nil }

        // Parser dokleja końcowy znak nowej linii – usuwamy go.
        while ns.string.hasSuffix("\n") {
            ns.deleteCharacters(in: NSRange(location: ns.length - 1, length: 1))
        }
        return try? AttributedString(ns, including: \.uiKit)
    }
}
