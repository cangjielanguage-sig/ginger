package ginger

import std.regex.*

private let absoluteUrlRegex = Regex(#"^([a-z][a-z\d+\-.]*:)?\/\/"#, RegexOption().ignoreCase())

protected func buildFullPath(baseUrl: String, url: String): String {
    return if (absoluteUrlRegex.matcher(url).find().isSome()) {
        url
    } else {
        (baseUrl.trimRight("/") + "/" + url.trimLeft("/")).trimRight("/")
    }
}
