import SwiftUI

@main
struct RenameSheetSmoke {
    @MainActor static func main() async throws {
        try await AdwaitaApp(
            appID: "dev.omnikit.RenameSheetSmoke",
            title: "Rename Chat",
            size: _Size(width: 320, height: 285)
        ) {
            RenameHost()
        }.run()
    }
}

private struct RenameHost: View {
    @State private var name = "Workspace Assistant"

    var body: some View {
        AgentSessionRenameSheet(
            renameText: $name,
            onConfirm: { value in
                name = value
                print("Confirmed", value)
            },
            onCancel: {
                name = "Workspace Assistant"
                print("Cancelled")
            }
        )
    }
}
