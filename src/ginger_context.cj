package ginger

import stdx.net.http.*

public class GingerContext {
    public var response: HttpResponse
    private var index = -1

    public GingerContext(public var config: RequestConfig, public var body: ?RequestBody, protected let ginger: Ginger) {
        response = HttpResponseBuilder().build()
    }

    public func next(): Unit {
        index++
        if (index >= ginger.interceptorChain.size) {
            ginger.dispatchRequest(this)
            return
        }
        ginger.interceptorChain[index](this)
    }
}
