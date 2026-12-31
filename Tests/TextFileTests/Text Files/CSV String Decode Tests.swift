//
//  CSV String Decode Tests.swift
//  SwiftTextFile • https://github.com/orchetect/swift-textfile
//  © 2026 Steffan Andrews • Licensed under MIT License
//

import class Foundation.Bundle
import Testing
import TestingExtensions
@testable import TextFile

/// This suite tests:
/// - decoding text file data for most supported text encodings, and then
/// - parses the CSV formatted text.
///
/// All tests in the suite run twice, first testing in-memory file content data and
/// then testing loading the file on disk instead.
struct CSV_StringDecode_Tests {
    // MARK: - MacRoman

    @Test(arguments: [true, false])
    func accentedCharacters_MacRoman_content(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.macRoman_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // parse CSV
        let csv = try isInMemory ? CSV(data: data) : CSV(file: url)

        #if canImport(Darwin)
        #expect(csv.table[safeRow: 1, col: 0] == "Cliché")
        #expect(csv.table[safeRow: 1, col: 1] == "Français")
        #expect(csv.table[safeRow: 2, col: 0] == "Frères")
        #expect(csv.table[safeRow: 2, col: 1] == "Piñata")
        #else
        withKnownIssue(
            "MacRoman text decoding does not seem to work on Linux, even though the encoding is successfully detected as MacRoman."
        ) {
            #expect(csv.table[safeRow: 1, col: 0] == "Cliché")
        }
        #endif
    }

    @Test(arguments: [true, false])
    func accentedCharacters_MacRoman_rawText(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.macRoman_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // parse CSV
        let csv = try isInMemory ? CSV(data: data) : CSV(file: url)

        // generate raw text
        let resourceData = try resource.data()
        let csvData = csv.text.data(using: .macOSRoman)
        #expect(csvData == resourceData)
    }

    @Test(arguments: [true, false])
    func accentedCharacters_MacRoman_encoding_string(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.macRoman_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // check detected encoding
        let strategy: some TextFileDecodingStrategy = .diskBackedString()
        let preferredEncoding: String.Encoding = .macOSRoman // String API can't auto-detect MacRoman, must specify it
        let decoded = try isInMemory
            ? PlainTextFile(data: data, strategy: strategy, preferring: preferredEncoding)
            : PlainTextFile(url: url, strategy: strategy, preferring: preferredEncoding)
        #expect(decoded.encoding == .macOSRoman)
    }

    #if canImport(Darwin)
    @Test(arguments: [true, false])
    func accentedCharacters_MacRoman_encoding_nsString(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.macRoman_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()
        
        // check detected encoding
        let strategy: some TextFileDecodingStrategy = .nsString()
        let preferredEncoding: String.Encoding = .macOSRoman // NSString API can't auto-detect MacRoman, must specify it
        let decoded = try isInMemory
            ? PlainTextFile(data: data, strategy: strategy, preferring: preferredEncoding)
            : PlainTextFile(url: url, strategy: strategy, preferring: preferredEncoding)
        #expect(decoded.encoding == .macOSRoman)
    }
    #endif

    // MARK: - UTF-8

    @Test(arguments: [true, false])
    func accentedCharacters_utf8_content(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf8_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // parse CSV
        let csv = try isInMemory ? CSV(data: data) : CSV(file: url)

        #expect(csv.table[safeRow: 1, col: 0] == "Cliché")
        #expect(csv.table[safeRow: 1, col: 1] == "Français")
        #expect(csv.table[safeRow: 2, col: 0] == "Frères")
        #expect(csv.table[safeRow: 2, col: 1] == "Piñata")
    }

    @Test(arguments: [true, false])
    func accentedCharacters_utf8_rawText(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf8_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // parse CSV
        let csv = try isInMemory ? CSV(data: data) : CSV(file: url)

        // generate raw text
        let resourceData = try resource.data()
        let csvData = csv.text.data(using: .utf8)
        #expect(csvData == resourceData)
    }

    @Test(arguments: [true, false])
    func accentedCharacters_utf8_encoding_string(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf8_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // check detected encoding
        let strategy: some TextFileDecodingStrategy = .diskBackedString()
        let decoded = try isInMemory
            ? PlainTextFile(data: data, strategy: strategy)
            : PlainTextFile(url: url, strategy: strategy)
        #expect(decoded.encoding == .utf8)
    }

