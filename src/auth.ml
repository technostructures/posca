external new_token_refresher :
     issuer:string
  -> client_id:string
  -> redirect_uri:string
  -> device_id:string
  -> Matrix_sdk.Oidc.id_token_claims
  -> Matrix_sdk.Oidc.token_refresher = "TokenRefresher"
[@@mel.module "./lib/token_refresher.js"] [@@mel.new]

type stored_session =
  { access_token: string
  ; maybe_refresh_token: string option
  ; user_id: string
  ; base_url: string
  ; is_guest: bool
  ; maybe_client_id: string option
  ; maybe_issuer: string option
  ; maybe_id_token: string option
  ; maybe_device_id: string option }

type msg =
  | GoTo of Router.route
  | Info of (string, string) result
  | RestoredSession of (stored_session, string) result
  | GotGuestParams of (Matrix_sdk.Client.guest_params, string) result
  | GotOidcCredentials of (Matrix_sdk.Oidc.code_grant_response, string) result
  | GotWhoamiForOidcLogin of
      Matrix_sdk.Oidc.code_grant_response * Matrix_sdk.Client.whoami_response
  | Sync of string
  | Logout
  | ListInfo of (unit list, string) result
[@@deriving accessors]

let msg_to_string (msg : msg) =
  match msg with
  | GoTo _ ->
      "go to"
  | Info _ ->
      "info"
  | RestoredSession _ ->
      "restored session"
  | GotGuestParams _ ->
      "got guest params"
  | GotOidcCredentials _ ->
      "gotOidcCredentials"
  | GotWhoamiForOidcLogin _ ->
      "gotWhoamiForOidcLogin"
  | Sync _ ->
      "sync"
  | Logout ->
      "logout"
  | ListInfo _ ->
      "list info"

let promiseToTask promise =
  let open Tea_task in
  nativeBinding (fun cb ->
      let _ =
        promise
        |> Js.Promise.then_ (function res ->
               let resolve = cb (Ok res) in
               Js.Promise.resolve resolve )
        |> Js.Promise.catch (function err ->
               let reject = cb (Error (Obj.magic err)) in
               Js.Promise.resolve reject )
      in
      () )

let restore_cmd () =
  [ Tea.Ex.LocalStorage.getItem "access_token"
  ; Tea.Ex.LocalStorage.getItem "refresh_token"
  ; Tea.Ex.LocalStorage.getItem "user_id"
  ; Tea.Ex.LocalStorage.getItem "base_url"
  ; Tea.Ex.LocalStorage.getItem "is_guest"
  ; Tea.Ex.LocalStorage.getItem "client_id"
  ; Tea.Ex.LocalStorage.getItem "issuer"
  ; Tea.Ex.LocalStorage.getItem "id_token"
  ; Tea.Ex.LocalStorage.getItem "device_id" ]
  |> Tea_task.sequence
  |> Tea_task.andThen (function
       | [ Some access_token
         ; maybe_refresh_token
         ; Some user_id
         ; Some base_url
         ; Some guest
         ; maybe_client_id
         ; maybe_issuer
         ; maybe_id_token
         ; maybe_device_id ] ->
           Tea_task.succeed
             { access_token
             ; maybe_refresh_token
             ; user_id
             ; base_url
             ; is_guest= guest = "true"
             ; maybe_client_id
             ; maybe_issuer
             ; maybe_id_token
             ; maybe_device_id }
       | _ ->
           Tea_task.fail "Not in LocalStorage" )
  |> Tea_task.attempt restoredSession

let remove_storage_cmd : msg Tea.Cmd.t =
  Tea.Cmd.batch
    [ Tea.Ex.LocalStorage.removeItemCmd "access_token"
    ; Tea.Ex.LocalStorage.removeItemCmd "refresh_token"
    ; Tea.Ex.LocalStorage.removeItemCmd "user_id"
    ; Tea.Ex.LocalStorage.removeItemCmd "base_url"
    ; Tea.Ex.LocalStorage.removeItemCmd "is_guest"
    ; Tea.Ex.LocalStorage.removeItemCmd "client_id"
    ; Tea.Ex.LocalStorage.removeItemCmd "issuer"
    ; Tea.Ex.LocalStorage.removeItemCmd "id_token"
    ; Tea.Ex.LocalStorage.removeItemCmd "device_id" ]

let subscriptions () =
  (* let () = Js.log "chat subs" in *)
  match Matrix.Client.client##clientRunning with
  | true ->
      Matrix_subscriptions.subscribe_once_logged_out (fun _error -> logout)
  | false ->
      Tea.Sub.none

let login_with_password username password =
  Matrix.Client.login_with_password username password |> ignore

let is_logged_in () = Matrix.Client.client##isLoggedIn ()

let is_guest () = Matrix.Client.client##isGuest ()

let user_id () = Matrix.Client.client##credentials##userId

let client_name = "Posca"

