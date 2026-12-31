//
//  API-0.6.0.swift
//  SwiftTextFile • https://github.com/orchetect/swift-textfile
//  © 2026 Steffan Andrews • Licensed under MIT License
//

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
