import Foundation
import CryptoKit

// MARK: - Skyport Security Layer

class SkyportSecurityLayer {
    static let shared = SkyportSecurityLayer()

    private let keychainIdentifier = "com.skyport.app.keychain.v1"
    private let encryptionSalt = "SecureUniqueSaltForSkyportCloudway"

    private init() {}

    func generateSessionToken() -> String {
        let timestamp = Date().timeIntervalSince1970
        let randomBytes = Data((0..<24).map { _ in UInt8.random(in: .min ... .max) })
        let combined = "\(timestamp)-\(randomBytes.base64EncodedString())"
        return hashString(combined)
    }

    private func hashString(_ input: String) -> String {
        let data = Data(input.utf8)
        let hashed = SHA256.hash(data: data)
        return hashed.compactMap { String(format: "%02x", $0) }.joined()
    }

    func validateEndpoint(_ urlString: String) -> Bool {
        guard let url = URL(string: urlString) else { return false }

        let allowedDomains = ["skyporidcloud.com", "www.skyporidcloud.com"]
        guard let host = url.host, allowedDomains.contains(host) else {
            return false
        }

        return url.scheme == "https"
    }

    func encrypt(_ data: String) -> String {
        guard let dataToEncrypt = data.data(using: .utf8) else { return data }
        let key = SymmetricKey(data: Data(encryptionSalt.utf8))

        do {
            let sealedBox = try AES.GCM.seal(dataToEncrypt, using: key)
            return sealedBox.combined?.base64EncodedString() ?? data
        } catch {
            print("Encryption failed: \(error)")
            return data
        }
    }

    func decrypt(_ encryptedData: String) -> String {
        guard let dataToDecrypt = Data(base64Encoded: encryptedData) else { return encryptedData }
        let key = SymmetricKey(data: Data(encryptionSalt.utf8))

        do {
            let sealedBox = try AES.GCM.SealedBox(combined: dataToDecrypt)
            let decryptedData = try AES.GCM.open(sealedBox, using: key)
            return String(data: decryptedData, encoding: .utf8) ?? encryptedData
        } catch {
            print("Decryption failed: \(error)")
            return encryptedData
        }
    }
}

// MARK: - String Obfuscation Utilities

extension SkyportSecurityLayer {
    func obfuscate(_ input: String) -> String {
        guard let data = input.data(using: .utf8) else { return input }
        return data.base64EncodedString().reversed().map { String($0) }.joined()
    }

    func deobfuscate(_ input: String) -> String {
        let reversed = String(input.reversed())
        guard let data = Data(base64Encoded: reversed) else {
            return input
        }
        return String(data: data, encoding: .utf8) ?? input
    }
}
