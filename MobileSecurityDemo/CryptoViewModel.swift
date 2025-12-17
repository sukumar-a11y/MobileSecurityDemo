import Foundation
import SwiftUI
import CryptoKit
import Combine

@MainActor
final class CryptoViewModel: ObservableObject {
    @Published var inputText: String = ""
    @Published var hashedText: String = ""
    @Published var encryptedBase64: String = ""
    @Published var decryptedText: String = ""
    @Published var signatureBase64: String = ""
    @Published var verifyResult: String = ""

    private let crypto = CryptoService.shared
    private let keychain = KeychainService.shared

    // We'll persist symmetric key and signing private key in keychain
    private let symService = "com.demo.symkey"
    private let symAccount = "symkey"
    private let signingService = "com.demo.signing"
    private let signingAccount = "signing"

    private var symmetricKey: SymmetricKey? {
        didSet {
            if let key = symmetricKey {
                // store rawRepresentation
                let data = key.withUnsafeBytes { Data($0) }
                _ = keychain.save(data: data, service: symService, account: symAccount)
            } else {
                _ = keychain.delete(service: symService, account: symAccount)
            }
        }
    }

    private var signingPrivateKey: P256.Signing.PrivateKey? {
        didSet {
            if let key = signingPrivateKey {
                let data = key.rawRepresentation
                _ = keychain.save(data: data, service: signingService, account: signingAccount)
            } else {
                _ = keychain.delete(service: signingService, account: signingAccount)
            }
        }
    }

    init() {
        loadKeysFromKeychain()
    }

    private func loadKeysFromKeychain() {
        if let data = keychain.read(service: symService, account: symAccount) {
            symmetricKey = SymmetricKey(data: data)
        }
        if let data = keychain.read(service: signingService, account: signingAccount) {
            if let priv = try? P256.Signing.PrivateKey(rawRepresentation: data) {
                signingPrivateKey = priv
            }
        }
    }

    func generateKeys() {
        symmetricKey = crypto.generateSymmetricKey()
        let pair = crypto.generateSigningKeyPair()
        signingPrivateKey = pair.privateKey
    }

    func clearKeys() {
        symmetricKey = nil
        signingPrivateKey = nil
        hashedText = ""
        encryptedBase64 = ""
        decryptedText = ""
        signatureBase64 = ""
        verifyResult = ""
    }

    func computeHash() {
        let data = Data(inputText.utf8)
        hashedText = crypto.hashSHA256(data: data)
    }

    func encryptText() {
        guard let key = symmetricKey else { return }
        do {
            let data = Data(inputText.utf8)
            let cipher = try crypto.encrypt(plaintext: data, using: key)
            encryptedBase64 = cipher.base64EncodedString()
        } catch {
            encryptedBase64 = "Encryption failed: \(error.localizedDescription)"
        }
    }

    func decryptText() {
        guard let key = symmetricKey, let cipherData = Data(base64Encoded: encryptedBase64) else { return }
        do {
            let plain = try crypto.decrypt(ciphertext: cipherData, using: key)
            decryptedText = String(decoding: plain, as: UTF8.self)
        } catch {
            decryptedText = "Decryption failed: \(error.localizedDescription)"
        }
    }

    func signText() {
        guard let priv = signingPrivateKey else { return }
        do {
            let data = Data(inputText.utf8)
            let sig = try crypto.sign(data: data, using: priv)
            signatureBase64 = sig.base64EncodedString()
        } catch {
            signatureBase64 = "Sign failed: \(error.localizedDescription)"
        }
    }

    func verifySignature() {
        guard let signingPubData = signingPrivateKey?.publicKey.rawRepresentation else { return }
        guard let sigData = Data(base64Encoded: signatureBase64) else { return }
        let pubKey = try? P256.Signing.PublicKey(rawRepresentation: signingPubData)
        let ok = crypto.verify(signature: sigData, data: Data(inputText.utf8), publicKey: pubKey!)
        verifyResult = ok ? "Signature valid" : "Signature INVALID"
    }
}
