//
//  StringTextFileDecodingStrategy.swift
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
import struct FoundationEssentials.CocoaError
import struct FoundationEssentials.Data
import struct FoundationEssentials.URL
#endif

/// String-based text file encoding detection.
/// On Apple platforms, decoding in-memory data uses a temporary file.
public struct StringTextFileDecodingStrategy {
    public var convertLineEndings: Bool

    public init(convertLineEndings: Bool = true) {
        self.convertLineEndings = convertLineEndings
    }
}

extension StringTextFileDecodingStrategy: Equatable { }

extension StringTextFileDecodingStrategy: Hashable { }

extension StringTextFileDecodingStrategy: Sendable { }

extension StringTextFileDecodingStrategy: TextFileDecodingStrategy {
    public func decodeText(in data: Data) throws(TextFileDecodeError) -> PlainTextFile {
        #if canImport(Darwin)
        let (textFileURL, isTemporaryFile) = try writeTemporaryFileIfNecessary(data: data, fileURL: nil)

        defer {
            // cleanup file on disk
            if isTemporaryFile { try? FileManager.default.removeItem(at: textFileURL) }
        }

        return try decodeText(in: data, fileURL: textFileURL)
        #else
        // Let Foundation handle the byte order and consume the BOM.
        let encoding: String.Encoding = switch data.byteOrderMarkPrefix {
        case .utf32BigEndian, .utf32LittleEndian: .utf32
        case .utf16BigEndian, .utf16LittleEndian: data.count.isMultiple(of: 2) ? .utf16 : .utf8
        case .utf8, nil: .utf8
        }

        guard var text = String(data: data, encoding: encoding) else {
            throw .fileReadError(underlyingError: CocoaError(.fileReadCorruptFile))
        }
        if convertLineEndings { text = text.fixedLineBreaks }
        return PlainTextFile(content: text, encoding: encoding)
        #endif
    }

    public func decodeText(in data: Data, fileURL: URL) throws(TextFileDecodeError) -> PlainTextFile {
        do {
            var usedEncoding: String.Encoding = .utf8
            let text = try String(contentsOfFile: fileURL.path, usedEncoding: &usedEncoding)
            let encoding = usedEncoding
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

#if canImport(Darwin)
extension StringTextFileDecodingStrategy {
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
#endif

// MARK: - Static Constructors

extension TextFileDecodingStrategy where Self == StringTextFileDecodingStrategy {
    /// String-based text file encoding detection.
    public static func string(convertLineEndings: Bool = true) -> StringTextFileDecodingStrategy {
        StringTextFileDecodingStrategy(convertLineEndings: convertLineEndings)
    }
}
