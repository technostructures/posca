import { clientsClaim } from 'workbox-core'
import { registerRoute, NavigationRoute, setCatchHandler, setDefaultHandler } from 'workbox-routing'
import { ExpirationPlugin } from 'workbox-expiration';
import {
  NetworkOnly,
  NetworkFirst
} from 'workbox-strategies'
import { precacheAndRoute, createHandlerBoundToURL, matchPrecache } from 'workbox-precaching'

// Give TypeScript the correct global.
declare let self: ServiceWorkerGlobalScope

// Necessary for Prompt For Update
self.addEventListener('message', (event) => {
  if (event.data && event.data.type === 'SKIP_WAITING')
    self.skipWaiting()
})

const fallback_html = 'index.html'

const mediaCacheParams = {cacheName: 'media', plugins: [
    new ExpirationPlugin({
      maxEntries: 50,
    })
  ]}

// Precache assets
precacheAndRoute(self.__WB_MANIFEST)

registerRoute(new RegExp(".*/_matrix/media/v3/download/.*"), authMediaHandler)
registerRoute(new RegExp(".*/_matrix/media/v3/thumbnail/.*"), authMediaHandler)

// registerRoute(new RegExp(".*/_matrix/client/v1/media/download/.*"), new CacheFirst(mediaCacheParams))
// registerRoute(new RegExp(".*/_matrix/client/v1/media/thumbnail/.*"), new CacheFirst(mediaCacheParams))

registerRoute(new NavigationRoute(createHandlerBoundToURL(fallback_html)))

setDefaultHandler(new NetworkOnly())

// This "catch" handler is triggered when any of the other routes fail to
// generate a response.
setCatchHandler(async ({request}) => {
  // Fallback assets are precached when the service worker is installed, and are
  // served in the event of an error below. Use `event`, `request`, and `url` to
  // figure out how to respond, or use request.destination to match requests for
  // specific resource types.
  switch (request.destination) {
    case 'document':
      // FALLBACK_HTML_URL must be defined as a precached URL for this to work:
      return matchPrecache(fallback_html)

    // case 'image':
      // FALLBACK_IMAGE_URL must be defined as a precached URL for this to work:
      // return matchPrecache(fallback_image)

    default:
      // If we don't have a fallback, return an error response.
      return Response.error()
  }
})

const uncachedMediaStrategy = new NetworkFirst(mediaCacheParams)

async function authMediaHandler({event}) {
  // const request = new Request(request, {
  //   mode: 'cors',
  //   credentials: 'omit',
  // })
  const request = await createAuthedMediaRequest(event)

  const cachedResponse = await caches.match(request, {
    cacheName: mediaCacheParams.cacheName
  })

  return cachedResponse || uncachedMediaStrategy.handle({
    event,
    request,
  })
}


// This mostly comes from element-web

const serverSupportMap: {
    [serverUrl: string]: {
        supportsAuthedMedia: boolean;
        cacheExpiryTimeMs: number;
    };
} = {};

