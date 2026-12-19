import CryptoKit
import Foundation
import Testing
@testable import TelemetryKit

/// The service's cross-language vector (sdk/protocol/vector.json). Copied verbatim: the key is a published
/// test key and the nonce is fixed, so neither is usable outside tests.
private enum Vector {
    static let key = "AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8"
    static let nonce = "ICEiIyQlJicoKSor"
    static let kid = "vector"
    static let aad = "telemetry:v1:vector:POST:/v1/ingest"
    static let plaintext = "{\"app\":\"com.runlumi.vector\",\"environment\":\"production\",\"platform\":\"ios\",\"events\":[]}"
    static let ciphertext = "qRjHABy6ICx5Ey_gs22alaUkhbLx5QCaA4ROPmvvMH8c_Ipq40BbrjbHTOIqZnu9gV6F4fQeAUO-Dh5pKt14sPoc72L55Me6qQ-fQtUpSkPvzG55KhYQEUQl77Zk7-_RDnqI-A"
}

@Suite("Envelope")
struct EnvelopeTests {
    private func vectorConfiguration() throws -> TelemetryConfiguration {
        try #require(TelemetryConfiguration(endpoint: testEndpoint, key: Vector.key, keyID: Vector.kid))
    }

    @Test("matches the service's published AES-GCM vector byte for byte")
    func matchesVector() throws {
        let nonceBytes = try #require(Base64URL.decode(Vector.nonce))
        let body = try TelemetryEnvelope.seal(
            Data(Vector.plaintext.utf8),
            using: vectorConfiguration(),
            nonce: AES.GCM.Nonce(data: nonceBytes)
        )
        let outer = try #require(JSONSerialization.jsonObject(with: body) as? [String: Any])
        #expect(outer["v"] as? Int == 1)
        #expect(outer["kid"] as? String == Vector.kid)
        #expect(outer["nonce"] as? String == Vector.nonce)
        #expect(outer["ciphertext"] as? String == Vector.ciphertext)
        #expect(Set(outer.keys) == ["v", "kid", "nonce", "ciphertext"])
    }

    @Test("the vector ciphertext opens with the documented AAD and not with another")
    func vectorOpensOnlyWithExactAAD() throws {
        let combined = try #require(Base64URL.decode(Vector.ciphertext))
        let nonce = try AES.GCM.Nonce(data: #require(Base64URL.decode(Vector.nonce)))
        let box = try AES.GCM.SealedBox(nonce: nonce, ciphertext: combined.dropLast(16), tag: combined.suffix(16))
        let key = try SymmetricKey(data: #require(Base64URL.decode(Vector.key)))
        let clear = try AES.GCM.open(box, using: key, authenticating: Data(Vector.aad.utf8))
        #expect(String(decoding: clear, as: UTF8.self) == Vector.plaintext)
        #expect(Data(Vector.aad.utf8) == TelemetryEnvelope.associatedData(keyID: Vector.kid))
        #expect(throws: (any Error).self) {
            try AES.GCM.open(box, using: key, authenticating: Data("telemetry:v1:other:POST:/v1/ingest".utf8))
        }
    }

    @Test("every seal uses a fresh nonce")
    func freshNonce() throws {
        let configuration = testConfiguration()
        let clear = Data(Vector.plaintext.utf8)
        let first = try TelemetryEnvelope.seal(clear, using: configuration)
        let second = try TelemetryEnvelope.seal(clear, using: configuration)
        #expect(first != second)
    }

    @Test("the envelope round-trips through an independent decryptor")
    func roundTrip() throws {
        let body = try TelemetryEnvelope.seal(Data("{\"app\":\"a\"}".utf8), using: testConfiguration())
        let batch = try open(body)
        #expect(batch.keyID == "v1")
        #expect(batch.json["app"] as? String == "a")
    }

    @Test("rejects a plaintext over 16 KiB")
    func rejectsOversizedPlaintext() throws {
        let big = Data(repeating: 0x61, count: TelemetryEnvelope.maxPlaintextBytes + 1)
        #expect(throws: TelemetryError.payloadTooLarge) {
            try TelemetryEnvelope.seal(big, using: testConfiguration())
        }
        let exact = Data(repeating: 0x61, count: TelemetryEnvelope.maxPlaintextBytes)
        #expect(throws: Never.self) { try TelemetryEnvelope.seal(exact, using: testConfiguration()) }
    }
}

@Suite("Base64URL")
struct Base64URLTests {
    @Test("encodes without padding using the URL alphabet")
    func encodes() {
        #expect(Base64URL.encode(Data([0xfb, 0xff, 0xfe])) == "-__-")
        #expect(Base64URL.encode(Data([0x01])) == "AQ")
        #expect(Base64URL.encode(Data()) == "")
    }

    @Test("decodes valid input and rejects anything else")
    func decodes() {
        #expect(Base64URL.decode("-__-") == Data([0xfb, 0xff, 0xfe]))
        #expect(Base64URL.decode("AQ") == Data([0x01]))
        #expect(Base64URL.decode("") == nil)
        #expect(Base64URL.decode("AQ==") == nil)
        #expect(Base64URL.decode("A+/A") == nil)
        #expect(Base64URL.decode("A") == nil)
        #expect(Base64URL.decode("AQ A") == nil)
    }
}
