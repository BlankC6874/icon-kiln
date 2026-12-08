import XCTest
import ImageIO
import IconKilnCore

final class PNGIconTests: XCTestCase {
    func testTransparentLogoAtEverySize() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("experiments/apple-icon/samples/logo.png")
        let source = try PNGIcon(file: url)
        for size in PNGIcon.sizes {
            let data = try source.render(size: size)
            let output = try XCTUnwrap(CGImageSourceCreateWithData(data as CFData, nil))
            let image = try XCTUnwrap(CGImageSourceCreateImageAtIndex(output, 0, nil))
            XCTAssertEqual(image.width, size)
            XCTAssertEqual(image.height, size)
            XCTAssertNotEqual(image.alphaInfo, .none)
        }
        XCTAssertThrowsError(try source.render(size: 0))
    }

    func testMalformedAndOversizedInput() {
        XCTAssertThrowsError(try PNGIcon(data: Data("not a PNG".utf8)))
        XCTAssertThrowsError(try PNGIcon(data: Data(repeating: 0, count: PNGIcon.maxBytes + 1)))
    }
}
