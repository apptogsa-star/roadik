import Foundation

struct ShareChat {
    let reference: String
    let name: String
    let context: String
}

enum ShareServiceError: Error { case signedOut, unavailable }

final class ShareChatService {
    // Same API root as AppEndPoints.baseUrl; shared links never choose this URL.
    private let base = URL(string: "https://www.goroadik.com/api/v1/")!
    private let session = URLSession(configuration: .ephemeral)
    private var tasks: [URLSessionDataTask] = []

    func cancel() { tasks.forEach { $0.cancel() }; tasks.removeAll() }

    func recipients(completion: @escaping (Result<[ShareChat], Error>) -> Void) {
        seenPages.removeAll()
        role("buyer", page: 1, accumulated: [:]) { first in
            switch first {
            case .failure(let error): completion(.failure(error))
            case .success(let buyer):
                self.role("owner", page: 1,
                    accumulated: Dictionary(uniqueKeysWithValues: buyer.map { ($0.reference, $0) }),
                    completion: completion)
            }
        }
    }

    private func role(_ role: String, page: Int, accumulated: [String: ShareChat],
                      completion: @escaping (Result<[ShareChat], Error>) -> Void) {
        request("chats?role=\(role)&per_page=20&page=\(page)") { result in
            switch result {
            case .failure(let error):
                if role == "owner", (error as NSError).code == 403 {
                    completion(.success(Array(accumulated.values)))
                } else { completion(.failure(error)) }
            case .success(let body):
                let data = body["data"] ?? body
                let map = data as? [String: Any] ?? [:]
                let rows = (data as? [[String: Any]]) ??
                    (map["chats"] as? [[String: Any]]) ??
                    (map["items"] as? [[String: Any]]) ??
                    (map["data"] as? [[String: Any]]) ?? []
                var chats = accumulated
                for row in rows {
                    guard row["is_open"] as? Bool == true,
                          (row["channel"] as? String ?? "chat") == "chat",
                          let ref = row["reference"] as? String, !ref.isEmpty else { continue }
                    let counterparty = row["counterparty"] as? [String: Any] ?? [:]
                    chats[ref] = ShareChat(reference: ref,
                        name: counterparty["name"] as? String ?? ref,
                        context: row["context_label"] as? String ?? "")
                }
                // Empty/closed pages still count for pagination. Stop repeated pages.
                let signature = rows.compactMap { $0["reference"] as? String }.joined(separator: "|")
                let key = "\(role):\(signature)"
                if rows.count == 20 && !self.seenPages.contains(key) {
                    self.seenPages.insert(key)
                    self.role(role, page: page + 1, accumulated: chats, completion: completion)
                } else { completion(.success(Array(chats.values))) }
            }
        }
    }
    private var seenPages = Set<String>()

    func send(_ text: String, to chat: ShareChat,
              completion: @escaping (Result<Void, Error>) -> Void) {
        guard let ref = chat.reference.addingPercentEncoding(
            withAllowedCharacters: .alphanumerics) else {
            completion(.failure(ShareServiceError.unavailable)); return
        }
        request("chats/\(ref)/messages", message: text) { result in
            completion(result.map { _ in () })
        }
    }

    private func request(_ path: String, message: String? = nil,
                         completion: @escaping (Result<[String: Any], Error>) -> Void) {
        guard let token = SharingSessionStore.token, !token.isEmpty,
              let url = URL(string: path, relativeTo: base) else {
            completion(.failure(ShareServiceError.signedOut)); return
        }
        var request = URLRequest(url: url, timeoutInterval: 20)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue(SharingSessionStore.isArabic ? "ar" : "en",
                         forHTTPHeaderField: "Accept-Language")
        if let message = message {
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try? JSONSerialization.data(withJSONObject: ["message": message])
        }
        let task = session.dataTask(with: request) { data, response, error in
          DispatchQueue.main.async {
            if let error = error { completion(.failure(error)); return }
            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            if status == 401 {
                try? SharingSessionStore.save(token: nil)
                completion(.failure(ShareServiceError.signedOut)); return
            }
            guard (200..<300).contains(status), let data = data,
                  let body = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
                  body["status"] as? Bool != false else {
                completion(.failure(NSError(domain: "RoadikSharing", code: status))); return
            }
            completion(.success(body))
          }
        }
        tasks.append(task)
        task.resume()
    }
}
