type auth_metadata

type client_metadata =
  { clientName: string
  ; clientUri: string
  ; redirectUris: string array
  ; logoUri: string
  ; applicationType: string }

type authorization_url_params =
  { metadata: auth_metadata
  ; redirectUri: string
  ; clientId: string
  ; homeserverUrl: string
  ; identityServerUrl: string Js.Undefined.t
  ; nonce: string
  ; prompt: string Js.Undefined.t
  ; urlState: string Js.Undefined.t }

external register_client :
  auth_metadata -> client_metadata -> string Js.Promise.t = "registerOidcClient"
[@@mel.module "matrix-js-sdk/src/matrix"]

external generate_authorization_url :
  authorization_url_params -> string Js.Promise.t
  = "generateOidcAuthorizationUrl"
[@@mel.module "matrix-js-sdk/src/oidc/authorize"]
