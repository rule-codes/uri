import Foundation
import Testing
import URI

@testable import URI_Foundation_Integration

enum `URI.Foundation Tests` {}

extension `URI.Foundation Tests` {
    @Suite struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }
}

extension `URI.Foundation Tests`.Test.Integration {
    @Test
    func `URL bridge round-trips a canonical HTTPS URI`() throws {
        let uri = try URI("https://example.com/path?query=value#fragment")
        let url = try URL(roundTripping: uri)
        #expect(url.absoluteString == uri.value)
        #expect(try url.uri().value == uri.value)
    }
}

extension `URI.Foundation Tests`.Test.Unit {
    @Test
    func `relative reference bridges to URL without a scheme`() throws {
        let uri = try URI("/path/to/resource?x=1")
        let url = try URL(uri)
        #expect(url.scheme == nil)
    }

    @Test
    func `the typed error carries a human-readable description for every case`() {
        #expect(
            URI.Foundation.Error.notRepresentableInFoundation(value: "//[invalid").description
                == "URI '//[invalid' is valid per RFC 3986 but Foundation could not represent it."
        )
        #expect(
            URI.Foundation.Error.notRepresentableAsURI(foundationValue: "not a uri").description
                == "Foundation value 'not a uri' could not be parsed as an RFC 3986 URI."
        )
        #expect(
            URI.Foundation.Error.lossyRoundTrip(original: "a", roundTripped: "b").description
                == "URI 'a' round-trips through Foundation as 'b', which is not byte-identical."
        )
    }
}

extension `URI.Foundation Tests`.Test.`Edge Case` {

    @Test
    func `strict URL bridge reports any mismatch accepted by the non-strict bridge`() throws {
        let uri = try URI("https://example.com/a/../b")
        let foundationValue = try URL(uri).absoluteString

        do throws(URI.Foundation.Error) {
            let strict = try URL(roundTripping: uri)
            #expect(foundationValue == uri.value)
            #expect(strict.absoluteString == foundationValue)
        } catch {
            guard case .lossyRoundTrip(let original, let roundTripped) = error else {
                Issue.record("Expected .lossyRoundTrip, got \(error)")
                return
            }
            #expect(original == uri.value)
            #expect(roundTripped == foundationValue)
            #expect(roundTripped != original)
        }
    }

    @Test
    func `the empty URI is valid, and Foundation has no URL for it`() throws {
        let uri = try URI("")
        #expect(throws: URI.Foundation.Error.notRepresentableInFoundation(value: "")) { try URL(uri) }
        #expect(throws: URI.Foundation.Error.notRepresentableInFoundation(value: "")) { try URL(roundTripping: uri) }
    }

    @Test
    func `the strict URL bridge refuses a URI that Foundation writes in another way`() {
        let uri = URI(unchecked: "https://example.com/a b")
        #expect(
            throws: URI.Foundation.Error.lossyRoundTrip(original: "https://example.com/a b", roundTripped: "https://example.com/a%20b")
        ) { try URL(roundTripping: uri) }
    }

    @Test
    func `an address with a zone is no RFC 3986 URI, though Foundation takes it`() throws {
        let text = "http://[fe80::1%25en0]/"
        let url = try #require(URL(string: text))
        let components = try #require(URLComponents(string: text))
        #expect(throws: URI.Foundation.Error.notRepresentableAsURI(foundationValue: text)) { try url.uri() }
        #expect(throws: URI.Foundation.Error.notRepresentableAsURI(foundationValue: text)) { try components.uri() }
    }

    @Test
    func `components that make no URL make no URI`() {
        var components = URLComponents()
        components.path = "//path"
        #expect(throws: URI.Foundation.Error.notRepresentableAsURI(foundationValue: "")) { try components.uri() }
    }

    @Test
    func `an empty URLComponents bridges to the empty relative-reference URI`() throws {
        let uri = try URLComponents().uri()
        #expect(uri.value.isEmpty)
    }
}
