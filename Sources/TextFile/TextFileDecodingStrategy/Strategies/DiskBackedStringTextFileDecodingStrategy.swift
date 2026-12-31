//
//  DiskBackedStringTextFileDecodingStrategy.swift
//  SwiftTextFile • https://github.com/orchetect/swift-textfile
//  © 2026 Steffan Andrews • Licensed under MIT License
//

#if canImport(Darwin)
import struct Foundation.Data
import protocol Foundation.DataProtocol
import class Foundation.FileManager
import class Foundation.NSNumber
import class Foundation.NSString
import struct Foundation.URL
import struct Foundation.UUID
#else
import class Foundation.NSString
import struct FoundationEssentials.Data
import protocol FoundationEssentials.DataProtocol
import class FoundationEssentials.FileManager
import struct FoundationEssentials.URL
import struct FoundationEssentials.UUID
#endif

/// `String`-based text file encoding detection.
/// Uses the `String(contentsOfFile:usedEncoding:)` API which requires decoding text file content
/// from a file on disk.
///
/// This method is available on all platforms, but requires writing the text file data to disk if it does
/// not already exist as a file.
///
/// > Important:
/// >
/// > This strategy is not typically meant to be used as a primary general-purpose decoding strategy.
/// > It is designed to be used as a conditional part of a broader text decoding heuristic.
/// > It is recommended to use the `SmartTextFileDecodingStrategy` as a primary decoding strategy.
public struct DiskBackedStringTextFileDecodingStrategy {
    public var convertLineEndings: Bool

    public init(convertLineEndings: Bool = true) {
        self.convertLineEndings = convertLineEndings
    }
}

extension DiskBackedStringTextFileDecodingStrategy: Equatable { }

extension DiskBackedStringTextFileDecodingStrategy: Hashable { }

extension DiskBackedStringTextFileDecodingStrategy: Sendable { }

extension DiskBackedStringTextFileDecodingStrategy: TextFileDecodingStrategy {
    public func decodeText(in data: Data) throws(TextFileDecodeError) -> PlainTextFile {
        let (textFileURL, isTemporaryFile) = try writeTemporaryFileIfNecessary(data: data, fileURL: nil)

        defer {
            // cleanup file on disk
            if isTemporaryFile { try? FileManager.default.removeItem(at: textFileURL) }
        }

        return try decodeText(in: data, fileURL: textFileURL)
    }

    public func decodeText(in data: Data, fileURL: URL) throws(TextFileDecodeError) -> PlainTextFile {
        do {
            // decode
            var usedEncoding: String.Encoding = .utf8
            let text = try String(contentsOfFile: fileURL.path, usedEncoding: &usedEncoding)
            let encoding = usedEncoding

            // validation
            switch encoding {
            case .utf16, .utf16BigEndian, .utf16LittleEndian:
                guard data.count.isMultiple(of: 2) else {
                    throw TextFileDecodeError.fileReadError(underlyingError: nil)
                }
            case .utf32, .utf32BigEndian, .utf32LittleEndian:
                guard data.count.isMultiple(of: 4) else {
                    throw TextFileDecodeError.fileReadError(underlyingError: nil)
                }
            default:
                break
            }

            // process
            var decoded = PlainTextFile(content: text, encoding: encoding)
            if convertLineEndings { decoded.content = decoded.content.fixedLineBreaks }
            return decoded
        } catch {
            throw .fileReadError(underlyingError: error)
        }
    }

    public func decodeText(fileURL: URL) throws(TextFileDecodeError) -> PlainTextFile {
        let data: Data
        do {
            data = try Data(contentsOf: fileURL)
        } catch {
            throw .fileReadError(underlyingError: error)
        }
        return try decodeText(in: data, fileURL: fileURL)
    }
}

// MARK: - Utilities

extension DiskBackedStringTextFileDecodingStrategy {
    func writeTemporaryFileIfNecessary(data: Data, fileURL: URL?) throws(TextFileDecodeError) -> (url: URL, isTemporary: Bool) {
        if let fileURL,
           let (isExists, isDirectory) = fileURL.fileURLStatus,
           isExists,
           !isDirectory
        {
            // file URL is valid and usable
            return (url: fileURL, isTemporary: false)
        } else {
            // write out to a file on disk, as this String API requires reading from a file
            let temporaryFileURL: URL = .temporaryDirectoryBackCompat
                .appendingPathComponent("\(UUID().uuidString).txt")
            do {
                try data.write(to: temporaryFileURL)
            } catch {
                throw .fileWriteError(underlyingError: error)
            }
            return (url: temporaryFileURL, isTemporary: true)
        }
    }
}

// MARK: - Static Constructors

extension TextFileDecodingStrategy where Self == DiskBackedStringTextFileDecodingStrategy {
    /// `String`-based text file encoding detection.
    /// Uses the `String(contentsOfFile:usedEncoding:)` API which requires decoding text file content
    /// from a file on disk.
    ///
    /// This method is available on all platforms, but requires writing the text file data to disk if it does
    /// not already exist as a file.
    ///
    /// > Important:
    /// >
    /// > This strategy is not typically meant to be used as a primary general-purpose decoding strategy.
    /// > It is designed to be used as a conditional part of a broader text decoding heuristic.
    /// > It is recommended to use the `SmartTextFileDecodingStrategy` as a primary decoding strategy.
    public static func diskBackedString(convertLineEndings: Bool = true) -> DiskBackedStringTextFileDecodingStrategy {
        DiskBackedStringTextFileDecodingStrategy(convertLineEndings: convertLineEndings)
    }
}
