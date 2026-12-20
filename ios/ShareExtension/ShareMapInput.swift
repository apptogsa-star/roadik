import Foundation

enum ShareMapInput {
    static func read(_ context: NSExtensionContext?, completion: @escaping (URL?) -> Void) {
        let providers = (context?.inputItems as? [NSExtensionItem] ?? [])
            .flatMap { $0.attachments ?? [] }
        read(providers, index: 0, completion: completion)
    }
    private static func read(_ providers: [NSItemProvider], index: Int,
                             completion: @escaping (URL?) -> Void) {
        guard index < providers.count else { completion(nil); return }
        let provider = providers[index]
        let type = ["public.url", "public.plain-text"].first {
            provider.hasItemConformingToTypeIdentifier($0)
        }
        guard let type = type else {
            read(providers, index: index + 1, completion: completion); return
        }
        provider.loadItem(forTypeIdentifier: type, options: nil) { item, _ in
            let text = (item as? URL)?.absoluteString ?? (item as? String) ??
                (item as? Data).flatMap { String(data: $0, encoding: .utf8) } ?? ""
            DispatchQueue.main.async {
                if let url = MapShareLink.parse(text) { completion(url) }
                else { read(providers, index: index + 1, completion: completion) }
            }
        }
    }
}
