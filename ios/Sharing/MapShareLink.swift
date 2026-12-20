import Foundation

enum MapShareLink {
    static func parse(_ text: String) -> URL? {
        guard text.count <= 2000,
              let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)
        else { return nil }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        for match in detector.matches(in: text, range: range) {
            guard let url = match.url, url.scheme == "https", url.user == nil,
                  url.password == nil, url.port == nil || url.port == 443,
                  let host = url.host?.lowercased() else { continue }
            switch host {
            case "www.google.com", "google.com":
                if url.path == "/maps" || url.path.hasPrefix("/maps/") { return url }
            case "maps.google.com": return url
            case "maps.app.goo.gl": if url.path.count > 1 { return url }
            case "goo.gl": if url.path.hasPrefix("/maps/") { return url }
            default: break
            }
        }
        return nil
    }
}
