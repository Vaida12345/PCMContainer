//
//  ChromaTests.swift
//  MediaKit
//
//  Created by Vaida on 2026-04-01.
//

import Testing
import PCMContainer
import FinderItem
import MultiArray


@Suite
struct ChromaTests {
    
    @Test func increment() async throws {
        let source = try FinderItem.bundleItem(forResource: "increment", withExtension: "m4a", subdirectory: "Resources", in: .module)
        let chroma = try await source.load(.pcm).mono().chroma()
        Attachment.record(chroma.values.rendered()!)
    }
    
    @Test func dynamicTimeWarping() async throws {
        let lhs = try FinderItem.bundleItem(forResource: "increment", withExtension: "m4a", subdirectory: "Resources", in: .module)
        let rhs = try FinderItem.bundleItem(forResource: "increment_slow", withExtension: "m4a", subdirectory: "Resources", in: .module)
        let lChroma = try await lhs.load(.pcm).mono().chroma()
        let rChroma = try await rhs.load(.pcm).mono().chroma()
        let warping = lChroma.dynamicTimeWarping(to: rChroma)
        print(warping)
    }
}