    #if canImport(Darwin)
    @Test(arguments: [true, false])
    func accentedCharacters_utf8_encoding_nsString(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf8_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // check detected encoding
        let strategy: some TextFileDecodingStrategy = .nsString()
        let decoded = try isInMemory
            ? PlainTextFile(data: data, strategy: strategy)
            : PlainTextFile(url: url, strategy: strategy)
        #expect(decoded.encoding == .utf8)
    }
    #endif

    // MARK: - UTF-8 with BOM

    @Test(arguments: [true, false])
    func accentedCharacters_utf8_BOM_content(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf8_BOM_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // parse CSV
        let csv = try isInMemory ? CSV(data: data) : CSV(file: url)

        #expect(csv.table[safeRow: 1, col: 0] == "Cliché")
        #expect(csv.table[safeRow: 1, col: 1] == "Français")
        #expect(csv.table[safeRow: 2, col: 0] == "Frères")
        #expect(csv.table[safeRow: 2, col: 1] == "Piñata")
    }

    @Test(arguments: [true, false])
    func accentedCharacters_utf8_BOM_rawText(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf8_BOM_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // parse CSV
        let csv = try isInMemory ? CSV(data: data) : CSV(file: url)

        // generate raw text
        let resourceData = try resource.data()
        let csvData = try #require(csv.text.data(using: .utf8))
        // BOM is not written to generated UTF-8 data
        #expect(csvData != resourceData)
        // data after BOM should still be identical
        let resourceDataPostBOMByteRange = resourceData.startIndex.advanced(by: ByteOrderMark.utf8.bytes.count)...
        #expect(csvData == resourceData[resourceDataPostBOMByteRange])
    }

    @Test(arguments: [true, false])
    func accentedCharacters_utf8_BOM_encoding_string(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf8_BOM_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // check detected encoding
        let strategy: some TextFileDecodingStrategy = .diskBackedString()
        let decoded = try isInMemory
            ? PlainTextFile(data: data, strategy: strategy)
            : PlainTextFile(url: url, strategy: strategy)
        #expect(decoded.encoding == .utf8)
    }

    #if canImport(Darwin)
    @Test(arguments: [true, false])
    func accentedCharacters_utf8_BOM_encoding_nsString(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf8_BOM_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // check detected encoding
        let strategy: some TextFileDecodingStrategy = .nsString()
        let decoded = try isInMemory
            ? PlainTextFile(data: data, strategy: strategy)
            : PlainTextFile(url: url, strategy: strategy)
        #expect(decoded.encoding == .utf8)
    }
    #endif

    // MARK: - UTF-16 Big-Endian

    @Test(arguments: [true, false])
    func accentedCharacters_utf16BE_content(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf16BE_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // parse CSV
        let csv = try isInMemory ? CSV(data: data) : CSV(file: url)

        #expect(csv.table[safeRow: 1, col: 0] == "Cliché")
        #expect(csv.table[safeRow: 1, col: 1] == "Français")
        #expect(csv.table[safeRow: 2, col: 0] == "Frères")
        #expect(csv.table[safeRow: 2, col: 1] == "Piñata")
    }

    @Test(arguments: [true, false])
    func accentedCharacters_utf16BE_rawText(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf16BE_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // parse CSV
        let csv = try isInMemory ? CSV(data: data) : CSV(file: url)

        // generate raw text
        let resourceData = try resource.data()
        let csvData = csv.text.data(using: .utf16BigEndian)
        #expect(csvData == resourceData)
    }

    @Test(arguments: [true, false])
    func accentedCharacters_utf16BE_encoding_string(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf16BE_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // check detected encoding
        withKnownIssue("String decoding API cannot auto-detect UTF-16 without a BOM.") {
            let strategy: some TextFileDecodingStrategy = .diskBackedString()
            let decoded = try isInMemory
                ? PlainTextFile(data: data, strategy: strategy)
                : PlainTextFile(url: url, strategy: strategy)
            _ = decoded
            // #expect(decoded.encoding == .utf16BigEndian)
        }
    }

    #if canImport(Darwin)
    @Test(arguments: [true, false])
    func accentedCharacters_utf16BE_encoding_nsString(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf16BE_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // check detected encoding
        withKnownIssue("NSString decoding API cannot auto-detect UTF-16 without a BOM.") {
            let strategy: some TextFileDecodingStrategy = .nsString()
            let decoded = try isInMemory
                ? PlainTextFile(data: data, strategy: strategy)
                : PlainTextFile(url: url, strategy: strategy)
            _ = decoded
            // #expect(decoded.encoding == .utf16BigEndian)
        }
    }
    #endif

