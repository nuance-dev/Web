import Foundation
import Testing
@testable import Web

struct NavigationResolverTests {
    @Test func addressesAndLocalDevelopment() {
        #expect(NavigationResolver.resolve(" example.com/path ")?.absoluteString == "https://example.com/path")
        #expect(NavigationResolver.resolve("localhost:3000")?.absoluteString == "http://localhost:3000")
        #expect(NavigationResolver.resolve("https://example.com/a?q=b#c")?.fragment == "c")
    }

    @Test func queriesCannotInjectSearchParameters() {
        let url = NavigationResolver.resolve("cats & dogs #today", engine: .youtube)!
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)!.queryItems!
        #expect(items.count == 1)
        #expect(items.first?.value == "cats & dogs #today")
        #expect(url.fragment == nil)
        #expect(NavigationResolver.resolve("!ddg swift concurrency")?.host == "duckduckgo.com")
    }

    @Test func rejectExecutableAndCredentialBearingURLs() {
        for input in ["", "  ", "javascript:alert(1)", "data:text/html,x", "file:///etc/passwd", "https://good.com@evil.com", "https://", "example.com\nsecret"] {
            #expect(NavigationResolver.resolve(input) == nil, "Rejected input: \(input)")
        }
    }

    @Test func spacedSensitiveURIsNeverFallBackToSearch() {
        let inputs = [
            " file:///sample/Project Notes.txt ", "MAILTO:test@example.invalid?subject=Private Memo",
            "JavaScript:doSomething(1, 2)", "data:text/plain,Sample Text",
            "tel:1 234", "blob:example spaced"
        ]
        for engine in BrowserSearchEngine.allCases {
            for input in inputs {
                #expect(NavigationResolver.resolve(input, engine: engine) == nil)
            }
            #expect(NavigationResolver.resolve("ordinary search", engine: engine) == engine.searchURL(for: "ordinary search"))
        }
        #expect(NavigationResolver.resolve("!ddg file: example") == BrowserSearchEngine.duckDuckGo.searchURL(for: "file: example"))
        #expect(NavigationResolver.resolve("file formats", engine: .google) == BrowserSearchEngine.google.searchURL(for: "file formats"))
        #expect(NavigationResolver.resolve("https://example.com/a b")?.host == "example.com")
    }
}
