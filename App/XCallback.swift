import Foundation

extension URL {
    struct XCallback: Hashable {
        let scheme: String
        let action: String
        let source: String?
        let success: URL?
        let error: URL?
        let cancel: URL?
        let query: [String: String]

        init(scheme: String,
             action: String,
             source: String? = nil,
             success: URL? = nil,
             error: URL? = nil,
             cancel: URL? = nil,
             query: [String: String] = [:]) {
            self.scheme = scheme
            self.action = action
            self.source = source
            self.success = success
            self.error = error
            self.cancel = cancel
            self.query = query
        }

        init(scheme: String,
             action: String,
             source: String? = nil,
             success: XCallback?,
             error: XCallback? = nil,
             cancel: XCallback? = nil,
             query: [String: String] = [:]) {
            self.scheme = scheme
            self.action = action
            self.source = source
            self.success = success.flatMap(URL.init)
            self.error = error.flatMap(URL.init)
            self.cancel = cancel.flatMap(URL.init)
            self.query = query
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
        let query = Dictionary(self.queryItems.map({ ($0.name, $0.value ?? "") }), uniquingKeysWith: { $1 })
        var cleanedQuery = query
        cleanedQuery["x-source"] = nil
        cleanedQuery["x-success"] = nil
        cleanedQuery["x-error"] = nil
        cleanedQuery["x-cancel"] = nil
        return .init(scheme: scheme,
                     action: String(self.path().trimmingPrefix(while: { $0 == "/" })),
                     source: query["x-source"],
                     success: query["x-success"].flatMap(URL.init(string:)),
                     error: query["x-error"].flatMap(URL.init(string:)),
                     cancel: query["x-cancel"].flatMap(URL.init(string:)),
                     query: cleanedQuery)
    }


    init(_ xcallback: XCallback) {
        self = .xCallback(scheme: xcallback.scheme,
                          action: xcallback.action,
                          source: xcallback.source,
                          success: xcallback.success,
                          error: xcallback.error,
                          cancel: xcallback.cancel,
                          query: xcallback.query)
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