    // MARK: - UTF-16 Big-Endian with BOM

    @Test(arguments: [true, false])
    func accentedCharacters_utf16BE_BOM_content(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf16BE_BOM_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // parse CSV
        let csv = try isInMemory ? CSV(data: data) : CSV(file: url)

        #expect(csv.table[safeRow: 1, col: 0] == "Cliché")
        #expect(csv.table[safeRow: 1, col: 1] == "Français")
        #expect(csv.table[safeRow: 2, col: 0] == "Frères")
        #expect(csv.table[safeRow: 2, col: 1] == "Piñata")
    }

    @Test(arguments: [true, false])
    func accentedCharacters_utf16BE_BOM_rawText(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf16BE_BOM_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // parse CSV
        let csv = try isInMemory ? CSV(data: data) : CSV(file: url)

        // generate raw text
        let resourceData = try resource.data()
        let csvData = csv.text.data(using: .utf16BigEndian)
        #expect(csvData == resourceData)
    }

    @Test(arguments: [true, false])
    func accentedCharacters_utf16BE_BOM_encoding_string(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf16BE_BOM_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // check detected encoding
        let strategy: some TextFileDecodingStrategy = .diskBackedString()
        let decoded = try isInMemory
            ? PlainTextFile(data: data, strategy: strategy)
            : PlainTextFile(url: url, strategy: strategy)
        #expect((decoded.encoding == .utf16BigEndian) || (decoded.encoding == .utf16))
    }

    #if canImport(Darwin)
    @Test(arguments: [true, false])
    func accentedCharacters_utf16BE_BOM_encoding_nsString(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf16BE_BOM_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // check detected encoding
        let strategy: some TextFileDecodingStrategy = .nsString()
        let decoded = try isInMemory
            ? PlainTextFile(data: data, strategy: strategy)
            : PlainTextFile(url: url, strategy: strategy)
        #expect((decoded.encoding == .utf16BigEndian) || (decoded.encoding == .utf16))
    }
    #endif

    // MARK: - UTF-16 Little-Endian

    @Test(arguments: [true, false])
    func accentedCharacters_utf16LE_content(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf16LE_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // parse CSV
        let csv = try isInMemory ? CSV(data: data) : CSV(file: url)

        #expect(csv.table[safeRow: 1, col: 0] == "Cliché")
        #expect(csv.table[safeRow: 1, col: 1] == "Français")
        #expect(csv.table[safeRow: 2, col: 0] == "Frères")
        #expect(csv.table[safeRow: 2, col: 1] == "Piñata")
    }

    @Test(arguments: [true, false])
    func accentedCharacters_utf16LE_rawText(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf16LE_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // parse CSV
        let csv = try isInMemory ? CSV(data: data) : CSV(file: url)

        // generate raw text
        let resourceData = try resource.data()
        let csvData = csv.text.data(using: .utf16LittleEndian)
        #expect(csvData == resourceData)
    }

    @Test(arguments: [true, false])
    func accentedCharacters_utf16LE_encoding_string(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf16LE_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // check detected encoding
        withKnownIssue("String decoding API cannot auto-detect UTF-16 without a BOM.") {
            let strategy: some TextFileDecodingStrategy = .diskBackedString()
            let decoded = try isInMemory
                ? PlainTextFile(data: data, strategy: strategy)
                : PlainTextFile(url: url, strategy: strategy)
            _ = decoded
            // #expect(decoded.encoding == .utf16LittleEndian)
        }
    }

    #if canImport(Darwin)
    @Test(arguments: [true, false])
    func accentedCharacters_utf16LE_encoding_nsString(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf16LE_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // check detected encoding
        withKnownIssue("NSString decoding API cannot auto-detect UTF-16 without a BOM.") {
            let strategy: some TextFileDecodingStrategy = .nsString()
            let decoded = try isInMemory
                ? PlainTextFile(data: data, strategy: strategy)
                : PlainTextFile(url: url, strategy: strategy)
            _ = decoded
            // #expect(decoded.encoding == .utf16LittleEndian)
        }
    }
    #endif

    // MARK: - UTF-16 Little-Endian with BOM

