import SwiftUI

// All icons / art are custom SwiftUI Shapes — no SF Symbols, no emoji, no system images.

// MARK: - Compass (loading splash spinner)

struct CaravanCompassShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let rOuter = min(rect.width, rect.height) / 2
        let rInner = rOuter * 0.62
        // Eight-point star (compass rose) drawn even-odd.
        let points = 8
        for i in 0..<points {
            let angle = Double(i) * (.pi * 2 / Double(points))
            let next = (Double(i) + 0.5) * (.pi * 2 / Double(points))
            let outer = CGPoint(x: c.x + CGFloat(cos(angle)) * rOuter, y: c.y + CGFloat(sin(angle)) * rOuter)
            let inner = CGPoint(x: c.x + CGFloat(cos(next)) * (rOuter * 0.32), y: c.y + CGFloat(sin(next)) * (rOuter * 0.32))
            if i == 0 { p.move(to: outer) } else { p.addLine(to: outer) }
            p.addLine(to: inner)
        }
        p.closeSubpath()
        p.addEllipse(in: CGRect(x: c.x - rInner * 0.4, y: c.y - rInner * 0.4, width: rInner * 0.8, height: rInner * 0.8))
        return p
    }
}

// MARK: - Camel mark (abstract, geometric — splash + brand)

struct CaravanCamelMark: View {
    var body: some View {
        GeometryReader { geo in
            let s = min(geo.size.width, geo.size.height)
            ZStack {
                // Two humps + body as a rounded silhouette.
                Path { p in
                    let bodyY = s * 0.62
                    p.move(to: CGPoint(x: s * 0.12, y: bodyY))
                    p.addQuadCurve(to: CGPoint(x: s * 0.40, y: s * 0.34),
                                   control: CGPoint(x: s * 0.24, y: s * 0.30))
                    p.addQuadCurve(to: CGPoint(x: s * 0.62, y: s * 0.34),
                                   control: CGPoint(x: s * 0.51, y: s * 0.60))
                    p.addQuadCurve(to: CGPoint(x: s * 0.86, y: bodyY),
                                   control: CGPoint(x: s * 0.74, y: s * 0.30))
                    p.addLine(to: CGPoint(x: s * 0.86, y: s * 0.78))
                    p.addLine(to: CGPoint(x: s * 0.12, y: s * 0.78))
                    p.closeSubpath()
                }
                .fill(CaravanPalette.terracotta)
                // Neck + head.
                Path { p in
                    p.move(to: CGPoint(x: s * 0.78, y: s * 0.52))
                    p.addQuadCurve(to: CGPoint(x: s * 0.92, y: s * 0.24),
                                   control: CGPoint(x: s * 0.95, y: s * 0.46))
                    p.addLine(to: CGPoint(x: s * 0.84, y: s * 0.22))
                    p.addQuadCurve(to: CGPoint(x: s * 0.70, y: s * 0.52),
                                   control: CGPoint(x: s * 0.78, y: s * 0.40))
                    p.closeSubpath()
                }
                .fill(CaravanPalette.terracottaDeep)
                // Gold sun behind.
                Circle()
                    .fill(CaravanPalette.gold.opacity(0.0))
                    .frame(width: 1, height: 1)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }
}

// MARK: - Tab bar icons

struct CaravanTabMarketIcon: View {
    var color: Color
    var size: CGFloat = 24
    var body: some View {
        ZStack {
            // Stall awning (triangle stripes) over a counter.
            Path { p in
                p.move(to: CGPoint(x: size * 0.12, y: size * 0.40))
                p.addLine(to: CGPoint(x: size * 0.50, y: size * 0.16))
                p.addLine(to: CGPoint(x: size * 0.88, y: size * 0.40))
                p.closeSubpath()
            }
            .fill(color)
            RoundedRectangle(cornerRadius: size * 0.06)
                .fill(color.opacity(0.55))
                .frame(width: size * 0.62, height: size * 0.30)
                .offset(y: size * 0.18)
        }
        .frame(width: size, height: size)
    }
}

struct CaravanTabCaravanIcon: View {
    var color: Color
    var size: CGFloat = 24
    var body: some View {
        ZStack {
            // Wagon body.
            RoundedRectangle(cornerRadius: size * 0.10)
                .fill(color)
                .frame(width: size * 0.66, height: size * 0.34)
                .offset(y: -size * 0.04)
            // Two wheels.
            Circle().fill(color.opacity(0.55)).frame(width: size * 0.22, height: size * 0.22)
                .offset(x: -size * 0.18, y: size * 0.24)
            Circle().fill(color.opacity(0.55)).frame(width: size * 0.22, height: size * 0.22)
                .offset(x: size * 0.18, y: size * 0.24)
        }
        .frame(width: size, height: size)
    }
}

struct CaravanTabContractsIcon: View {
    var color: Color
    var size: CGFloat = 24
    var body: some View {
        ZStack {
            // Scroll / parchment.
            RoundedRectangle(cornerRadius: size * 0.10)
                .fill(color)
                .frame(width: size * 0.54, height: size * 0.68)
            VStack(spacing: size * 0.08) {
                ForEach(0..<3, id: \.self) { _ in
                    Capsule().fill(CaravanPalette.panel).frame(width: size * 0.34, height: size * 0.05)
                }
            }
        }
        .frame(width: size, height: size)
    }
}

struct CaravanTabAwardsIcon: View {
    var color: Color
    var size: CGFloat = 24
    var body: some View {
        ZStack {
            Circle().fill(color).frame(width: size * 0.52, height: size * 0.52).offset(y: -size * 0.08)
            // Ribbon tails.
            Path { p in
                p.move(to: CGPoint(x: size * 0.40, y: size * 0.52))
                p.addLine(to: CGPoint(x: size * 0.34, y: size * 0.86))
                p.addLine(to: CGPoint(x: size * 0.50, y: size * 0.72))
                p.addLine(to: CGPoint(x: size * 0.66, y: size * 0.86))
                p.addLine(to: CGPoint(x: size * 0.60, y: size * 0.52))
                p.closeSubpath()
            }
            .fill(color.opacity(0.55))
        }
        .frame(width: size, height: size)
    }
}

struct CaravanTabMoreIcon: View {
    var color: Color
    var size: CGFloat = 24
    var body: some View {
        HStack(spacing: size * 0.12) {
            ForEach(0..<3, id: \.self) { _ in
                Circle().fill(color).frame(width: size * 0.16, height: size * 0.16)
            }
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Coin / gold pip

struct CaravanCoinShape: View {
    var size: CGFloat = 18
    var body: some View {
        ZStack {
            Circle().fill(CaravanPalette.gold)
            Circle().stroke(CaravanPalette.goldDeep, lineWidth: size * 0.08)
            Circle().fill(CaravanPalette.goldLight).frame(width: size * 0.42, height: size * 0.42)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Commodity glyph (abstract, color-coded by commodity)

struct CaravanCommodityGlyph: View {
    var commodity: CaravanCommodity
    var size: CGFloat = 34
    var body: some View {
        let kind = commodity.id % 5
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.22, style: .continuous)
                .fill(commodity.color.opacity(0.22))
            glyph(kind)
                .frame(width: size * 0.52, height: size * 0.52)
        }
        .frame(width: size, height: size)
    }

    @ViewBuilder
    private func glyph(_ kind: Int) -> some View {
        switch kind {
        case 0: Circle().fill(commodity.color)
        case 1: RoundedRectangle(cornerRadius: 3, style: .continuous).fill(commodity.color)
        case 2: CaravanDiamond().fill(commodity.color)
        case 3: CaravanTriangle().fill(commodity.color)
        default: CaravanHexagon().fill(commodity.color)
        }
    }
}

struct CaravanDiamond: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        p.closeSubpath()
        return p
    }
}

struct CaravanTriangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

struct CaravanHexagon: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let r = min(rect.width, rect.height) / 2
        for i in 0..<6 {
            let a = Double(i) * (.pi / 3) - .pi / 2
            let pt = CGPoint(x: c.x + CGFloat(cos(a)) * r, y: c.y + CGFloat(sin(a)) * r)
            if i == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
        }
        p.closeSubpath()
        return p
    }
}

// MARK: - Trend arrows

struct CaravanTrendArrow: View {
    var trend: Int     // -1, 0, 1
    var size: CGFloat = 14
    var body: some View {
        Group {
            if trend > 0 {
                CaravanArrowUp().fill(CaravanPalette.up)
            } else if trend < 0 {
                CaravanArrowUp().fill(CaravanPalette.down).rotationEffect(.degrees(180))
            } else {
                Capsule().fill(CaravanPalette.textMuted)
                    .frame(width: size * 0.7, height: size * 0.18)
            }
        }
        .frame(width: size, height: size)
    }
}

struct CaravanArrowUp: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.midX + rect.width * 0.18, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.midX + rect.width * 0.18, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.midX - rect.width * 0.18, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.midX - rect.width * 0.18, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        p.closeSubpath()
        return p
    }
}

