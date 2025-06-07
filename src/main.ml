external is_hot : bool = "hot" [@@mel.scope "import", "meta"]

external hot_accept : (unit -> unit) -> unit = "accept"
[@@mel.scope "import", "meta", "hot"]

external hot_accept_dep : string -> (string -> unit) -> unit = "accept"
[@@mel.scope "import", "meta", "hot"]

external hot_accept_deps : string array -> (string array -> unit) -> unit
  = "accept"
[@@mel.scope "import", "meta", "hot"]

external hot_dispose : (unit -> unit) -> unit = "dispose"
[@@mel.scope "import", "meta", "hot"]

type event_source

type access_token_request = {responseKey: string; messageType: string}

type event = {data: access_token_request; source: event_source; origin: string}

external has_sw : bool = "serviceWorker" [@@mel.scope "navigator"]

external sw_add_event_listener : string -> (event -> unit) -> unit
  = "addEventListener"
[@@mel.scope "navigator", "serviceWorker"]

external window_origin : string = "origin" [@@mel.scope "window", "location"]

external get_browser_language : unit -> string = "language"
[@@mel.scope "navigator"]

external post_message : event_source -> _ -> unit = "postMessage" [@@mel.send]

let container =
  Html.get_element_by_id "main" |. Belt.Option.map Webapi.Dom.Element.asNode

let subscribe_to_sw_token_request () =
  if has_sw then
    sw_add_event_listener "message" (fun event ->
        if
          event.data.messageType = "accesstoken" && event.origin = window_origin
        then
          let accessToken = Matrix.Client.client##getAccessToken () in
          let homeserver = Matrix.Client.client##getHomeserverUrl () in
          let responseKey = event.data.responseKey in
          post_message event.source
            [%mel.obj {responseKey; accessToken; homeserver}] )
  else Js.log "No service worker API"

let run () =
  let browser_lang = get_browser_language () in
  let lang =
    match Js.String.split ~sep:"-" browser_lang with
    | [|base; _|] ->
        base
    | arr ->
        arr.(0)
  in
  let lang =
    if Array.exists (fun (code, _) -> code = lang) Locale.available then lang
    else "en"
  in
  let () = Locale.set lang in
  let () = Js.log @@ "Running Posca version " ^ Config.version in
  let () = subscribe_to_sw_token_request () in
  if Config.is_dev then
    if is_hot then
      let shutdown_fun = ref (App.start_hot_debug_app container None) in
      hot_accept_dep "/src/app.ml" (fun _mod ->
          Js.log "accept_dep" ;
          (* let _ = Js.Nullable.bind container (fun c -> c##setAttribute "hidden" "true") in *)
          let model = !shutdown_fun () in
          shutdown_fun :=
            ( [%raw {|_mod.start_hot_debug_app|}]
              : Dom.node option -> App.model option -> unit -> App.model option
              )
              container model ;
          () )
    else App.start_debug_app container |. ignore
  else App.start_app container |. ignore

let _ = Js.Global.setTimeout ~f:(fun _ -> run ()) 0
