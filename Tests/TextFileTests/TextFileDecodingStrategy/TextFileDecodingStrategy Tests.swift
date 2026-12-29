//
//  TextFileDecodingStrategy Tests.swift
//  SwiftTextFile • https://github.com/orchetect/swift-textfile
//  © 2026 Steffan Andrews • Licensed under MIT License
//

#if !canImport(Darwin)
import struct FoundationEssentials.CocoaError
import struct FoundationEssentials.Data
#endif
import Testing
import TextFile

struct TextFileDecodingStrategy_Tests {
    #if !canImport(Darwin)
    @Test
    func stringInMemoryUTF8() throws {
        let empty = try PlainTextFile(data: Data(), strategy: .string())
        #expect(empty == PlainTextFile(content: ""))

        let decoded = try PlainTextFile(data: Data("Café\r\n🐹".utf8), strategy: .string())
        #expect(decoded == PlainTextFile(content: "Café\n🐹"))
    }

    @Test(arguments: [
        (ByteOrderMark.utf8, String.Encoding.utf8),
        (ByteOrderMark.utf16BigEndian, String.Encoding.utf16),
        (ByteOrderMark.utf16LittleEndian, String.Encoding.utf16),
        (ByteOrderMark.utf32BigEndian, String.Encoding.utf32),
        (ByteOrderMark.utf32LittleEndian, String.Encoding.utf32)
    ])
    func stringInMemoryBOM(bom: ByteOrderMark, encoding: String.Encoding) throws {
        let payload = try #require("Café\r\n🐹".data(using: bom.encoding))
        let data = (Data([0]) + bom.data + payload).dropFirst()
        let expected = try #require(String(data: data, encoding: encoding))
        let decoded = try PlainTextFile(data: data, strategy: .string(convertLineEndings: false))
        #expect(decoded == PlainTextFile(content: expected, encoding: encoding))
    }

    @Test
    func stringInMemoryTruncatedUTF16() throws {
        do {
            _ = try PlainTextFile(data: Data([0xFE, 0xFF, 0x61]), strategy: .string())
            Issue.record("Expected a read error for truncated UTF-16.")
        } catch TextFileDecodeError.fileReadError(let error) {
            #expect((error as? CocoaError)?.code == .fileReadCorruptFile)
        }
    }
    #endif

    @Test
    func equatable() {
        #expect(
            ExplicitTextFileDecodingStrategy(encoding: .utf8)
                == ExplicitTextFileDecodingStrategy(encoding: .utf8)
        )

        #expect(
            ExplicitTextFileDecodingStrategy(encoding: .utf8)
                != ExplicitTextFileDecodingStrategy(encoding: .utf16)
        )

        #expect(
            HybridTextFileDecodingStrategy(allowLossy: true, convertLineEndings: true)
                == HybridTextFileDecodingStrategy(allowLossy: true, convertLineEndings: true)
        )

        #expect(
            HybridTextFileDecodingStrategy(allowLossy: true, convertLineEndings: true)
                != HybridTextFileDecodingStrategy(allowLossy: false, convertLineEndings: true)
        )

        #expect(
            ExplicitTextFileDecodingStrategy(encoding: .utf8)
                != HybridTextFileDecodingStrategy(allowLossy: true, convertLineEndings: true)
        )

        #expect(
            AnyTextFileDecodingStrategy(.hybrid(allowLossy: true))
                == AnyTextFileDecodingStrategy(.hybrid(allowLossy: true))
        )

        #expect(
            AnyTextFileDecodingStrategy(.hybrid(allowLossy: true))
                != AnyTextFileDecodingStrategy(.hybrid(allowLossy: false))
        )

        #expect(
            AnyTextFileDecodingStrategy(.hybrid(allowLossy: true))
                != AnyTextFileDecodingStrategy(.string())
        )
    }

    @Test
    func equatable_any() {
        let lhs: any TextFileDecodingStrategy = .hybrid(allowLossy: true)
        let rhs: any TextFileDecodingStrategy = .hybrid(allowLossy: true)

        #expect(lhs == rhs)
        #expect(lhs == .hybrid(allowLossy: true))
        #expect(lhs != .hybrid(allowLossy: false))
        #expect(HybridTextFileDecodingStrategy(allowLossy: true) == rhs)
        #expect(HybridTextFileDecodingStrategy(allowLossy: false) != rhs)
    }

    @Test
    func isEqualTo() {
        #expect(
            ExplicitTextFileDecodingStrategy(encoding: .utf8)
                .isEqual(to: ExplicitTextFileDecodingStrategy(encoding: .utf8))
        )

        #expect(
            !ExplicitTextFileDecodingStrategy(encoding: .utf8)
                .isEqual(to: ExplicitTextFileDecodingStrategy(encoding: .utf16))
        )

        #expect(
            HybridTextFileDecodingStrategy(allowLossy: true, convertLineEndings: true)
                .isEqual(to: HybridTextFileDecodingStrategy(allowLossy: true, convertLineEndings: true))
        )

        #expect(
            !HybridTextFileDecodingStrategy(allowLossy: true, convertLineEndings: true)
                .isEqual(to: HybridTextFileDecodingStrategy(allowLossy: false, convertLineEndings: true))
        )

        #expect(
            !ExplicitTextFileDecodingStrategy(encoding: .utf8)
                .isEqual(to: HybridTextFileDecodingStrategy(allowLossy: true, convertLineEndings: true))
        )

        #expect(
            AnyTextFileDecodingStrategy(.hybrid(allowLossy: true))
                .isEqual(to: AnyTextFileDecodingStrategy(.hybrid(allowLossy: true)))
        )

        #expect(
            !AnyTextFileDecodingStrategy(.hybrid(allowLossy: true))
                .isEqual(to: AnyTextFileDecodingStrategy(.hybrid(allowLossy: false)))
        )

        #expect(
            !AnyTextFileDecodingStrategy(.hybrid(allowLossy: true))
                .isEqual(to: AnyTextFileDecodingStrategy(.string()))
        )
    }

    @Test
    func isEqualTo_any() {
        let lhs: any TextFileDecodingStrategy = .hybrid(allowLossy: true)
        let rhs: any TextFileDecodingStrategy = .hybrid(allowLossy: true)

        #expect(lhs.isEqual(to: rhs))
        #expect(lhs.isEqual(to: .hybrid(allowLossy: true)))
        #expect(!lhs.isEqual(to: .hybrid(allowLossy: false)))
        #expect(HybridTextFileDecodingStrategy(allowLossy: true).isEqual(to: rhs))
        #expect(!HybridTextFileDecodingStrategy(allowLossy: false).isEqual(to: rhs))
    }
}
