import CoreGraphics
import XCTest
@testable import Vector

final class RoundedPathTests: XCTestCase {

    func testClosedRectangleRoundsAllFourCornersAndStaysClosed() throws {
        let rectangle = CGRect(x: 0, y: 0, width: 10, height: 8)
        let input = VectorPath(cgPath: CGPath(rect: rectangle, transform: nil), closed: true)

        let rounded = input.round(cornerRadius: 1)
        let contours = rounded.subPaths()
        XCTAssertEqual(contours.count, 1)
        XCTAssertTrue(try XCTUnwrap(contours.first).closed)
        XCTAssertTrue(rounded.contains(CGPoint(x: 5, y: 4)))
        for corner in [
            CGPoint(x: 0.1, y: 0.1), CGPoint(x: 9.9, y: 0.1),
            CGPoint(x: 9.9, y: 7.9), CGPoint(x: 0.1, y: 7.9),
        ] {
            XCTAssertFalse(rounded.contains(corner), "Corner at \(corner) was not rounded")
        }
    }

    func testOpenPolylineKeepsItsEndpoints() {
        let start = CGPoint(x: 1, y: 2)
        let end = CGPoint(x: 6, y: 7)
        let input = VectorPath.line(points: [start, CGPoint(x: 6, y: 2), end])

        let rounded = input.round(cornerRadius: 1)
        let contours = rounded.subPaths()
        XCTAssertEqual(contours.count, 1)
        XCTAssertEqual(contours.first?.closed, false)
        XCTAssertEqual(rounded.cgPath.currentPoint, end)
        var firstPoint: CGPoint?
        rounded.cgPath.applyWithBlock { element in
            if firstPoint == nil, element.pointee.type == .moveToPoint {
                firstPoint = element.pointee.points.pointee
            }
        }
        XCTAssertEqual(firstPoint, start)
    }
}