let client_base_url () =
  let location = Webapi.Dom.Window.location Webapi.Dom.window in
  let href = Webapi.Dom.Location.href location in
  let url = Webapi.Url.make href in
  Webapi.Url.setSearch url "" ;
  Webapi.Url.setHash url "" ;
  Webapi.Url.href url

let client_url path =
  let url = Webapi.Url.makeWith path ~base:(client_base_url ()) in
  Webapi.Url.href url

let client_uri = if Config.is_web then client_base_url () else Config.native_homepage

let logo_uri = if Config.is_web then client_url "pwa-192x192.png" else Config.native_logo

let redirect_uri = if Config.is_web then client_url "" else Config.native_identifier ^ ":/"

let application_type = if Config.is_web then "web" else "native"

let register_oidc_client auth_metadata =
  let open Matrix_sdk.Oidc in
  let client_metadata =
    { clientName= client_name
    ; clientUri= client_uri
    ; redirectUris= [|redirect_uri|]
    ; logoUri= logo_uri
    ; applicationType= application_type }
  in
  register_client auth_metadata client_metadata

let navigate_to_authorization_url client_id auth_metadata is_register =
  let prompt =
    if is_register then Js.Undefined.return "create" else Js.Undefined.empty
  in
  let nonce = Matrix_sdk.Oidc.secure_random_string 10 in
  let authorization_url_params =
    { Matrix_sdk.Oidc.metadata= auth_metadata
    ; redirectUri= redirect_uri
    ; clientId= client_id
    ; homeserverUrl= Matrix.Client.client##baseUrl
    ; identityServerUrl= Js.Undefined.empty
    ; nonce
    ; prompt
    ; urlState= Js.Undefined.empty }
  in
  Matrix_sdk.Oidc.generate_authorization_url authorization_url_params
  |> Js.Promise.then_ (fun authorization_url ->
         (* Webapi.Dom.Window.location Webapi.Dom.window *)
         (* |. Webapi.Dom.Location.setHref authorization_url ; *)
          Webapi.Dom.Window.open_ ~url:authorization_url ~name:"_blank" Webapi.Dom.window |> ignore;
         Js.Promise.resolve () )
  |> Js.Promise.catch (fun err -> Js.log err ; Js.Promise.resolve ())
  |> ignore

let complete_oidc_login_cmd state code =
  Matrix_sdk.Oidc.complete_authorization_code_grant code state
  |. Tea_promise.result gotOidcCredentials

let init () =
  let location = Webapi.Dom.Window.location Webapi.Dom.window in
  let query = Webapi.Dom.Location.search location in
  let query_dict = Matrix_sdk.Utils.decode_params query in
  match (Js.Dict.get query_dict "state", Js.Dict.get query_dict "code") with
  | Some state, Some code ->
      let origin = Webapi.Dom.Location.origin location in
      let pathname = Webapi.Dom.Location.pathname location in
      let location_without_query = Printf.sprintf "%s%s" origin pathname in
      let history = Webapi.Dom.history in
      let history_state = Webapi.Dom.History.state history in
      let _ =
        Webapi.Dom.History.replaceState history_state "" location_without_query
          history
      in
      complete_oidc_login_cmd state code
  | _ ->
      restore_cmd ()

let register_guest_cmd () =
  let tmp_client = Matrix.Client.create_client true in
  tmp_client##registerGuest () |. Tea_promise.result gotGuestParams