async function createAuthedMediaRequest(event: FetchEvent) {
    const url = new URL(event.request.url);
            let auth: { accessToken?: string; homeserver: string } | undefined;
            try {
                // Figure out which homeserver we're communicating with
                const csApi = url.origin;

                // Add jitter to reduce request spam, particularly to `/versions` on initial page load
                await new Promise<void>((resolve) => setTimeout(() => resolve(), Math.random() * 10));

                // Locate the access token and homeserver url
                // @ts-expect-error - service worker types are not available. See 'fetch' event handler.
                const client = await global.clients.get(event.clientId);
                auth = await getAuthData(client);

                // Is this request actually going to the homeserver?
                const isRequestToHomeServer = url.origin === new URL(auth.homeserver).origin;
                if (!isRequestToHomeServer) {
                    throw new Error("Request appears to be for media endpoint but wrong homeserver!");
                }

                // Update or populate the server support map using a (usually) authenticated `/versions` call.
                await tryUpdateServerSupportMap(csApi, auth.accessToken);

                // If we have server support (and a means of authentication), rewrite the URL to use MSC3916 endpoints.
                if (serverSupportMap[csApi].supportsAuthedMedia && auth.accessToken) {
                    url.href = url.href.replace(/\/media\/v3\/(.*)\//, "/client/v1/media/$1/");
                } // else by default we make no changes
            } catch (err) {
                // In case of some error, we stay safe by not adding the access-token to the request.
                auth = undefined;
                console.error("SW: Error in request rewrite.", err);
            }

            // Add authentication and send the request. We add authentication even if MSC3916 endpoints aren't
            // being used to ensure patches like this work:
            // https://github.com/matrix-org/synapse/commit/2390b66bf0ec3ff5ffb0c7333f3c9b239eeb92bb
            return new Request(url, fetchConfigForToken(auth?.accessToken));
}

async function tryUpdateServerSupportMap(clientApiUrl: string, accessToken?: string): Promise<void> {
    // only update if we don't know about it, or if the data is stale
    if (serverSupportMap[clientApiUrl]?.cacheExpiryTimeMs > new Date().getTime()) {
        return; // up to date
    }

    const config = fetchConfigForToken(accessToken);
    const versions = await (await fetch(`${clientApiUrl}/_matrix/client/versions`, config)).json();
    console.log(`[ServiceWorker] /versions response for '${clientApiUrl}': ${JSON.stringify(versions)}`);

    serverSupportMap[clientApiUrl] = {
        supportsAuthedMedia: Boolean(versions?.versions?.includes("v1.11")),
        cacheExpiryTimeMs: new Date().getTime() + 2 * 60 * 60 * 1000, // 2 hours from now
    };
    console.log(
        `[ServiceWorker] serverSupportMap update for '${clientApiUrl}': ${JSON.stringify(serverSupportMap[clientApiUrl])}`,
    );
}

// Ideally we'd use the `Client` interface for `client`, but since it's not available (see 'fetch' listener), we use
// unknown for now and force-cast it to something close enough later.
async function getAuthData(
    client: unknown,
): Promise<{ accessToken: string; homeserver: string }> {
    return new Promise((resolve, reject) => {
        // Dev note: this uses postMessage, which is a highly insecure channel. postMessage is typically visible to other
        // tabs, windows, browser extensions, etc, making it far from ideal for sharing sensitive information.
        //
        // Posca dev note: Element Web only asks for the userId and deviceId, and uses it to decrypt the pickle key from IndexedDB

        // Avoid stalling the tab in case something goes wrong.
        const timeoutId = setTimeout(() => reject(new Error("timeout in postMessage")), 1000);

        // We don't need particularly good randomness here - we just use this to generate a request ID, so we know
        // which postMessage reply is for our active request.
        const responseKey = Math.random().toString(36);

        // Add the listener first, just in case the tab is *really* fast.
        const listener = (event: MessageEvent): void => {
            if (event.data?.responseKey !== responseKey) return; // not for us
            clearTimeout(timeoutId); // do this as soon as possible, avoiding a race between resolve and reject.
            resolve(event.data); // "unblock" the remainder of the thread, if that were such a thing in JavaScript.
            self.removeEventListener("message", listener); // cleanup, since we're not going to do anything else.
        };
        self.addEventListener("message", listener);

        // Ask the tab for the information we need. This is handled by WebPlatform.
        (client as Window).postMessage({ responseKey, messageType: "accesstoken" });
    });
}

function fetchConfigForToken(accessToken?: string): RequestInit | undefined {
    if (!accessToken) {
        return undefined; // no headers/config to specify
    }

    return {
        headers: {
            Authorization: `Bearer ${accessToken}`,
        },
    };
}



// this is necessary, since the new service worker will keep on skipWaiting state
// and then, caches will not be cleared since it is not activated
self.skipWaiting()
clientsClaim()
