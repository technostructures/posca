type error = HomeserverError | CredentialsError | NoError

type step = HomeserverConfig | Credentials

type model =
  { homeserver: string
  ; username: string
  ; password: string
  ; error: error
  ; waiting: bool
  ; step: step
  ; auth_metadata: Matrix_sdk.Oidc.auth_metadata option }

let init () =
  { homeserver= Config.matrix_domain
  ; username= ""
  ; password= ""
  ; error= NoError
  ; waiting= false
  ; step= HomeserverConfig
  ; auth_metadata= None }

type msg =
  | GoTo of Router.route
  | SaveHomeserver of string
  | SaveUserName of string
  | SavePassword of string
  | SubmitHomeserver
  | GoBackToHomeserver
  | Login
  | LoggedIn of (Matrix.login_response, string) result
  | SavedSession of (unit list, string) result
  | GotClientConfig of (Matrix.client_config, string) result
  | GotAuthMetadata of (Matrix_sdk.Oidc.auth_metadata, string) result
  | RegisteredOidcClient of (string, string) result
[@@deriving accessors]

let login_to_remote_server_cmd model =
  Matrix.Client.login_with_password model.username model.password
  |. Tea_promise.result loggedIn

let save_cmd login_response =
  [ Tea.Ex.LocalStorage.setItem "access_token" login_response##access_token
  ; Tea.Ex.LocalStorage.setItem "user_id" login_response##user_id
  ; Tea.Ex.LocalStorage.setItem "device_id" login_response##device_id
  ; Tea.Ex.LocalStorage.setItem "base_url" Matrix.Client.client##baseUrl
  ; Tea.Ex.LocalStorage.setItem "is_guest" "false"
    (* login_response##home_server *)
    (* can't do that because synapse strips the port from the homeserver url *)
  ]
  |> Tea_task.sequence
  |> Tea_task.attempt savedSession

let find_server_config_cmd model =
  Matrix.find_server_config model.homeserver
  |. Tea_promise.result gotClientConfig

let get_auth_metadata_cmd () =
  Matrix.Client.client##getAuthMetadata () |. Tea_promise.result gotAuthMetadata

let register_oidc_client_cmd auth_metadata =
  Auth.register_oidc_client auth_metadata
  |. Tea_promise.result registeredOidcClient

let update model = function
  | SaveHomeserver homeserver ->
      ({model with homeserver}, Tea.Cmd.none)
  | SaveUserName username ->
      ({model with username}, Tea.Cmd.none)
  | SavePassword password ->
      ({model with password}, Tea.Cmd.none)
  | SubmitHomeserver ->
      (model, find_server_config_cmd model)
  | GoBackToHomeserver ->
      ({model with step= HomeserverConfig}, Tea.Cmd.none)
  | Login ->
      let cmd = login_to_remote_server_cmd model in
      ({model with waiting= true}, cmd)
  | LoggedIn (Ok res) ->
      let () = Js.log res in
      Matrix.Client.set_client
      @@ Matrix.Client.create_client_with_token ~base_url:res##home_server
           ~user_id:res##user_id ~device_id:res##device_id res##access_token
           false ;
      Matrix.Client.trigger_client_start () ;
      (init (), Tea.Cmd.batch [Tea.Cmd.msg (GoTo Index); save_cmd res])
  | LoggedIn (Error err) ->
      let () = Js.log ("login failed: " ^ err) in
      ({model with error= CredentialsError; waiting= false}, Tea.Cmd.none)
  | SavedSession (Ok res) ->
      let () = Js.log res in
      (model, Tea.Cmd.none)
  | SavedSession (Error err) ->
      let () = Js.log err in
      (model, Tea.Cmd.none)
  | GotClientConfig (Ok client_config) -> (
      let () = Js.log client_config in
      let homeserver_wellknown =
        Js.Dict.unsafeGet client_config "m.homeserver"
      in
      match homeserver_wellknown##state with
      | "SUCCESS" ->
          let base_url =
            homeserver_wellknown##base_url
            |> Js.Nullable.toOption |. Belt.Option.getUnsafe
          in
          Matrix.Client.set_client
          @@ Matrix.Client.create_client_to_server base_url ;
          let step, cmd =
            if Config.is_dev && not Config.enable_oidc then
              (Credentials, Tea.Cmd.none)
            else (model.step, get_auth_metadata_cmd ())
          in
          ({model with step; error= NoError}, cmd)
      | _ ->
          ({model with error= HomeserverError}, Tea.Cmd.none) )
  | GotClientConfig (Error err) ->
      let () = Js.log err in
      (model, Tea.Cmd.none)
  | GotAuthMetadata (Ok auth_metadata) ->
      ( {model with auth_metadata= Some auth_metadata}
      , register_oidc_client_cmd auth_metadata )
  | GotAuthMetadata (Error err) ->
      let () = Js.log err in
      ({model with step= Credentials}, Tea.Cmd.none)
  | RegisteredOidcClient (Ok client_id) ->
      let () = Js.log client_id in
      let auth_metadata = Belt.Option.getUnsafe model.auth_metadata in
      Auth.navigate_to_authorization_url client_id auth_metadata false ;
      (model, Tea.Cmd.none)
  | RegisteredOidcClient (Error err) ->
      let () = Js.log err in
      (model, Tea.Cmd.none)
  | GoTo _ ->
      (* this should never match *)
      (model, Tea.Cmd.none)

let view model =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let open Tea.Html.Events in
  let error_view = function
    | NoError ->
        noNode
    | HomeserverError ->
        div [class' "my-4 font-bold"] [text (T.homeserver_error ())]
    | CredentialsError ->
        div [class' "my-4 font-bold"] [text (T.invalid_credentials ())]
  in
  let step_view = function
    | HomeserverConfig ->
        Tea.Html.form ~unique:"login-homeserver"
          [onSubmit submitHomeserver]
          [ fieldset
              [class' "grid"]
              [ label
                  [for' "homeserver-field"; class' "p-2"]
                  [text (T.homeserver ())]
              ; input'
                  [ type' "text"
                  ; class'
                      "mb-4 rounded-lg bg-dominant-light p-1 outline-hidden \
                       dark:bg-dominant-dark"
                  ; id "homeserver-field"
                  ; onInput saveHomeserver
                  ; value model.homeserver ]
                  []
              ; div
                  [class' "text-center"]
                  [ button
                      [ type' "submit"
                      ; disabled model.waiting
                      ; class'
                          "mt-8 mb-4 rounded-lg border-2 \
                           bg-dominant-soft-light px-8 py-2 \
                           hover:bg-dominant-light dark:bg-dominant-soft-dark \
                           dark:hover:bg-dominant-dark" ]
                      [ text
                          (if model.waiting then T.processing () else T.login ())
                      ] ] ]
          ; div
              [class' "flex justify-between"]
              [ div [class' ""] [text (T.no_account_yet ())]
              ; Router.link
                  ~props:[class' "font-bold underline"]
                  goTo Register
                  [text (T.register ())] ] ]
    | Credentials ->
        Tea.Html.form ~unique:"login-credentials"
          [onSubmit login]
          [ div []
              [ text (T.homeserver_prefix ())
              ; text model.homeserver
              ; text " ("
              ; a
                  [onClick goBackToHomeserver; class' "cursor-pointer underline"]
                  [text (T.change ())]
              ; text ")" ]
          ; fieldset
              [class' "grid"]
              [ label
                  [for' "username-field"; class' "p-2"]
                  [text (T.username ())]
              ; input'
                  [ type' "text"
                  ; class'
                      "rounded-lg bg-dominant-light p-1 outline-hidden \
                       dark:bg-dominant-dark"
                  ; id "username-field"
                  ; onInput saveUserName
                  ; value model.username ]
                  []
              ; label
                  [for' "password-field"; class' "p-2"]
                  [text (T.password ())]
              ; input'
                  [ type' "password"
                  ; id "password-field"
                  ; class'
                      "rounded-lg bg-dominant-light p-1 outline-hidden \
                       dark:bg-dominant-dark"
                  ; onInput savePassword
                  ; value model.password ]
                  []
              ; div
                  [class' "text-center"]
                  [ button
                      [ type' "submit"
                      ; disabled model.waiting
                      ; class'
                          "mt-8 mb-4 cursor-pointer rounded-lg border-2 \
                           bg-dominant-soft-light px-8 py-2 \
                           hover:bg-dominant-light dark:bg-dominant-soft-dark \
                           dark:hover:bg-dominant-dark" ]
                      [ text
                          (if model.waiting then T.processing () else T.login ())
                      ] ] ]
          ; div
              [class' "flex justify-between"]
              [ div [class' ""] [text (T.no_account_yet ())]
              ; Router.link
                  ~props:[class' "font-bold underline"]
                  goTo Register
                  [text (T.register ())] ] ]
  in
  div ~unique:"login"
    [class' "grid h-full place-content-center"]
    [ div
        [ class'
            "cut-corners-borders mx-auto border-contrast-light \
             bg-dominant-soft-light p-10 dark:bg-dominant-soft-dark \
             dark:cut-corners-borders-dark" ]
        [ h1 [class' "mb-5 text-center text-2xl font-bold"] [text "Login"]
        ; error_view model.error
        ; step_view model.step ] ]
