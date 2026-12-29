#!/usr/bin/env python3
"""Loopback-only Gopher content for exercising iGopherBrowser on Linux."""

import argparse
import socketserver


class GopherHandler(socketserver.StreamRequestHandler):
    def handle(self):
        self.request.settimeout(5)
        request = self.rfile.readline(2048).rstrip(b"\r\n").decode("utf-8", "replace")
        selector, _, query = request.partition("\t")
        port = self.server.server_address[1]
        print(repr(request), flush=True)

        def menu(*entries):
            def row(label, path, host="127.0.0.1", service=port):
                return f"{label}\t{path}\t{host}\t{service}\r\n"

            return "".join(row(*entry) for entry in entries) + ".\r\n"

        if selector in ("", "/"):
            response = menu(
                ("iThe Gopher Library", ""),
                ("iBrowse the collection or search by subject.", ""),
                ("1Field notes", "/notes"),
                ("0About this library", "/about.txt"),
                ("7Search the catalog", "/search"),
                ("1Floodgap", "/", "gopher.floodgap.com", 70),
            )
        elif selector == "/notes":
            response = menu(
                ("iField notes", ""),
                ("0A walk through Gopherspace", "/gopher.txt"),
                ("0Swift on Linux", "/swift.txt"),
            )
        elif selector == "/search":
            matches = [(title, path) for title, path in (
                ("0A walk through Gopherspace", "/gopher.txt"),
                ("0Swift on Linux", "/swift.txt"),
            ) if query.casefold() in title.casefold()]
            response = menu(*(matches or [("iNo matches", "")]))
        elif selector == "/gopher.txt":
            response = "A walk through Gopherspace\r\n\r\nGopher organizes documents into menus.\r\nA link can lead to a file, a search or another server.\r\n"
        elif selector == "/swift.txt":
            response = "Swift on Linux\r\n\r\nOmniUI maps Swift views to native GTK widgets.\r\nThis document arrived over a Gopher connection.\r\n"
        elif selector == "/about.txt":
            response = "The Gopher Library\r\n\r\nA local collection for testing directory, search and document navigation.\r\n"
        else:
            response = menu(("3Document not found", ""))
        self.wfile.write(response.encode("utf-8"))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", type=int, default=7070)
    args = parser.parse_args()
    with socketserver.ThreadingTCPServer(("127.0.0.1", args.port), GopherHandler) as server:
        print(f"gopher://127.0.0.1:{server.server_address[1]}/", flush=True)
        server.serve_forever()
