//
//  TextFileDecodingStrategy Tests.swift
//  SwiftTextFile • https://github.com/orchetect/swift-textfile
//  © 2026 Steffan Andrews • Licensed under MIT License
//

import Testing
import TextFile

/// This suite tests generic methods and protocol implementations for the `TextFileDecodingStrategy`
/// protocol. This suite does not test implementation of the decoding logic of any particular strategy.
/// Specific decoding strategy decoding implementation tests are located elsewhere in the test target.
struct TextFileDecodingStrategy_Tests {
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
            SmartTextFileDecodingStrategy(allowLossy: true, convertLineEndings: true)
                == SmartTextFileDecodingStrategy(allowLossy: true, convertLineEndings: true)
        )

        #expect(
            SmartTextFileDecodingStrategy(allowLossy: true, convertLineEndings: true)
                != SmartTextFileDecodingStrategy(allowLossy: false, convertLineEndings: true)
        )

        #expect(
            ExplicitTextFileDecodingStrategy(encoding: .utf8)
                != SmartTextFileDecodingStrategy(allowLossy: true, convertLineEndings: true)
        )

        #expect(
            AnyTextFileDecodingStrategy(.smart(allowLossy: true))
                == AnyTextFileDecodingStrategy(.smart(allowLossy: true))
        )

        #expect(
            AnyTextFileDecodingStrategy(.smart(allowLossy: true))
                != AnyTextFileDecodingStrategy(.smart(allowLossy: false))
        )

        #expect(
            AnyTextFileDecodingStrategy(.smart(allowLossy: true))
                != AnyTextFileDecodingStrategy(.diskBackedString())
        )
    }

    @Test
    func equatable_any() {
        let lhs: any TextFileDecodingStrategy = .smart(allowLossy: true)
        let rhs: any TextFileDecodingStrategy = .smart(allowLossy: true)

        #expect(lhs == rhs)
        #expect(lhs == .smart(allowLossy: true))
        #expect(lhs != .smart(allowLossy: false))
        #expect(SmartTextFileDecodingStrategy(allowLossy: true) == rhs)
        #expect(SmartTextFileDecodingStrategy(allowLossy: false) != rhs)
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
            SmartTextFileDecodingStrategy(allowLossy: true, convertLineEndings: true)
                .isEqual(to: SmartTextFileDecodingStrategy(allowLossy: true, convertLineEndings: true))
        )

        #expect(
            !SmartTextFileDecodingStrategy(allowLossy: true, convertLineEndings: true)
                .isEqual(to: SmartTextFileDecodingStrategy(allowLossy: false, convertLineEndings: true))
        )

        #expect(
            !ExplicitTextFileDecodingStrategy(encoding: .utf8)
                .isEqual(to: SmartTextFileDecodingStrategy(allowLossy: true, convertLineEndings: true))
        )

        #expect(
            AnyTextFileDecodingStrategy(.smart(allowLossy: true))
                .isEqual(to: AnyTextFileDecodingStrategy(.smart(allowLossy: true)))
        )

        #expect(
            !AnyTextFileDecodingStrategy(.smart(allowLossy: true))
                .isEqual(to: AnyTextFileDecodingStrategy(.smart(allowLossy: false)))
        )

        #expect(
            !AnyTextFileDecodingStrategy(.smart(allowLossy: true))
                .isEqual(to: AnyTextFileDecodingStrategy(.diskBackedString()))
        )
    }

    @Test
    func isEqualTo_any() {
        let lhs: any TextFileDecodingStrategy = .smart(allowLossy: true)
        let rhs: any TextFileDecodingStrategy = .smart(allowLossy: true)

        #expect(lhs.isEqual(to: rhs))
        #expect(lhs.isEqual(to: .smart(allowLossy: true)))
        #expect(!lhs.isEqual(to: .smart(allowLossy: false)))
        #expect(SmartTextFileDecodingStrategy(allowLossy: true).isEqual(to: rhs))
        #expect(!SmartTextFileDecodingStrategy(allowLossy: false).isEqual(to: rhs))
    }
}
