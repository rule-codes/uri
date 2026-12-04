import Testing
import URI

enum `URI Tests` {}

extension `URI Tests` {
    @Suite struct Test {
        @Suite struct Integration {}
    }
}

extension `URI Tests`.Test.Integration {

    @Test
    func `canonical(authority:) reaches the L2 law through the re-export`() throws(URI.Canonicalization
        .Error)
    {
        let uri = URI(unchecked: "https://example.com/path")
        let result = try uri.canonical(authority: URI.Canonicalization.authority("canonical.com"))

        #expect(result.value == "https://canonical.com/path")
    }
}

extension `URI Tests`.Test.Integration {

    @Test
    func `URI names the RFC 3986 type, and the RFC 3987 IRI comes with it`() throws {
        let uri: URI = try URI("https://example.com/path")
        #expect(uri.scheme?.value == "https")

        let iri: IETF.RFC.`3987`.IRI = IETF.RFC.`3987`.IRI("https://example.com/寿司")
        #expect(iri.value.contains("example.com"))
    }
}
