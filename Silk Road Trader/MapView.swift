import SwiftUI

/// Custom node-graph map. Towns are CaravanTownNode shapes; routes are drawn as lines.
/// Inscribed inside a square via min(w,h) and clipped so .position() math never overflows.
struct CaravanMapView: View {
    @EnvironmentObject var store: CaravanStore
    var onSelect: (Int) -> Void

    var body: some View {
        GeometryReader { geo in
            // Inscribe the playfield in a square inset region (parent-passed size — never the
            // Canvas closure's own size). Use min(w,h) so the map never spills over neighbors.
            let screenSize = geo.size
            let pad: CGFloat = 18
            let w = max(0, screenSize.width - pad * 2)
            let h = max(0, screenSize.height - pad * 2)

            ZStack {
                // Sand backdrop with a dune.
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(CaravanPalette.mapSand)
                CaravanDuneShape()
                    .fill(CaravanPalette.mapSandAlt.opacity(0.6))
                    .frame(height: h * 0.4)
                    .position(x: screenSize.width / 2, y: screenSize.height * 0.78)
                    .clipped()

                // Routes layer.
                ForEach(CaravanRoutes.all) { route in
                    routeLine(route, w: w, h: h, pad: pad)
                }

                // Town nodes layer.
                ForEach(CaravanTowns.all) { town in
                    townNode(town, w: w, h: h, pad: pad)
                }
            }
            .frame(width: screenSize.width, height: screenSize.height)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private func point(_ town: CaravanTown, w: CGFloat, h: CGFloat, pad: CGFloat) -> CGPoint {
        CGPoint(x: pad + CGFloat(town.pos.x) * w,
                y: pad + CGFloat(town.pos.y) * h)
    }

    private func isNeighbor(_ tid: Int) -> Bool {
        CaravanRoutes.neighbors(of: store.save.currentTownId).contains { $0.0 == tid }
    }

    @ViewBuilder
    private func routeLine(_ route: CaravanRoute, w: CGFloat, h: CGFloat, pad: CGFloat) -> some View {
        let pa = point(CaravanTowns.byId(route.a), w: w, h: h, pad: pad)
        let pb = point(CaravanTowns.byId(route.b), w: w, h: h, pad: pad)
        let active = (route.a == store.save.currentTownId || route.b == store.save.currentTownId)
        Path { p in
            p.move(to: pa)
            p.addLine(to: pb)
        }
        .stroke(active ? CaravanPalette.routeActive : CaravanPalette.route.opacity(0.55),
                style: StrokeStyle(lineWidth: active ? 3 : 1.5, lineCap: .round, dash: active ? [] : [4, 4]))
    }

    @ViewBuilder
    private func townNode(_ town: CaravanTown, w: CGFloat, h: CGFloat, pad: CGFloat) -> some View {
        let pt = point(town, w: w, h: h, pad: pad)
        let isCurrent = town.id == store.save.currentTownId
        let reachable = isNeighbor(town.id)
        let ts = store.townState(town.id)

        Button {
            onSelect(town.id)
        } label: {
            VStack(spacing: 1) {
                CaravanTownNode(isCurrent: isCurrent, isReachable: reachable,
                                hasWarehouse: ts.hasWarehouse, size: isCurrent ? 30 : 24)
                Text(town.name)
                    .font(.system(size: 8, weight: .bold, design: .rounded))
                    .foregroundColor(CaravanPalette.textPrimary)
                    .lineLimit(1)
                    .fixedSize()
                    .padding(.horizontal, 3)
                    .background(
                        Capsule().fill(CaravanPalette.panel.opacity(0.8))
                    )
            }
        }
        .buttonStyle(.plain)
        .position(x: pt.x, y: pt.y)
    }
}
