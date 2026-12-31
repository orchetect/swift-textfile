//
//  PlainTextFile+Decode.swift
//  SwiftTextFile • https://github.com/orchetect/swift-textfile
//  © 2026 Steffan Andrews • Licensed under MIT License
//

#if canImport(Darwin)
import Foundation
#else
import FoundationEssentials
#endif

// MARK: - URL Init

extension PlainTextFile {
    /// Attempt to decode a text file on disk at the specified file URL.
    ///
    /// - Parameters:
    ///   - url: File URL to text file on disk.
    ///   - encoding: Optionally supply a text encoding if it is known.
    ///     If decoding fails or this parameter is `nil`, the default smart decoding strategy will be used to
    ///     attempt to auto-detect the text encoding.
    public init(
        url: URL,
        preferring encoding: String.Encoding? = nil
    ) throws(TextFileDecodeError) {
        // first attempt decoding with preferred encoding
        if let encoding,
           let decoded = try? ExplicitTextFileDecodingStrategy(encoding: encoding).decodeText(fileURL: url)
        {
            self = decoded
            return
        }

        let strategy: any TextFileDecodingStrategy = .default()
        self = try strategy.decodeText(fileURL: url)
    }

    /// Attempt to decode a text file on disk at the specified file URL.
    ///
    /// - Parameters:
    ///   - url: File URL to text file on disk.
    ///   - strategy: The text file decoding strategy used to decode the file. The smart decoding strategy
    ///     is recommended and will produce the best results.
    ///   - encoding: Optionally supply a text encoding if it is known.
    ///     If decoding fails or this parameter is `nil`, the default smart decoding strategy will be used to
    ///     attempt to auto-detect the text encoding.
    public init(
        url: URL,
        strategy: some TextFileDecodingStrategy,
        preferring encoding: String.Encoding? = nil
    ) throws(TextFileDecodeError) {
        // first attempt decoding with preferred encoding
        if let encoding,
           let decoded = try? ExplicitTextFileDecodingStrategy(encoding: encoding).decodeText(fileURL: url)
        {
            self = decoded
            return
        }

        self = try strategy.decodeText(fileURL: url)
    }
}

// MARK: - Data Init

extension PlainTextFile {
    /// Attempt to decode raw text file contents using the default smart encoding detection strategy.
    ///
    /// - Parameters:
    ///   - data: Raw (encoded) text file data.
    ///   - encoding: Optionally supply a text encoding if it is known.
    ///     If decoding fails or this parameter is `nil`, the default smart decoding strategy will be used to
    ///     attempt to auto-detect the text encoding.
    public init(
        data: Data,
        preferring encoding: String.Encoding? = nil
    ) throws(TextFileDecodeError) {
        // first attempt decoding with preferred encoding
        if let encoding,
           let decoded = try? ExplicitTextFileDecodingStrategy(encoding: encoding).decodeText(in: data)
        {
            self = decoded
            return
        }

        let strategy: any TextFileDecodingStrategy = .default()
        self = try strategy.decodeText(in: data)
    }

    /// Attempt to decode raw text file contents.
    ///
    /// - Parameters:
    ///   - data: Raw (encoded) text file data.
    ///   - strategy: The text file decoding strategy used to decode the file. The smart decoding strategy
    ///     is recommended and will produce the best results.
    ///   - encoding: Optionally supply a text encoding if it is known.
    ///     If decoding fails or this parameter is `nil`, the default smart decoding strategy will be used to
    ///     attempt to auto-detect the text encoding.
    public init(
        data: Data,
        strategy: some TextFileDecodingStrategy,
        preferring encoding: String.Encoding? = nil
    ) throws(TextFileDecodeError) {
        // first attempt decoding with preferred encoding
        if let encoding,
           let decoded = try? ExplicitTextFileDecodingStrategy(encoding: encoding).decodeText(in: data)
        {
            self = decoded
            return
        }

        self = try strategy.decodeText(in: data)
    }
}
