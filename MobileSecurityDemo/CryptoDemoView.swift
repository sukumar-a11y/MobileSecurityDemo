import SwiftUI

struct CryptoDemoView: View {
    @StateObject private var vm = CryptoViewModel()

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Input")) {
                    TextField("Type text...", text: $vm.inputText)
                    HStack {
                        Button("Hash") { vm.computeHash() }
                        Spacer()
                        Text(vm.hashedText).font(.caption).lineLimit(1)
                    }
                }

                Section(header: Text("Symmetric Encryption")) {
                    HStack {
                        Button("Generate Keys") { vm.generateKeys() }
                        Spacer()
                    }

                    HStack {
                        Button("Encrypt") { vm.encryptText() }
                        Spacer()
                        Text(vm.encryptedBase64).font(.caption).lineLimit(1)
                    }

                    HStack {
                        Button("Decrypt") { vm.decryptText() }
                        Spacer()
                        Text(vm.decryptedText).font(.caption)
                    }
                }

                Section(header: Text("Signing")) {
                    HStack {
                        Button("Sign") { vm.signText() }
                        Spacer()
                        Text(vm.signatureBase64).font(.caption).lineLimit(1)
                    }

                    HStack {
                        Button("Verify") { vm.verifySignature() }
                        Spacer()
                        Text(vm.verifyResult).font(.caption)
                    }
                }

                Section(header: Text("Notes")) {
                    Text("This demo shows basic cryptography: hashing (SHA-256), symmetric authenticated encryption (ChaChaPoly), signing (P-256), and secure storage of keys in the iOS Keychain.")
                        .font(.caption)
                }
            }
            .navigationTitle("Mobile Security Demo")
        }
    }
}

#Preview {
    CryptoDemoView()
}