// MARK: - Medal (awards + unlock toast)

struct CaravanMedalShape: View {
    var color: Color = CaravanPalette.gold
    var size: CGFloat = 32
    var body: some View {
        ZStack {
            // Ribbon.
            Path { p in
                p.move(to: CGPoint(x: size * 0.34, y: size * 0.04))
                p.addLine(to: CGPoint(x: size * 0.50, y: size * 0.40))
                p.addLine(to: CGPoint(x: size * 0.66, y: size * 0.04))
            }
            .stroke(color.opacity(0.55), lineWidth: size * 0.12)
            Circle().fill(color).frame(width: size * 0.62, height: size * 0.62).offset(y: size * 0.16)
            Circle().stroke(Color.white.opacity(0.5), lineWidth: size * 0.05)
                .frame(width: size * 0.42, height: size * 0.42).offset(y: size * 0.16)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Town node on the map

struct CaravanTownNode: View {
    var isCurrent: Bool
    var isReachable: Bool
    var hasWarehouse: Bool
    var size: CGFloat = 26
    var body: some View {
        ZStack {
            Circle()
                .fill(isCurrent ? CaravanPalette.terracotta : (isReachable ? CaravanPalette.teal : CaravanPalette.mapSandAlt))
            Circle()
                .stroke(CaravanPalette.panel, lineWidth: size * 0.10)
            if hasWarehouse {
                RoundedRectangle(cornerRadius: size * 0.10)
                    .fill(CaravanPalette.panel)
                    .frame(width: size * 0.34, height: size * 0.30)
            } else {
                Circle().fill(CaravanPalette.panel.opacity(0.85)).frame(width: size * 0.26, height: size * 0.26)
            }
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Section / decorative shapes

struct CaravanDuneShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        p.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.height * 0.35),
                       control: CGPoint(x: rect.width * 0.25, y: rect.height * 0.10))
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.midY),
                       control: CGPoint(x: rect.width * 0.75, y: rect.height * 0.65))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

// MARK: - Reputation pip bar

struct CaravanRepBar: View {
    var value: Int     // 0..100
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(CaravanPalette.panelRaised)
                Capsule()
                    .fill(LinearGradient(colors: [CaravanPalette.teal, CaravanPalette.tealLight],
                                         startPoint: .leading, endPoint: .trailing))
                    .frame(width: geo.size.width * CGFloat(max(0, min(100, value))) / 100.0)
            }
        }
        .frame(height: 8)
    }
}
