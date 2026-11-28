import SwiftUI

struct TableMenuView: View {
    let code: String
    let order: (URL) -> Void

    @State private var screen: Screen = .loading
    @State private var category: String?
    @State private var retry = 0

    private enum Screen {
        case loading, unavailable, failed
        case ready(TableMenu)
    }

    var body: some View {
        Group {
            switch screen {
            case .loading:
                ProgressView("Loading your table…")
            case .unavailable:
                message("Table link unavailable", detail: "Try scanning the sign at your table again.")
            case .failed:
                message("Couldn’t load the menu", detail: "Check your connection and try again.")
            case .ready(let table):
                menu(table)
            }
        }
        .task(id: retry) {
            screen = .loading
            do {
                let table = try await TableLink.loadMenu(code: code)
                if Task.isCancelled { return }
                screen = table.map(Screen.ready) ?? .unavailable
            } catch {
                if !Task.isCancelled { screen = .failed }
            }
        }
    }

    private func message(_ title: String, detail: String) -> some View {
        VStack(spacing: 14) {
            Image(systemName: "qrcode")
                .font(.title)
                .foregroundStyle(TABColor.peach)
                .accessibilityHidden(true)
            Text(title).font(.title2.bold()).accessibilityAddTraits(.isHeader)
            Text(detail).foregroundStyle(.secondary)
            Button("Try again") { retry += 1 }
                .buttonStyle(.borderedProminent)
                .tint(TABColor.purple)
        }
        .multilineTextAlignment(.center)
        .padding(24)
    }

    private func menu(_ table: TableMenu) -> some View {
        let selected = category ?? table.categories.first
        return ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("tab")
                        .font(.system(.title2, design: .rounded, weight: .black))
                        .foregroundStyle(TABColor.peach)
                        .accessibilityLabel("TAB")
                    Text(table.venue.name)
                        .font(.system(.largeTitle, design: .rounded, weight: .bold))
                        .accessibilityAddTraits(.isHeader)
                    Label("\(table.label) · \(table.venue.area)", systemImage: "mappin")
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
                .background(TABColor.surface, in: RoundedRectangle(cornerRadius: 24))

                VStack(alignment: .leading, spacing: 8) {
                    Text("Menu").font(.title2.bold()).accessibilityAddTraits(.isHeader)
                    Text("Demo menu. Orders and payments are simulated.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(table.categories, id: \.self) { name in
                            Button(name) { category = name }
                                .buttonStyle(.borderedProminent)
                                .tint(selected == name ? TABColor.purple : TABColor.surface)
                                .accessibilityAddTraits(selected == name ? .isSelected : [])
                        }
                    }
                }

                ForEach(table.menu.filter { $0.category == selected }) { item in
                    Button {
                        order(TableLink.orderingURL(code: code, item: item.id))
                    } label: {
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(item.name).font(.headline)
                                Text(item.description).font(.subheadline).foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 0)
                            Text((Decimal(item.price) / 100).formatted(.currency(code: "USD")))
                                .font(.subheadline.bold())
                                .foregroundStyle(TABColor.peach)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(TABColor.surface, in: RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(maxWidth: 520)
            .padding(20)
        }
        .safeAreaInset(edge: .bottom) {
            Button {
                order(TableLink.orderingURL(code: code))
            } label: {
                Text("Open a demo tab")
                    .font(.headline)
                    .frame(maxWidth: 480, minHeight: 34)
            }
            .buttonStyle(.borderedProminent)
            .tint(TABColor.purple)
            .padding(16)
            .frame(maxWidth: .infinity)
            .background(.regularMaterial)
        }
    }
}
