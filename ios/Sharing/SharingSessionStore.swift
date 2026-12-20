import Foundation
import Security

enum SharingSessionStore {
    static let defaults = UserDefaults(suiteName: "group.com.goroadik.app.sharing")
    private static var keychainGroup: String? {
        Bundle.main.object(forInfoDictionaryKey: "RoadikSharingKeychainGroup") as? String
    }
    private static var query: [String: Any] {
        var value: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "com.goroadik.app.sharing",
            kSecAttrAccount as String: "session"]
        if let group = keychainGroup { value[kSecAttrAccessGroup as String] = group }
        return value
    }
    static var token: String? {
        var value = query
        value[kSecReturnData as String] = true
        value[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        guard SecItemCopyMatching(value as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }
    static func save(token: String?) throws {
        let previous = self.token
        if previous == token { return }
        let deletion = SecItemDelete(query as CFDictionary)
        guard deletion == errSecSuccess || deletion == errSecItemNotFound else {
            throw NSError(domain: NSOSStatusErrorDomain, code: Int(deletion))
        }
        if previous != token {
            defaults?.removeObject(forKey: "preferredReference")
            defaults?.removeObject(forKey: "preferredAt")
        }
        guard let token = token, !token.isEmpty else { return }
        var value = query
        value[kSecValueData as String] = Data(token.utf8)
        value[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        let status = SecItemAdd(value as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw NSError(domain: NSOSStatusErrorDomain, code: Int(status))
        }
    }
    static var preferredReference: String? {
        let age = Date().timeIntervalSince1970 - (defaults?.double(forKey: "preferredAt") ?? 0)
        guard age >= 0 && age < 600 else { return nil }
        return defaults?.string(forKey: "preferredReference")
    }
    static var isArabic: Bool {
        (defaults?.string(forKey: "locale") ?? Locale.preferredLanguages.first ?? "ar")
            .hasPrefix("ar")
    }
}
