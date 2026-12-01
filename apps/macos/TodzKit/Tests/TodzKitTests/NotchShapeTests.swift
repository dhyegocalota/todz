import CoreGraphics
import SwiftUI
import Testing
@testable import TodzKit

private let shapeWidth = 440
private let shapeHeight = 200
private let earRadius: CGFloat = 16
private let bottomRadius: CGFloat = 28
private let topRow = 1
private let belowTheEarRow = Int(earRadius) + 2
private let bottomRow = shapeHeight - 2

@MainActor private func opaqueColumns(atRow row: Int) throws -> ClosedRange<Int> {
    let renderer = ImageRenderer(content: NotchShape(earRadius: earRadius, bottomRadius: bottomRadius).fill(Color.black).frame(width: CGFloat(shapeWidth), height: CGFloat(shapeHeight)))
    renderer.scale = 1
    let image = try #require(renderer.cgImage)
    let bytesPerRow = shapeWidth * 4
    var pixels = [UInt8](repeating: 0, count: bytesPerRow * shapeHeight)
    let context = try #require(CGContext(data: &pixels, width: shapeWidth, height: shapeHeight, bitsPerComponent: 8, bytesPerRow: bytesPerRow, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
    context.draw(image, in: CGRect(x: 0, y: 0, width: shapeWidth, height: shapeHeight))
    let columns = (0 ..< shapeWidth).filter { pixels[row * bytesPerRow + $0 * 4 + 3] > 127 }
    let first = try #require(columns.first)
    let last = try #require(columns.last)
    return first ... last
}

@MainActor @Suite struct NotchShapeTests {
    @Test func theTopEdgeIsWiderThanTheBodyByTheEarRadiusOnEachSide() throws {
        let top = try opaqueColumns(atRow: topRow)
        let body = try opaqueColumns(atRow: belowTheEarRow)
        #expect(top.count > body.count)
        #expect(body.lowerBound >= Int(earRadius) - 1)
        #expect(top.lowerBound <= Int(earRadius) / 2)
    }

    @Test func theEarsCurveOutwardSoTheRunNarrowsDownTheEar() throws {
        let rows = try (0 ..< Int(earRadius)).map { try opaqueColumns(atRow: $0).count }
        #expect(rows == rows.sorted(by: >))
    }

    @Test func theBottomCornersAreRoundedInward() throws {
        let body = try opaqueColumns(atRow: belowTheEarRow)
        let bottom = try opaqueColumns(atRow: bottomRow)
        #expect(bottom.count < body.count - Int(bottomRadius))
    }
}
