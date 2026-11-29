import AppKit
import SwiftUI

struct ContentView: View {
    @State private var model = DefaultsModel()

    var body: some View {
        Group {
            if model.porthole == nil {
                missingPorthole
            } else {
                form
            }
        }
        .frame(width: 520, height: 640)
        .onAppear { model.refresh() }
        // Shows changes made in the Finder, or a Porthole installed meanwhile.
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            if model.changing == nil { model.refresh() }
        }
        .alert("The App Couldn’t Be Changed", isPresented: showsError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(verbatim: model.errorMessage ?? "")
        }
    }

    private var showsError: Binding<Bool> {
        Binding(get: { model.errorMessage != nil }, set: { if !$0 { model.errorMessage = nil } })
    }

    private var missingPorthole: some View {
        ContentUnavailableView {
            Label("Porthole Isn’t Installed", systemImage: "questionmark.app")
        } description: {
            Text("Install Porthole from the App Store, then check again.")
        } actions: {
            Button("Check Again") { model.refresh() }
        }
    }

    private var form: some View {
        Form {
            Section {
                Text("Choose what opens in Porthole. macOS doesn’t let apps from the App Store change this themselves, so this small app does it.")
            }
            Section("Links") {
                ForEach(DefaultItem.links) { ItemRow(item: $0, model: model) }
            }
            Section {
                ForEach(DefaultItem.files) { ItemRow(item: $0, model: model) }
            } header: {
                Text("Text Files")
            } footer: {
                Text("macOS may ask you to confirm a change. Your choices stay when you delete this app, but you need it to restore the previous apps.")
            }
        }
        .formStyle(.grouped)
    }
}

/// A kind of link or file, the app that opens it, and the button to change that.
private struct ItemRow: View {
    let item: DefaultItem
    let model: DefaultsModel

    var body: some View {
        LabeledContent {
            if model.changing == item {
                ProgressView()
                    .controlSize(.small)
            }
            if model.opensInPorthole(item) {
                Label { Text(verbatim: "Porthole") } icon: { Image(systemName: "checkmark.circle.fill") }
                    .foregroundStyle(.green)
                if let app = model.previousApp(of: item) {
                    Button("Restore \(name(of: app))") { model.restorePreviousApp(of: item) }
                        .disabled(model.changing != nil)
                }
            } else {
                if let app = model.currentApps[item] {
                    Text(verbatim: name(of: app))
                } else {
                    Text("No App")
                }
                Button("Use Porthole") { model.usePorthole(for: item) }
                    .disabled(model.changing != nil)
                    .accessibilityLabel(Text("Use Porthole for \(item.title)"))
            }
        } label: {
            Text(verbatim: item.title)
        }
    }

    private func name(of app: URL) -> String {
        let name = FileManager.default.displayName(atPath: app.path)
        return name.hasSuffix(".app") ? String(name.dropLast(4)) : name
    }
}