let save_cmd guest_params =
  [ Tea.Ex.LocalStorage.setItem "access_token"
      guest_params.Matrix_sdk.Client.access_token
  ; Tea.Ex.LocalStorage.setItem "user_id" guest_params.user_id
  ; Tea.Ex.LocalStorage.setItem "base_url" Matrix.Client.default_server
  ; Tea.Ex.LocalStorage.setItem "is_guest" "true"
    (* login_response##home_server *)
    (* can't do that because synapse strips the port from the homeserver url *)
  ]
  |> Tea_task.sequence |> Tea_task.attempt listInfo

let save_credentials ~access_token ~refresh_token ~user_id ~base_url ~is_guest
    ~client_id ~issuer ~id_token ~device_id =
  Dom.Storage.setItem "access_token" access_token Dom.Storage.localStorage ;
  Dom.Storage.setItem "refresh_token" refresh_token Dom.Storage.localStorage ;
  Dom.Storage.setItem "user_id" user_id Dom.Storage.localStorage ;
  Dom.Storage.setItem "base_url" base_url Dom.Storage.localStorage ;
  Dom.Storage.setItem "is_guest" is_guest Dom.Storage.localStorage ;
  Dom.Storage.setItem "client_id" client_id Dom.Storage.localStorage ;
  Dom.Storage.setItem "issuer" issuer Dom.Storage.localStorage ;
  Dom.Storage.setItem "id_token" id_token Dom.Storage.localStorage ;
  Dom.Storage.setItem "device_id" device_id Dom.Storage.localStorage

let create_oidc_client ~issuer ~client_id ~device_id ~id_token_claims ~base_url
    ~user_id ~refresh_token ~access_token ~is_guest =
  let token_refresher =
    new_token_refresher ~issuer ~client_id ~redirect_uri ~device_id
      id_token_claims
  in
  let token_refresh_function =
    Matrix_sdk.Oidc.token_refresh_function token_refresher
  in
  Matrix.Client.set_client
  @@ Matrix.Client.create_client_with_token ~base_url ~user_id ~refresh_token
       ~token_refresh_function access_token is_guest ;
  Matrix.Client.client##setGuest is_guest ;
  Matrix.Client.trigger_client_start ()

let update = function
  | RestoredSession
      (Ok
         { access_token
         ; maybe_refresh_token= Some refresh_token
         ; user_id
         ; base_url
         ; is_guest
         ; maybe_client_id= Some client_id
         ; maybe_issuer= Some issuer
         ; maybe_id_token= Some id_token
         ; maybe_device_id= Some device_id } ) ->
      let () = Js.log "restored access token for OIDC" in
      let id_token_claims = Matrix_sdk.Oidc.decode_id_token id_token in
      create_oidc_client ~issuer ~client_id ~device_id ~id_token_claims
        ~base_url ~user_id ~refresh_token ~access_token ~is_guest ;
      Tea.Cmd.none
  | RestoredSession (Ok {access_token; user_id; base_url; is_guest; _}) ->
      let () = Js.log "restored access token" in
      Matrix.Client.set_client
      @@ Matrix.Client.create_client_with_token ~base_url ~user_id access_token
           is_guest ;
      Matrix.Client.client##setGuest is_guest ;
      Matrix.Client.trigger_client_start () ;
      Tea.Cmd.none
  | RestoredSession (Error err) ->
      let () = Js.log ("restore failed: " ^ err) in
      register_guest_cmd ()
  | GotGuestParams (Ok guest_params) ->
      let () = Js.log guest_params in
      Matrix.Client.set_client
      @@ Matrix.Client.create_client_with_token
           ~base_url:Matrix.Client.default_server ~user_id:guest_params.user_id
           guest_params.access_token true ;
      Matrix.Client.client##setGuest true ;
      Matrix.Client.trigger_client_start () ;
      save_cmd guest_params
  | GotGuestParams (Error err) ->
      let () = Js.log err in
      Matrix.Client.set_client @@ Matrix.Client.create_client true ;
      Matrix.Client.client##setGuest true ;
      (* Matrix.Client.trigger_client_start () ; *)
      Tea.Cmd.none
  | ListInfo (Ok res) ->
      let () = Js.log res in
      Tea.Cmd.none
  | ListInfo (Error err) ->
      let () = Js.log err in
      Tea.Cmd.none
  | GotOidcCredentials (Ok response) ->
      let () = Js.log response in
      let tmp_client =
        Matrix.Client.create_client_with_token ~base_url:response.homeserverUrl
          response.tokenResponse.access_token false
      in
      tmp_client##whoami ()
      |. Tea_promise.cmd (fun whoami ->
             Some (GotWhoamiForOidcLogin (response, whoami)) )
  | GotOidcCredentials (Error err) ->
      let () = Js.log err in
      Tea.Cmd.none
  | GotWhoamiForOidcLogin (response, whoami) ->
      let access_token = response.tokenResponse.access_token in
      let refresh_token =
        Js.Undefined.getUnsafe response.tokenResponse.refresh_token
      in
      let user_id = whoami.Matrix_sdk.Client.user_id in
      let base_url = response.homeserverUrl in
      let issuer = response.oidcClientSettings.issuer in
      let client_id = response.oidcClientSettings.clientId in
      let id_token = response.tokenResponse.id_token in
      let device_id = whoami.Matrix_sdk.Client.device_id in
      save_credentials ~access_token ~refresh_token ~user_id ~base_url
        ~is_guest:"false" ~client_id ~issuer ~id_token ~device_id ;
      let id_token_claims = response.idTokenClaims in
      create_oidc_client ~issuer ~client_id ~device_id ~id_token_claims
        ~base_url ~user_id ~refresh_token ~access_token ~is_guest:false ;
      Tea.Cmd.none
  | GoTo _ ->
      Tea.Cmd.none
  | Info (Ok res) ->
      let () = Js.log res in
      Tea.Cmd.none
  | Info (Error err) ->
      let () = Js.log err in
      Tea.Cmd.none
  | Sync _state ->
      (* let () = Js.log state in *)
      Tea.Cmd.none
  | Logout ->
      Matrix.Client.logout () |> ignore ;
      Matrix.Client.stop_client () ;
      Matrix.Client.remove_all_listeners () ;
      Matrix.Client.clear_store () ;
      (* Matrix.Client.destroy_store () ; *)
      Tea.Cmd.batch
        [remove_storage_cmd; register_guest_cmd (); Tea.Cmd.msg @@ GoTo Index]
