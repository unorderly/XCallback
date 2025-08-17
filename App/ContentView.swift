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

extension URL {
    struct XCallback: Hashable {
        let scheme: String
        let action: String
        let source: String?
        let success: URL?
        let error: URL?
        let cancel: URL?

        init(scheme: String,
             action: String,
             source: String? = nil,
             success: URL?,
             error: URL? = nil,
             cancel: URL? = nil) {
            self.scheme = scheme
            self.action = action
            self.source = source
            self.success = success
            self.error = error
            self.cancel = cancel
        }
    }

    var queryItems: [URLQueryItem] {
        URLComponents(url: self, resolvingAgainstBaseURL: true)?.queryItems ?? []
    }

    subscript(queryItem name: String) -> String? {
        URLComponents(url: self, resolvingAgainstBaseURL: true)?
            .queryItems?
            .first(where: { $0.name == name })?.value
    }

    var xSuccess: URL? {
        self[queryItem: "x-success"].flatMap(URL.init(string:))
    }

    var xCancel: URL? {
        self[queryItem: "x-cancel"].flatMap(URL.init(string:))
    }

    var xError: URL? {
        self[queryItem: "x-error"].flatMap(URL.init(string:))
    }

    var xSource: String? {
        self[queryItem: "x-source"]
    }


    var xCallback: XCallback? {
        guard let scheme,
              self.host() == "x-callback-url" else {
return nil
        }
            return .init(scheme: scheme,
                         action: String(self.path().trimmingPrefix(while: { $0 == "/" })),
                         source: self[queryItem: "x-source"],
                         success: self[queryItem: "x-success"].flatMap(URL.init(string:)),
                         error: self[queryItem: "x-error"].flatMap(URL.init(string:)),
                         cancel: self[queryItem: "x-cancel"].flatMap(URL.init(string:)))
    }


    init(_ xcallback: XCallback, query: [String: String] = [:]) {
        self = .xCallback(scheme: xcallback.scheme,
                          action: xcallback.action,
                          source: xcallback.source,
                          success: xcallback.success,
                          error: xcallback.error,
                          cancel: xcallback.cancel,
                          query: query)
    }

    static func xCallback(scheme: String,
                          host: String = "x-callback-url",
                          action: String,
                          source: String? = nil,
                          success: URL?,
                          error: URL? = nil,
                          cancel: URL? = nil,
                          query: [String: String] = [:]) -> URL {
        var urlComponents = URLComponents(string: "\(scheme)://\(host)/\(action)")!

        var query = query
        query["x-source"] = source
        query["x-success"] = success?.absoluteString
        query["x-error"] = error?.absoluteString
        query["x-cancel"] = cancel?.absoluteString

        urlComponents.queryItems = query.map {
            URLQueryItem(name: $0.key, value: $0.value)
        }

        return urlComponents.url!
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
