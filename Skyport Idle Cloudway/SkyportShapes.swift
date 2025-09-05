import SwiftUI

// MARK: - Generic Shapes

struct Starburst: Shape {
    let points: Int
    let innerRatio: CGFloat

    init(points: Int = 8, innerRatio: CGFloat = 0.4) {
        self.points = points
        self.innerRatio = innerRatio
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.width / 2, y: rect.height / 2)
        let radius = min(rect.width, rect.height) / 2
        let innerRadius = radius * innerRatio

        let angleIncrement = .pi * 2 / CGFloat(points * 2)

        for i in 0..<(points * 2) {
            let angle = CGFloat(i) * angleIncrement - .pi / 2
            let currentRadius = (i % 2 == 0) ? radius : innerRadius
            let x = center.x + cos(angle) * currentRadius
            let y = center.y + sin(angle) * currentRadius

            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }
        path.closeSubpath()
        return path
    }
}

struct GenericBadge: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height

        path.move(to: CGPoint(x: width * 0.5, y: 0))
        path.addQuadCurve(to: CGPoint(x: width, y: height * 0.5), control: CGPoint(x: width, y: 0))
        path.addQuadCurve(to: CGPoint(x: width * 0.5, y: height), control: CGPoint(x: width, y: height))
        path.addQuadCurve(to: CGPoint(x: 0, y: height * 0.5), control: CGPoint(x: 0, y: height))
        path.addQuadCurve(to: CGPoint(x: width * 0.5, y: 0), control: CGPoint(x: 0, y: 0))
        path.closeSubpath()

        return path
    }
}
