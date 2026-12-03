//
//  ReadabilityTests.swift
//  PCMContainer
//
//  Created by Vaida on 2026-04-01.
//

import Testing
import FinderItem
import PCMContainer
import MultiArray
import Foundation
@preconcurrency import AVFoundation


/// Whether the git-ignored `Resources` folder is missing or empty, as in a fresh clone.
private let resourcesAreEmpty: Bool = {
    guard let url = Bundle.module.url(forResource: "Resources", withExtension: nil),
          let contents = try? FileManager.default.contentsOfDirectory(atPath: url.path) else { return true }
    return contents.filter { !$0.hasPrefix(".") }.isEmpty
}()


@Suite(.disabled(if: resourcesAreEmpty, "The Resources folder is empty."))
struct ReadabilityTests {
    
    static let files: [(name: String, extension: String)] = [
        ("increment", "m4a"),
        ("increment_slow", "m4a"),
        ("h264", "mov"),
    ]
    
    static func item(_ name: String, _ extension: String) throws -> FinderItem {
        try FinderItem.bundleItem(forResource: name, withExtension: `extension`, subdirectory: "Resources", in: .module)
    }
    
    /// `init(from:sampleRate:)` decodes the file.
    @Test(arguments: files)
    func initLoads(file: (name: String, extension: String)) async throws {
        let pcm = try await PCMContainer(from: Self.item(file.name, file.extension))
        
        #expect(pcm.sampleRate > 0)
        #expect(pcm.channelCount > 0)
        #expect(pcm.sampleCount > 0)
    }
    
    /// `chunks(from:)` streams the file in contiguous chunks that add up to `init(from:sampleRate:)`.
    @Test(arguments: files)
    func streamLoads(file: (name: String, extension: String)) async throws {
        let item = try Self.item(file.name, file.extension)
        let chunks = try await PCMContainer.chunks(from: item)
        
        #expect(chunks.sampleRate > 0)
        #expect(chunks.channelCount > 0)
        
        var chunkCount = 0
        var frameCount = 0
        for try await chunk in chunks {
            #expect(chunk.frames.lowerBound == frameCount)
            #expect(chunk.channelCount == chunks.channelCount)
            frameCount = chunk.frames.upperBound
            chunkCount += 1
        }
        
        #expect(chunkCount > 0)
        #expect(frameCount > 0)
        
        let pcm = try await PCMContainer(from: item)
        #expect(pcm.content.shape == [chunks.channelCount, frameCount])
    }
    
}
