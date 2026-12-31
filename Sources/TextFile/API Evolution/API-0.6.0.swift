//
//  API-0.6.0.swift
//  SwiftTextFile • https://github.com/orchetect/swift-textfile
//  © 2026 Steffan Andrews • Licensed under MIT License
//

// MARK: StringTextFileDecodingStrategy

@_documentation(visibility: internal)
@available(*, deprecated, renamed: "DiskBackedStringTextFileDecodingStrategy")
public typealias StringTextFileDecodingStrategy = DiskBackedStringTextFileDecodingStrategy

extension TextFileDecodingStrategy where Self == DiskBackedStringTextFileDecodingStrategy {
    @_documentation(visibility: internal)
    @available(*, deprecated, renamed: "diskBackedString")
    public static func string(convertLineEndings: Bool = true) -> DiskBackedStringTextFileDecodingStrategy {
        diskBackedString(convertLineEndings: convertLineEndings)
    }
}

// MARK: HybridTextFileDecodingStrategy

@_documentation(visibility: internal)
@available(*, deprecated, renamed: "SmartTextFileDecodingStrategy")
public typealias HybridTextFileDecodingStrategy = SmartTextFileDecodingStrategy

extension TextFileDecodingStrategy where Self == SmartTextFileDecodingStrategy {
    @_documentation(visibility: internal)
    @available(*, deprecated, renamed: "smart")
    public static func hybrid(allowLossy: Bool = true) -> SmartTextFileDecodingStrategy {
        smart(allowLossy: allowLossy)
    }
}
