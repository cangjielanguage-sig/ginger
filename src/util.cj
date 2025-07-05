package ginger

import std.regex.*

private let absoluteUrlRegex = Regex(#"^([a-z][a-z\d+\-.]*:)?\/\/"#, IgnoreCase)

protected func buildFullPath(baseUrl: String, url: String): String {
    return if (absoluteUrlRegex.matches(url)) {
        url
    } else {
        (baseUrl.trimEnd("/") + "/" + url.trimStart("/")).trimEnd("/")
    }
}
