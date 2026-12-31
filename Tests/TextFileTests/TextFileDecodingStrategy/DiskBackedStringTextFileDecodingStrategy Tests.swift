//
//  DiskBackedStringTextFileDecodingStrategy Tests.swift
//  SwiftTextFile • https://github.com/orchetect/swift-textfile
//  © 2026 Steffan Andrews • Licensed under MIT License
//

#if canImport(Darwin)
import struct Foundation.Data
#else
import struct FoundationEssentials.Data
#endif

import Testing
import TextFile

/// This suite tests the implementation of the `DiskBackedStringTextFileDecodingStrategy` strategy.
struct DiskBackedStringTextFileDecodingStrategy_Tests {
    /// Tests in-memory string decoding.
    @Test
    func emptyStringInMemory() throws {
        let decoded = try PlainTextFile(data: Data(), strategy: .diskBackedString())
        #expect(decoded == PlainTextFile(content: ""))
    }

    @Test(arguments: [.utf8, .utf16, .utf16BigEndian, .utf16LittleEndian, .utf32, .utf32BigEndian, .utf32LittleEndian] as [String.Encoding])
    func stringInMemoryBOM(encoding: String.Encoding) throws {
        let string = "Café\r\n🐹" // \r\n = CR LF
        // `.data(using:)` adds BOM for `.utf16` and `.utf32`, but not the endian-specific variants
        let stringData = try #require(string.data(using: encoding))
        let bom = if let bom = encoding.byteOrderMark { bom.data } else { Data() }
        let data = if stringData.starts(with: bom) { stringData } else { bom + stringData }
        print(data.map { UInt8($0) }.map { String($0, radix: 16) }.joined(separator: " "))

        // don't convert line endings
        do {
            let decoded = try PlainTextFile(data: data, strategy: .diskBackedString(convertLineEndings: false))
            #expect(decoded.content == string)
            #expect(decoded.encoding.isCompatible(with: encoding))
        }

        // convert line endings
        do {
            let decoded = try PlainTextFile(data: data, strategy: .diskBackedString(convertLineEndings: true))
            #expect(decoded.content == "Café\n🐹")
            #expect(decoded.encoding.isCompatible(with: encoding))
        }
    }

    /// Expect an error for truncated big-endian UTF-16 file data.
    @Test
    func truncatedUTF16BigEndian() throws {
        let bom: [UInt8] = [0xFE, 0xFF]

        #expect(throws: (any Error).self) {
            // correct BOM, but malformed text content that follows (wrong byte count)
            _ = try PlainTextFile(data: Data(bom + [0x00]), strategy: .diskBackedString())
        }
        do {
            let decoded = try PlainTextFile(data: Data(bom + [0x00, 0x41]), strategy: .diskBackedString())
            #expect(decoded.content == "A")
            #expect(decoded.encoding.isCompatible(with: .utf16))

        }
        #expect(throws: (any Error).self) {
            // correct BOM, but malformed text content that follows (wrong byte count)
            _ = try PlainTextFile(data: Data(bom + [0x00, 0x41, 0x00]), strategy: .diskBackedString())
        }
    }

    /// Expect an error for truncated little-ending UTF-16 file data.
    @Test
    func truncatedUTF16LittleEndian() throws {
        let bom: [UInt8] = [0xFF, 0xFE]

        #expect(throws: (any Error).self) {
            // correct BOM, but malformed text content that follows (wrong byte count)
            _ = try PlainTextFile(data: Data(bom + [0x41]), strategy: .diskBackedString())
        }
        do {
            let decoded = try PlainTextFile(data: Data(bom + [0x41, 0x00]), strategy: .diskBackedString())
            #expect(decoded.content == "A")
            #expect(decoded.encoding.isCompatible(with: .utf16))

        }
        #expect(throws: (any Error).self) {
            // correct BOM, but malformed text content that follows (wrong byte count)
            _ = try PlainTextFile(data: Data(bom + [0x41, 0x00, 0x41]), strategy: .diskBackedString())
        }
    }

    /// Expect an error for truncated big-endian UTF-32 file data.
    @Test
    func truncatedUTF32BigEndian() throws {
        let bom: [UInt8] = [0x00, 0x00, 0xFE, 0xFF]

        #expect(throws: (any Error).self) {
            // correct BOM, but malformed text content that follows (wrong byte count)
            _ = try PlainTextFile(data: Data(bom + [0x00]), strategy: .diskBackedString())
        }
        #expect(throws: (any Error).self) {
            // correct BOM, but malformed text content that follows (wrong byte count)
            _ = try PlainTextFile(data: Data(bom + [0x00, 0x00]), strategy: .diskBackedString())
        }
        #expect(throws: (any Error).self) {
            // correct BOM, but malformed text content that follows (wrong byte count)
            _ = try PlainTextFile(data: Data(bom + [0x00, 0x00, 0x00]), strategy: .diskBackedString())
        }
        do {
            let decoded = try PlainTextFile(data: Data(bom + [0x00, 0x00, 0x00, 0x41]), strategy: .diskBackedString())
            #expect(decoded.content == "A")
            #expect(decoded.encoding.isCompatible(with: .utf32))

        }
        #expect(throws: (any Error).self) {
            // correct BOM, but malformed text content that follows (wrong byte count)
            _ = try PlainTextFile(data: Data(bom + [0x00, 0x00, 0x00, 0x41, 0x00]), strategy: .diskBackedString())
        }
    }

    /// Expect an error for truncated little-ending UTF-32 file data.
    @Test
    func truncatedUTF32LittleEndian() throws {
        let bom: [UInt8] = [0xFF, 0xFE, 0x00, 0x00]

        #expect(throws: (any Error).self) {
            // correct BOM, but malformed text content that follows (wrong byte count)
            _ = try PlainTextFile(data: Data(bom + [0x41]), strategy: .diskBackedString())
        }
        #expect(throws: (any Error).self) {
            // correct BOM, but malformed text content that follows (wrong byte count)
            _ = try PlainTextFile(data: Data(bom + [0x41, 0x00]), strategy: .diskBackedString())
        }
        #expect(throws: (any Error).self) {
            // correct BOM, but malformed text content that follows (wrong byte count)
            _ = try PlainTextFile(data: Data(bom + [0x41, 0x00, 0x00]), strategy: .diskBackedString())
        }
        do {
            let decoded = try PlainTextFile(data: Data(bom + [0x41, 0x00, 0x00, 0x00]), strategy: .diskBackedString())
            #expect(decoded.content == "A")
            #expect(decoded.encoding.isCompatible(with: .utf32))

        }
        #expect(throws: (any Error).self) {
            // correct BOM, but malformed text content that follows (wrong byte count)
            _ = try PlainTextFile(data: Data(bom + [0x41, 0x00, 0x00, 0x00, 0x41]), strategy: .diskBackedString())
        }
    }
}

// MARK: - Helpers

extension String.Encoding {
    fileprivate func isCompatible(with other: Self) -> Bool {
        switch self {
        case .utf16:
            other == .utf16 || other == .utf16BigEndian || other == .utf16LittleEndian
        case .utf16BigEndian:
            other == .utf16 || other == .utf16BigEndian
        case .utf16LittleEndian:
            other == .utf16 || other == .utf16LittleEndian
        case .utf32:
            other == .utf32 || other == .utf32BigEndian || other == .utf32LittleEndian
        case .utf32BigEndian:
            other == .utf32 || other == .utf32BigEndian
        case .utf32LittleEndian:
            other == .utf32 || other == .utf32LittleEndian
        default:
            self == other
        }
    }
}
