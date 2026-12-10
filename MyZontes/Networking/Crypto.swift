// MyZontesClone/MyZontes/Networking/Crypto.swift
// 复刻自 MyZontes：RSA(PKCS1) + AES 混合加密
import Foundation
import Security
import CommonCrypto

enum ZTCrypto {

    // 从逆向样本提取的 RSA 公钥（DER/SPKI，4096 位）
    static let rsaPublicKeyB64 = """
    MIICIjANBgkqhkiG9w0BAQEFAAOCAg8AMIICCgKCAgEAokdHkk+FNCeKljsSNRCRlnTvPQyrAUduWKwF\
    I/GZpkn3QQSVGFT3PENx59wUyNRsqj3FAoJB6cVy/Zwho9XKeQCQgI+bzm93FH/XI4+oaXdlKv3FNlJ3\
    qkv3NmbiFxTgVfZPWQECHnLG28r0YqqOpOsv6qdRtGYiCiP/va1g8LT1x/EyDu8E1MV0sDsTMnN6Vyt9\
    fElFxkiNtaMi3G48dkFz6Z0xpD/3LbbzuNBiBYHtSvEc1I/n/2g36g8M78sZjp2ggMKNeOpWu6eG7Re/\
    8TNnOI7JYoCfBprOGCbyPzsjSTS6K+4zBAcPx/mv/KY32+KGfGNq4sBJH7l9Lg94zn5bM6GWPc1KbLYq\
    BieEhW4SABaKWB+Zbh+/PaPay4U5VoRkKy8ClGKxv8Ubx0ysb1G2UorEQ8Hp99C8ZxNsLviykBgI3mHH\
    xBC4qhoQzFjbleJLaaWJQJCaVFTenzr2OanXz7P/a+cbWhh8SGk9shXKLJvwop1nvQWR8tluLiz/erym\
    dW6UN87XMjysN7XcTRpNx/0B2wiKEZ9pttb+f/6NBVduyGjmoRxpDOcaorFbmpMVqW2MH0Obh1bSI3/i\
    QCQpnkOt96nPc9f0VnsMmt7wnk2hHc7+8sP6ItQyjrSKIXbDe6mmgPNB9ZAeBIwXZ02nwcqJOP3z4h5P\
    VCJVTIECAwEAAQ==
    """

    // MARK: - RSA 加密（PKCS1）

    /// 加载 SPKI DER 公钥
    static func loadRSAPublicKey() -> SecKey? {
        guard let data = Data(base64Encoded: rsaPublicKeyB64, options: [.ignoreUnknownCharacters]) else {
            return nil
        }
        let attributes: [CFString: Any] = [
            kSecAttrKeyType: kSecAttrKeyTypeRSA,
            kSecAttrKeyClass: kSecAttrKeyClassPublic,
            kSecAttrKeySizeInBits: 4096
        ]
        return SecKeyCreateWithData(data as CFData, attributes as CFDictionary, nil)
    }

    /// RSA PKCS1 加密，返回 Base64
    static func rsaEncrypt(_ plaintext: String) -> String? {
        guard let key = loadRSAPublicKey(),
              let data = plaintext.data(using: .utf8) else { return nil }

        var error: Unmanaged<CFError>?
        guard let encrypted = SecKeyCreateEncryptedData(
            key, .rsaEncryptionPKCS1, data as CFData, &error) as Data? else {
            return nil
        }
        return encrypted.base64EncodedString()
    }

    // MARK: - AES（CommonCrypto）

    /// AES-128/256 加密。mode 默认 CBC + PKCS7，key 16 字节时走 AES-128。
    static func aesEncrypt(_ data: Data, key: Data, iv: Data) -> Data? {
        guard key.count == kCCKeySizeAES128 || key.count == kCCKeySizeAES256 else { return nil }
        let bufferSize = data.count + kCCBlockSizeAES128
        var buffer = Data(count: bufferSize)
        var numBytesEncrypted = 0

        let status = key.withUnsafeBytes { keyBytes in
            iv.withUnsafeBytes { ivBytes in
                data.withUnsafeBytes { dataBytes in
                    buffer.withUnsafeMutableBytes { outBytes in
                        CCCrypt(
                            CCOperation(kCCEncrypt),
                            CCAlgorithm(kCCAlgorithmAES),
                            CCOptions(kCCOptionPKCS7Padding),
                            keyBytes.baseAddress, key.count,
                            ivBytes.baseAddress,
                            dataBytes.baseAddress, data.count,
                            outBytes.baseAddress, bufferSize,
                            &numBytesEncrypted
                        )
                    }
                }
            }
        }

        guard status == kCCSuccess else { return nil }
        return buffer.prefix(numBytesEncrypted)
    }

    /// 随机生成 AES key（16 字节）
    static func randomAESKey() -> Data {
        var bytes = [UInt8](repeating: 0, count: kCCKeySizeAES128)
        _ = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        return Data(bytes)
    }

    /// 随机 IV（16 字节）
    static func randomIV() -> Data {
        var bytes = [UInt8](repeating: 0, count: kCCBlockSizeAES128)
        _ = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        return Data(bytes)
    }

    // MARK: - 混合加密（还原 MSBOX 协议）

    /// 生成一次登录/业务加密：返回 (加密后的 Request-Data, 加密后的 aeskey)
    /// 协议：AES 加密业务 JSON → RSA 加密 AES key → Base64
    static func encryptPayload(_ jsonData: Data) -> (requestData: String, encryptedKey: String)? {
        let aesKey = randomAESKey()
        let iv = randomIV()
        // 业务数据 = iv + ciphertext（后端按此约定还原，需实测确认）
        guard let cipher = aesEncrypt(jsonData, key: aesKey, iv: iv) else { return nil }
        let body = iv + cipher
        let requestData = body.base64EncodedString()

        guard let encryptedKey = rsaEncrypt(aesKey.base64EncodedString()) else { return nil }
        return (requestData, encryptedKey)
    }
}
