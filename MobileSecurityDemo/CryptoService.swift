import Foundation
import CryptoKit

final class CryptoService {
    static let shared = CryptoService()
    private init() {}

    // Generate a 256-bit symmetric key
    func generateSymmetricKey() -> SymmetricKey {
        return SymmetricKey(size: .bits256)
    }

    // Encrypt using ChaChaPoly (authenticated encryption)
    func encrypt(plaintext: Data, using key: SymmetricKey) throws -> Data {
        let sealed = try ChaChaPoly.seal(plaintext, using: key)
        // `sealed.combined` is non-optional Data; return it directly
        return sealed.combined
    }

    // Decrypt ChaChaPoly combined data
    func decrypt(ciphertext: Data, using key: SymmetricKey) throws -> Data {
        let sealed = try ChaChaPoly.SealedBox(combined: ciphertext)
        return try ChaChaPoly.open(sealed, using: key)
    }

    // SHA-256 hash as hex string
    func hashSHA256(data: Data) -> String {
        let digest = SHA256.hash(data: data)
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    // Generate signing (P-256) key pair
    func generateSigningKeyPair() -> (privateKey: P256.Signing.PrivateKey, publicKey: P256.Signing.PublicKey) {
        let priv = P256.Signing.PrivateKey()
        return (priv, priv.publicKey)
    }

    // Sign data and return DER representation of signature
    func sign(data: Data, using privateKey: P256.Signing.PrivateKey) throws -> Data {
        let sig = try privateKey.signature(for: data)
        return sig.derRepresentation
    }

    // Verify signature (DER) using public key
    func verify(signature: Data, data: Data, publicKey: P256.Signing.PublicKey) -> Bool {
        guard let sig = try? P256.Signing.ECDSASignature(derRepresentation: signature) else { return false }
        return publicKey.isValidSignature(sig, for: data)
    }
}
