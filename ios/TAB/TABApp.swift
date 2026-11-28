import SwiftUI

@main
struct TABApp: App {
    @State private var tableCode: String?
    @State private var invalidLink = false
    @State private var presentation: OrderingPresentation?

    var body: some Scene {
        WindowGroup {
            ZStack {
                Color(red: 0.067, green: 0.063, blue: 0.149).ignoresSafeArea()
                if let tableCode {
                    TableMenuView(code: tableCode) { url in
                        presentation = OrderingPresentation(url: url)
                    }
                    .id(tableCode)
                } else {
                    landing
                }
            }
            .preferredColorScheme(.dark)
            .onContinueUserActivity(NSUserActivityTypeBrowsingWeb) { activity in
                if let url = activity.webpageURL { open(url) }
            }
            .onOpenURL(perform: open)
            .sheet(item: $presentation) { route in
                OrderingSheet(url: route.url)
            }
        }
    }

    private var landing: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("tab")
                .font(.system(.largeTitle, design: .rounded, weight: .black))
                .foregroundStyle(TABColor.peach)
                .accessibilityLabel("TAB")
            Text(invalidLink ? "Table link unavailable" : "Open your table")
                .font(.system(.title, design: .rounded, weight: .bold))
                .accessibilityAddTraits(.isHeader)
            Text("Tap the sign at your table or scan its QR code with your camera.")
                .foregroundStyle(.secondary)
            Button("Try a demo table") { open(TableLink.sample) }
                .buttonStyle(.borderedProminent)
                .tint(TABColor.purple)
            #if !APP_CLIP
            Button("Explore venues") {
                presentation = OrderingPresentation(url: TableLink.home)
            }
            .buttonStyle(.bordered)
            #endif
        }
        .frame(maxWidth: 520, maxHeight: .infinity, alignment: .leading)
        .padding(28)
    }

    private func open(_ url: URL) {
        presentation = nil
        tableCode = TableLink.code(from: url)
        invalidLink = tableCode == nil
    }
}

private struct OrderingPresentation: Identifiable {
    let id = UUID()
    let url: URL
}

enum TABColor {
    static let peach = Color(red: 1, green: 0.80, blue: 0.65)
    static let purple = Color(red: 0.38, green: 0.27, blue: 1)
    static let surface = Color(red: 0.15, green: 0.13, blue: 0.25)
}
