import Foundation
import Testing
@testable import Web

struct PagePrivacyTests {
    @MainActor @Test func externalChatUsesOnlyPageText() {
        let page = WebpageContext(
            url: "https://example.invalid/read?draft=sample#section", title: "Private title",
            text: "Visible body only", headings: ["Heading"], links: ["https://link.invalid/"],
            wordCount: 3, extractionDate: Date(), tabId: UUID())
        let formatter = ContextManager.shared
        for includeHistory in [true, false] {
            let external = formatter.getFormattedContext(from: page, for: .external, includeHistory: includeHistory)
            #expect(external == page.text)
            #expect(formatter.getFormattedContext(from: nil, for: .external, includeHistory: includeHistory) == nil)
        }
        let local = formatter.getFormattedContext(from: page, for: .local, includeHistory: false)
        #expect(local?.contains(page.title) == true)
        #expect(local?.contains(page.url) == true)
    }

    @Test func fallbackIconsUseOnlyTheVisitedHost() {
        let host = "private.example.invalid"
        let urls = WebView.Coordinator.fallbackIconURLs(websiteHost: host)
        #expect(urls.count == 3)
        for text in urls {
            let url = URL(string: text)
            #expect(url?.host == host && url?.scheme == "https")
            #expect(url?.query == nil)
        }
        let ipv6 = WebView.Coordinator.fallbackIconURLs(websiteHost: "::1")
        #expect(ipv6.count == 3)
        #expect(ipv6.allSatisfy { URLComponents(string: $0)?.host == "[::1]" })
        #expect(WebView.Coordinator.fallbackIconURLs(websiteHost: "a.example@b.example").isEmpty)
    }
}
