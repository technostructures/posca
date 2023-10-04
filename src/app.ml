open Tea.Html
open Router

type msg =
  | AuthMsg of Auth.msg
  | ContentMsg of Content.msg
  | HeaderMsg of Header.msg
  | SidebarMsg of Sidebar.msg
  | LocationChanged of Web.Location.location
  | GoTo of route (* | Logout *)
[@@bs.deriving {accessors}]

let msg_to_string (msg : msg) =
  match msg with
  | AuthMsg authMsg ->
      "auth msg: " ^ Auth.msg_to_string authMsg
  | ContentMsg contentMsg ->
      Content.msg_to_string contentMsg
  | HeaderMsg _headerMsg ->
      "header msg"
  | SidebarMsg _sidebarMsg ->
      "sidebar msg"
  | LocationChanged _ ->
      "location changed"
  | GoTo _ ->
      "go to"

(* | Logout -> "logout" *)

type model =
  { content: Content.model
  ; sidebar: Sidebar.model
  ; header: Header.model
  ; route: Router.route }

let update_route model = function
  | route when model.route = route ->
      (model, Tea.Cmd.none)
  (* | AuthRoute auth_route -> *)
  (*     let auth, route = Auth.update_route model.auth auth_route in *)
  (*     {auth; route}, location_of_route route |> Tea.Navigation.newUrl *)
  | Room (room_address, maybe_event) as route ->
      Js.log "updating route group" ;
      let chat_cmd =
        Rooms.set_route model.content.rooms (room_address, maybe_event)
      in
      ( {model with route}
      , Tea.Cmd.map (fun m -> contentMsg (Content.roomsMsg m)) chat_cmd )
  | Logout ->
      let auth_cmd = Auth.logout () in
      (model, Tea.Cmd.map authMsg auth_cmd)
  | route ->
      ({model with route}, Tea.Cmd.none)

let update_route_and_navigate model = function
  | route when model.route = route ->
      (model, Tea.Cmd.none)
  | route ->
      Router.set_title_for_route route ;
      let updated_model, cmd = update_route model route in
      ( updated_model
      , Tea.Cmd.batch [cmd; location_of_route route |> Tea.Navigation.newUrl] )

let init () location =
  Matrix.set_client @@ Matrix.create_client () ;
  let auth_cmd = Auth.init () in
  let model =
    { content= Content.init ()
    ; sidebar= Sidebar.init ()
    ; header= Header.init ()
    ; route= Index }
  in
  Js.log (route_of_location location) ;
  let model, location_cmd = route_of_location location |> update_route model in
  (* let auth_cmd = Auth.init_cmd in *)
  let cmd = Tea.Cmd.batch [Tea.Cmd.map authMsg auth_cmd; location_cmd] in
  (model, cmd)

let update model = function
  (* | Logout -> *)
  (*     {model with auth = Auth.logout model.auth}, Tea.Cmd.none *)
  | LocationChanged location ->
      Js.log "LocationChanged" ;
      (* ({model with route= route_of_location location}, Tea.Cmd.none) *)
      route_of_location location |> update_route model
  | GoTo route ->
      Js.log "GoTo" ;
      update_route_and_navigate model route
  | AuthMsg (GoTo route) ->
      update_route_and_navigate model route
  | SidebarMsg (GoTo route) ->
      update_route_and_navigate model route
  | SidebarMsg sidebar_msg ->
      let sidebar, sidebar_cmd = Sidebar.update model.sidebar sidebar_msg in
      ({model with sidebar}, Tea.Cmd.map sidebarMsg sidebar_cmd)
  | HeaderMsg (GoTo route) ->
      update_route_and_navigate model route
  | HeaderMsg ToggleMenu ->
      let model =
        { model with
          sidebar= {model.sidebar with show_menu= not model.sidebar.show_menu}
        }
      in
      (model, Tea.Cmd.none)
  (* | HeaderMsg header_msg -> *)
  (*     let header, header_cmd = Header.update model.header header_msg in *)
  (*     ({model with header}, Tea.Cmd.map headerMsg header_cmd) *)
  | ContentMsg (GoTo route) ->
      update_route_and_navigate model route
  | ContentMsg content_msg ->
      let content, content_cmd = Content.update model.content content_msg in
      ({model with content}, Tea.Cmd.map contentMsg content_cmd)
  | AuthMsg auth_msg ->
      let auth_cmd = Auth.update auth_msg in
      (model, Tea.Cmd.map authMsg auth_cmd)

let view model =
  div
    [ id "body"
    ; classList
        [ ("dark", model.content.settings.color_theme == Dark)
        ; ("light", model.content.settings.color_theme == Light)
        ; ("flex h-screen flex-col", true) ] ]
    [ Header.view model.header |> Vdom.map headerMsg
    ; main
        [ class'
            "flex min-h-0 grow flex-row bg-cardboard-gray text-dominant-dark \
             dark:bg-dominant-dark dark:text-cardboard-gray" ]
        [ Sidebar.view model.route model.sidebar |> Vdom.map sidebarMsg
        ; Content.view model.route model.content |> Vdom.map contentMsg ]
    ; footer ~key:"footer"
        [ class'
            "hidden shrink-0 bg-cardboard-gray p-4 text-dominant-dark \
             dark:bg-dominant-dark dark:text-cardboard-gray" ]
        [text "Posca 2023"] ]

let subscriptions model =
  (* Tea.Sub.none *)
  Tea.Sub.batch
    [ Auth.subscriptions () |> Tea.Sub.map authMsg
    ; Rooms.subscriptions model.content.rooms
      |> Tea.Sub.map (fun m -> contentMsg (Content.roomsMsg m)) ]

let shutdown _model = Tea.Cmd.none

let start_app container =
  Tea.Navigation.navigationProgram locationChanged
    {init; update; view; subscriptions; shutdown}
    container ()

let start_debug_app ?(init = init) ?(shutdown = shutdown) container =
  Tea.Debug.navigationProgram locationChanged
    {init; update; view; subscriptions; shutdown}
    msg_to_string container ()

let start_hot_debug_app container cachedModel =
  Js.log "start" ;
  Js.log cachedModel ;
  (* Replace the existing shutdown function with one that returns the current
   * state of the app, for hot module replacement purposes *)
  (* inspired by https://github.com/walfie/ac-tune-maker *)
  let modelRef = ref None in
  let shutdown model =
    modelRef := Some model ;
    Tea.Cmd.none
  in
  let init =
    match cachedModel with
    | None ->
        init
    | Some model ->
        fun flags location ->
          let _model, cmd = init flags location in
          (model, cmd)
  in
  let app = start_debug_app ~init ~shutdown container in
  let oldShutdown = app##shutdown in
  let newShutdown () = oldShutdown () ; Js.log "shutdown" ; !modelRef in
  let _ = Js.Obj.assign app [%obj {shutdown= newShutdown}] in
  newShutdown
