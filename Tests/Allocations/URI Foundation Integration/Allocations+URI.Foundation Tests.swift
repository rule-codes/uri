#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Foundation
    import Testing
    import URI
    import URI_Foundation_Integration

    extension Allocations {
        // SAFETY: Set once from a literal that parses, and never mutated.
        static let uri = try! URI("https://example.com/a/b?c=d#e")
        static let url = URL(string: "https://example.com/a/b?c=d#e")!
        static let components = URLComponents(string: "https://example.com/a/b?c=d#e")!

        @Test
        func `URL.init(_:)`() {
            Self.record("URL.init(_:)", expected: 1) { do throws(URI.Foundation.Error) { Benchmark.consume(try URL(Self.uri)) } catch {} }
        }

        @Test
        func `URL.init(roundTripping:)`() {
            Self.record("URL.init(roundTripping:)", expected: 1) { do throws(URI.Foundation.Error) { Benchmark.consume(try URL(roundTripping: Self.uri)) } catch {} }
        }

        @Test
        func `URL.uri()`() {
            Self.record("URL.uri()", expected: 24) { do throws(URI.Foundation.Error) { Benchmark.consume(try Self.url.uri()) } catch {} }
        }

        @Test
        func `URLComponents.init(_:)`() {
            Self.record("URLComponents.init(_:)", expected: 1) { do throws(URI.Foundation.Error) { Benchmark.consume(try URLComponents(Self.uri)) } catch {} }
        }

        @Test
        func `URLComponents.init(roundTripping:)`() {
            Self.record("URLComponents.init(roundTripping:)", expected: 1) {
                do throws(URI.Foundation.Error) { Benchmark.consume(try URLComponents(roundTripping: Self.uri)) } catch {}
            }
        }

        @Test
        func `URLComponents.uri()`() {
            Self.record("URLComponents.uri()", expected: 24) { do throws(URI.Foundation.Error) { Benchmark.consume(try Self.components.uri()) } catch {} }
        }
    }
#endif