    @Test(arguments: [true, false])
    func accentedCharacters_utf16LE_BOM_content(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf16LE_BOM_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // parse CSV
        let csv = try isInMemory ? CSV(data: data) : CSV(file: url)

        #expect(csv.table[safeRow: 1, col: 0] == "Cliché")
        #expect(csv.table[safeRow: 1, col: 1] == "Français")
        #expect(csv.table[safeRow: 2, col: 0] == "Frères")
        #expect(csv.table[safeRow: 2, col: 1] == "Piñata")
    }

    @Test(arguments: [true, false])
    func accentedCharacters_utf16LE_BOM_rawText(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf16LE_BOM_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // parse CSV
        let csv = try isInMemory ? CSV(data: data) : CSV(file: url)

        // generate raw text
        let resourceData = try resource.data()
        let csvData = csv.text.data(using: .utf16LittleEndian)
        #expect(csvData == resourceData)
    }

    @Test(arguments: [true, false])
    func accentedCharacters_utf16LE_BOM_encoding_string(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf16LE_BOM_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // check detected encoding
        let strategy: some TextFileDecodingStrategy = .diskBackedString()
        let decoded = try isInMemory
            ? PlainTextFile(data: data, strategy: strategy)
            : PlainTextFile(url: url, strategy: strategy)
        #expect((decoded.encoding == .utf16LittleEndian) || (decoded.encoding == .utf16))
    }

    #if canImport(Darwin)
    @Test(arguments: [true, false])
    func accentedCharacters_utf16LE_BOM_encoding_nsString(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf16LE_BOM_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // check detected encoding
        let strategy: some TextFileDecodingStrategy = .nsString()
        let decoded = try isInMemory
            ? PlainTextFile(data: data, strategy: strategy)
            : PlainTextFile(url: url, strategy: strategy)
        #expect((decoded.encoding == .utf16LittleEndian) || (decoded.encoding == .utf16))
    }
    #endif

    // MARK: - UTF-32 Little-Endian

    @Test(arguments: [true, false])
    func accentedCharacters_utf32LE_content(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf32LE_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // parse CSV
        let csv = try isInMemory ? CSV(data: data) : CSV(file: url)

        #expect(csv.table[safeRow: 1, col: 0] == "Cliché")
        #expect(csv.table[safeRow: 1, col: 1] == "Français")
        #expect(csv.table[safeRow: 2, col: 0] == "Frères")
        #expect(csv.table[safeRow: 2, col: 1] == "Piñata")
    }

    @Test(arguments: [true, false])
    func accentedCharacters_utf32LE_rawText(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf32LE_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // parse CSV
        let csv = try isInMemory ? CSV(data: data) : CSV(file: url)

        // generate raw text
        let resourceData = try resource.data()
        let csvData = csv.text.data(using: .utf32LittleEndian)
        #expect(csvData == resourceData)
    }

    @Test(arguments: [true, false])
    func accentedCharacters_utf32LE_encoding_string(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf32LE_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // check detected encoding
        withKnownIssue("String decoding API cannot auto-detect UTF-32 without a BOM.") {
            let strategy: some TextFileDecodingStrategy = .diskBackedString()
            let decoded = try isInMemory
                ? PlainTextFile(data: data, strategy: strategy)
                : PlainTextFile(url: url, strategy: strategy)
            _ = decoded
            // #expect(decoded.encoding == .utf32LittleEndian)
        }
    }

    #if canImport(Darwin)
    @Test(arguments: [true, false])
    func accentedCharacters_utf32LE_encoding_nsString(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf32LE_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // check detected encoding
        withKnownIssue("NSString decoding API cannot auto-detect UTF-32 without a BOM.") {
            let strategy: some TextFileDecodingStrategy = .nsString()
            let decoded = try isInMemory
                ? PlainTextFile(data: data, strategy: strategy)
                : PlainTextFile(url: url, strategy: strategy)
            _ = decoded
            // #expect(decoded.encoding == .utf32LittleEndian)
        }
    }
    #endif

    // MARK: - UTF-32 Little-Endian with BOM

    @Test(arguments: [true, false])
    func accentedCharacters_utf32LE_BOM_content(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf32LE_BOM_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // parse CSV
        let csv = try isInMemory ? CSV(data: data) : CSV(file: url)

        #expect(csv.table[safeRow: 1, col: 0] == "Cliché")
        #expect(csv.table[safeRow: 1, col: 1] == "Français")
        #expect(csv.table[safeRow: 2, col: 0] == "Frères")
        #expect(csv.table[safeRow: 2, col: 1] == "Piñata")
    }

