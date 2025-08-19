import SwiftUI

struct ContentView: View {

    @State var url: URL?

    @Environment(\.openURL) var openURL

    var body: some View {
        NavigationStack {
            List {
                if let url {
                    Section("Full URL") {
                        Text(url.absoluteString)
                            .fontDesign(.monospaced)
                    }

                    Section("x-callback") {
                        if let xcallback = self.url?.xCallback {
                            LabeledContent("scheme", value: xcallback.scheme)
                            LabeledContent("action", value: xcallback.action)
                            LabeledContent("x-source", value: xcallback.source ?? "nil")
                            LabeledContent("x-success", value: xcallback.success?.absoluteString ?? "ni`")
                                .fontDesign(.monospaced)
                            LabeledContent("x-error", value: xcallback.error?.absoluteString ?? "nil")
                                .fontDesign(.monospaced)
                            LabeledContent("x-cancel", value: xcallback.cancel?.absoluteString ?? "nil")
                                .fontDesign(.monospaced)
                            DisclosureGroup("Query") {
                                ForEach(Array(xcallback.query), id: \.key) { item in
                                    LabeledContent(item.key, value: item.value)
                                        .textSelection(.enabled)
                                }
                            }
                            if let url = xcallback.success {
                                Button("Perform Success") {
                                    self.openURL(url)
                                }
                            }

                            if let url = xcallback.error {
                                Button("Perform Error") {
                                    self.openURL(url)
                                }
                            }

                            if let url = xcallback.cancel {
                                Button("Perform Cancel") {
                                    self.openURL(url)
                                }
                            }
                        } else {
                            Text("No valid `x-callback-url` found.")
                        }


                    }



                    Section("Compontents") {
                        LabeledContent("Scheme", value: url.scheme ?? "nil")
                        LabeledContent("Host", value: url.host() ?? "nil")
                        LabeledContent("Path", value: url.path())
                        LabeledContent("Path Extension", value: url.pathExtension)
                        LabeledContent("Fragment", value: url.fragment() ?? "nil")
                        LabeledContent("User", value: url.user() ?? "nil")
                        LabeledContent("Password", value: url.password() ?? "nil")
                        LabeledContent("Port", value: url.port?.description ?? "nil")

                        DisclosureGroup("Query") {
                            ForEach(url.queryItems, id: \.name) { item in
                                LabeledContent(item.name, value: item.value ?? "nil")
                                    .textSelection(.enabled)
                            }
                        }
                    }

                }
            }
            .navigationTitle(Text("x-callback"))
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Help", systemImage: "questionmark") {
                        openURL(URL(string: "https://x-callback-url.com")!)
                    }
                }
            }
        }
        .textSelection(.enabled)
        .overlay(content: {
            if url == nil {
                ContentUnavailableView("No URL opened", systemImage: "link", description: Text("Open a url with the scheme `xcallback://`"))
            }
        })
        .onOpenURL { url in
            print("Handling URL", url)
            self.url = url
        }
    }
}

#Preview("Empty") {
    ContentView()
}

#Preview {
    ContentView(url: URL.xCallback(scheme: "testapp",
                                   action: "test_action",
                                   source: "Test App",
                                   success: URL(string: "otherapp://success"),
                                   error: URL(string: "otherapp://error"),
                                   cancel: URL(string: "otherapp://cancel"),
                                   query: [
                                    "id": "abc",
                                   ]))
}
