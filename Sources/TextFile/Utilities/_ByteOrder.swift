//
//  _ByteOrder.swift
//  SwiftTextFile • https://github.com/orchetect/swift-textfile
//  © 2026 Steffan Andrews • Licensed under MIT License
//

// TODO: Conditionally refactor using Swift's new ByteOrder type introduced in anyAppleOS 27

/// Binary data byte order (endianness).
enum _ByteOrder {
    /// Little-endian byte order. (default for Apple platforms)
    case littleEndian

    /// Big-endian byte order.
    case bigEndian
}

extension _ByteOrder: Equatable { }

extension _ByteOrder: Hashable { }

extension _ByteOrder: Sendable { }

#if canImport(Darwin)

import var Foundation.NS_BigEndian
import var Foundation.NS_LittleEndian
import func Foundation.NSHostByteOrder

extension _ByteOrder {
    private static func getByteOrder() -> Self {
        switch NSHostByteOrder() {
        case NS_BigEndian: .bigEndian
        case NS_LittleEndian: .littleEndian
        default: fatalError("Unknown system byte ordering.")
        }
    }
}

#elseif canImport(CoreFoundation)

import var CoreFoundation.CFByteOrderBigEndian
import func CoreFoundation.CFByteOrderGetCurrent
import var CoreFoundation.CFByteOrderLittleEndian

extension _ByteOrder {
    private static func getByteOrder() -> Self {
        switch CFByteOrderGetCurrent() {
        case Int(CFByteOrderBigEndian.rawValue): .bigEndian
        case Int(CFByteOrderLittleEndian.rawValue): .littleEndian
        default: fatalError("Unknown system byte ordering.")
        }
    }
}

#else

extension _ByteOrder {
    private static func getByteOrder() -> Self {
        fatalError("Unknown system byte ordering.")
    }
}

#endif

extension _ByteOrder {
    /// Returns the current system hardware's byte order (endianness).
    @inline(__always)
    static let platformDefault: Self = getByteOrder()
}
