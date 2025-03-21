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

type oidc_client_settings = {clientId: string; issuer: string}

type bearer_token_response =
  { token_type: string
  ; access_token: string
  ; scope: string
  ; refresh_token: string Js.Undefined.t
  ; expires_in: int Js.Undefined.t
  ; expires_at: int Js.Undefined.t
  ; id_token: string }

type id_token_claims

external decode_id_token : string -> id_token_claims = "decodeIdToken"
[@@mel.module "matrix-js-sdk/src/matrix"]

type code_grant_response =
  { oidcClientSettings: oidc_client_settings
  ; tokenResponse: bearer_token_response
  ; homeserverUrl: string
  ; idTokenClaims: id_token_claims
  ; identityServerUrl: string Js.Undefined.t }

external register_client :
  auth_metadata -> client_metadata -> string Js.Promise.t = "registerOidcClient"
[@@mel.module "matrix-js-sdk/src/matrix"]

external generate_authorization_url :
  authorization_url_params -> string Js.Promise.t
  = "generateOidcAuthorizationUrl"
[@@mel.module "matrix-js-sdk/src/oidc/authorize"]

external complete_authorization_code_grant :
  string -> string -> code_grant_response Js.Promise.t
  = "completeAuthorizationCodeGrant"
[@@mel.module "matrix-js-sdk/src/oidc/authorize"]

type token_refresher

type token_refresh_function

external new_token_refresher :
     issuer:string
  -> client_id:string
  -> redirect_uri:string
  -> device_id:string
  -> id_token_claims
  -> token_refresher = "OidcTokenRefresher"
[@@mel.module "matrix-js-sdk/src/matrix"] [@@mel.new]

external refresher_client_ready : token_refresher -> unit Js.Promise.t
  = "oidcClientReady"
[@@mel.get]

external do_refresh_access_token : token_refresher -> token_refresh_function
  = "doRefreshAccessToken"
[@@mel.get]

external function_bind : 'a -> 'b -> 'a = "bind" [@@mel.send]

let token_refresh_function token_refresher =
  function_bind (do_refresh_access_token token_refresher) token_refresher

external secure_random_string : int -> string = "secureRandomString"
[@@mel.module "matrix-js-sdk/src/randomstring"]