    @Test(arguments: [true, false])
    func accentedCharacters_utf32LE_BOM_rawText(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf32LE_BOM_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // parse CSV
        let csv = try isInMemory ? CSV(data: data) : CSV(file: url)

        // generate raw text
        let resourceData = try resource.data()
        let csvData = csv.text.data(using: .utf32LittleEndian)
        #expect(csvData == resourceData)
    }

    @Test(arguments: [true, false])
    func accentedCharacters_utf32LE_BOM_encoding_string(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf32LE_BOM_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // check detected encoding
        let strategy: some TextFileDecodingStrategy = .diskBackedString()
        let decoded = try isInMemory
            ? PlainTextFile(data: data, strategy: strategy)
            : PlainTextFile(url: url, strategy: strategy)
        #expect((decoded.encoding == .utf32LittleEndian) || (decoded.encoding == .utf32))
    }

    #if canImport(Darwin)
    @Test(arguments: [true, false])
    func accentedCharacters_utf32LE_BOM_encoding_nsString(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.utf32LE_BOM_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // check detected encoding
        let strategy: some TextFileDecodingStrategy = .nsString()
        let decoded = try isInMemory
            ? PlainTextFile(data: data, strategy: strategy)
            : PlainTextFile(url: url, strategy: strategy)
        #expect((decoded.encoding == .utf32LittleEndian) || (decoded.encoding == .utf32))
    }
    #endif

    // MARK: - Windows 1252

    @Test(arguments: [true, false])
    func accentedCharacters_windows1252_content(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.windows1252_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // parse CSV
        let csv = try isInMemory ? CSV(data: data) : CSV(file: url)

        #expect(csv.table[safeRow: 1, col: 0] == "Cliché")
        #expect(csv.table[safeRow: 1, col: 1] == "Français")
        #expect(csv.table[safeRow: 2, col: 0] == "Frères")
        #expect(csv.table[safeRow: 2, col: 1] == "Piñata")
    }

    @Test(arguments: [true, false])
    func accentedCharacters_windows1252_rawText(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.windows1252_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // parse CSV
        let csv = try isInMemory ? CSV(data: data) : CSV(file: url)

        // generate raw text
        let resourceData = try resource.data()
        let csvData = csv.text.data(using: .windowsCP1252)
        #expect(csvData == resourceData)
    }

    @Test(arguments: [true, false])
    func accentedCharacters_windows1252_encoding_string(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.windows1252_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // check detected encoding
        // TODO: add support for Windows 1252 decoding on Linux
        withKnownIssue("String decoding API doesn't recognize Windows 1252 encoding.") {
            let strategy: some TextFileDecodingStrategy = .diskBackedString()
            let decoded = try isInMemory
                ? PlainTextFile(data: data, strategy: strategy)
                : PlainTextFile(url: url, strategy: strategy)
            _ = decoded
            // #expect(decoded.encoding == .windowsCP1252)
        }
    }

    #if canImport(Darwin)
    @Test(arguments: [true, false])
    func accentedCharacters_windows1252_encoding_nsString(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.windows1252_AccentedCharacters_csv
        let url = try resource.url()
        let data = try resource.data()

        // check detected encoding
        let strategy: some TextFileDecodingStrategy = .nsString()
        let decoded = try isInMemory
            ? PlainTextFile(data: data, strategy: strategy)
            : PlainTextFile(url: url, strategy: strategy)
        #expect(decoded.encoding == .windowsCP1252)
    }
    #endif

    // MARK: - Windows 1252 with UTF-8 BOM (Malformed)

    /// This tests a scenario of a CSV file found in the wild that was malformed.
    /// The file was Windows 1252 encoded, but had a UTF-8 BOM errantly inserted at the start.
    @Test(arguments: [true, false])
    func accentedCharacters_windows1252_utf8BOM_content(isInMemory: Bool) throws {
        let resource = TestResource.TextFiles.windows1252_AccentedCharacters_WithUTF8BOM_csv
        let url = try resource.url()
        let data = try resource.data()

        // parse CSV
        let csv = try isInMemory ? CSV(data: data) : CSV(file: url)

        #expect(csv.table[safeRow: 1, col: 0] == "Cliché")
        #expect(csv.table[safeRow: 1, col: 1] == "Français")
        #expect(csv.table[safeRow: 2, col: 0] == "Frères")
        #expect(csv.table[safeRow: 2, col: 1] == "Piñata")
    }
}
