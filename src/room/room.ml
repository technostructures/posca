type scroll_position = Up | Middle | Down

type display = Chat | Forum | Statuses | Media

type room_msg =
  | SaveMessage of string
  | ChangeDisplay of string
  | SendMessage of string
  | Scrolled of scroll_position
  | SentMessage of (< event_id: string > Js.t, string) Tea.Result.t
  | PaginatedBackwards of (bool, string) Tea.Result.t
  | ChangedDisplay of (bool, string) Tea.Result.t
[@@bs.deriving {accessors}]

type msg =
  | GoTo of Router.route
  | SetCurrentRoom of Matrix.room_id
  | GotRoomId of (< room_id: string > Js.t, string) Tea.Result.t
  | Peeked of (Matrix.room, string) Tea.Result.t
  | RoomMsg of Matrix.room * room_msg
  | GotMessage of Matrix.matrix_event * Matrix.room Js.Nullable.t
  | GotAccountData of Matrix.matrix_event * Matrix.room * Matrix.matrix_event
[@@bs.deriving {accessors}]

let display_to_string = function
  | Chat ->
      "chat"
  | Forum ->
      "forum"
  | Statuses ->
      "statuses"
  | Media ->
      "media"

let string_to_display = function
  | "forum" ->
      Forum
  | "statuses" ->
      Statuses
  | "media" ->
      Media
  | _ ->
      Chat

let msg_to_string = function
  | SetCurrentRoom _room_id ->
      "SetCurrentRoom"
  | GoTo _ ->
      "GoTo"
  | GotRoomId _ ->
      "GotRoomId"
  | Peeked _ ->
      "Peeked"
  | RoomMsg (_, _) ->
      "RoomMsg"
  | GotMessage (_, _) ->
      "GotMessage"
  | GotAccountData (_, _, _) ->
      "GotAccountData"

type room_model =
  {new_message: string; scrolled_position: scroll_position; display: display}

type model =
  { (* { new_messages: string Js.Dict.t *)
    (* ; scrolled_positions: scroll_position Js.Dict.t *)
    (* ; current_display: string Js.Dict.t *)
    rooms: room_model Js.Dict.t
  ; current_room: Matrix.room option
  ; matrix_client: Matrix.client ref }

let string_of_option = function Some str -> str | None -> ""

let init_room = {new_message= ""; scrolled_position= Down; display= Chat}

let init matrix_client =
  {current_room= None; matrix_client; rooms= Js.Dict.empty ()}
(* ; current_display= Js.Dict.empty () *)
(* ; new_messages= Js.Dict.empty () *)
(* ; scrolled_positions= Js.Dict.empty () } *)

(* let get_display model room = *)
(* let account_data = room##getAccountData "display" in *)
(* Js.log "get display"; *)
(* Js.log room; *)
(* Js.log account_data; *)
(* "chat" *)
(* Js.Dict.get model.current_display room##roomId |> string_of_option *)

let subscriptions model =
  Tea.Sub.batch
    [ Matrix.Client.subscribe_to_timeline !(model.matrix_client) gotMessage
    ; Matrix.Client.subscribe_to_room_accountdata !(model.matrix_client)
        gotAccountData ]

let change_display_cmd client display room =
  let content : string Js.Dict.t = Js.Dict.fromList [("display", display)] in
  Tea_promise.result
    (client##setRoomAccountData room##roomId "display" content)
    changedDisplay

let send_message_cmd client message room =
  (* let content : Matrix.event_content = *)
  (*   [%bs.obj {body= message; msgtype= "m.room.message"}] *)
  (* in *)
  let content : string Js.Dict.t =
    Js.Dict.fromList [("body", message); ("msgtype", "m.room.message")]
  in
  Tea_promise.result (client##sendMessage room##roomId content) sentMessage

let peek_room_cmd model room_id =
  Tea_promise.result (!(model.matrix_client)##peekInRoom room_id) peeked

let resolve_alias_cmd model room_alias =
  Tea_promise.result
    (!(model.matrix_client)##resolveRoomAlias room_alias)
    gotRoomId

let set_chat_room model = function
  | Matrix.Id room_id ->
      Tea.Cmd.msg (SetCurrentRoom room_id)
  | Alias room_alias ->
      resolve_alias_cmd model room_alias

type html_element =
  < scrollTop: int [@bs.set] ; clientHeight: int ; scrollHeight: int > Js.t

let scrolled_down_element element =
  element##scrollTop + element##clientHeight = element##scrollHeight

let scroll_down_element ?(offset = None) element =
  match offset with
  | None ->
      element ## scrollTop #= (element##scrollHeight - element##clientHeight)
  | Some o ->
      element ## scrollTop #= (element##scrollHeight - o)

let scrolled_position_element element =
  match element##scrollTop with
  | 0 ->
      Up
  | n when n = element##scrollHeight - element##clientHeight ->
      Down
  | _ ->
      Middle

external get_element_by_id : string -> html_element Js.Nullable.t
  = "getElementById"
[@@bs.scope "document"] [@@bs.val]

(* let scroll_down_cmd = *)
(*   Js.log "scrolling_down"; *)
(*   Tea.Cmd.none *)

let current_height () =
  match get_element_by_id "message-list" |> Js.Nullable.toOption with
  | Some elm ->
      Some elm##scrollHeight
  | None ->
      None

let timeout_scroll_down ?(offset = None) ?(time = 100.0) () =
  Web.Window.setTimeout
    (fun () ->
      let () =
        match get_element_by_id "message-list" |> Js.Nullable.toOption with
        | Some elm ->
            scroll_down_element ~offset elm
        | None ->
            ()
      in
      () )
    time

let scroll_down_cmd =
  Tea_cmd.call (fun _enqueue ->
      let _ = timeout_scroll_down () in
      () )

let first_scroll_down model room =
  match model.scrolled_position with
  | Down ->
      scroll_down_cmd
  | _ ->
      Tea.Cmd.none

let paginate_backwards_cmd matrix_client room =
  let live_timeline = room##getLiveTimeline () in
  let opts = [%bs.obj {backwards= true; limit= 20}] in
  matrix_client##paginateEventTimeline live_timeline opts
  |> Js.Promise.then_ (fun result ->
         let _ = timeout_scroll_down ~offset:(current_height ()) () in
         Js.Promise.resolve result )
  |. Tea_promise.result paginatedBackwards

let update_room room model (matrix_client : Matrixclient.client) = function
  | SaveMessage message ->
      ({model with new_message= message}, Tea.Cmd.none)
  | ChangeDisplay display ->
      Js.log display ;
      let cmd = change_display_cmd matrix_client display room in
      ({model with display= string_to_display display}, cmd)
  | SendMessage message ->
      let cmd = send_message_cmd matrix_client message room in
      ({model with new_message= ""}, cmd)
  | Scrolled b ->
      let cmd =
        match b with
        | Up ->
            paginate_backwards_cmd matrix_client room
        | _ ->
            Tea.Cmd.none
      in
      ({model with scrolled_position= b}, cmd)
  | ChangedDisplay (Tea.Result.Ok res) ->
      let () = Js.log res in
      (model, Tea.Cmd.none)
  | ChangedDisplay (Tea.Result.Error err) ->
      let () = Js.log err in
      (model, Tea.Cmd.none)
  | SentMessage (Tea.Result.Ok res) ->
      let () = Js.log res in
      (model, Tea.Cmd.none)
  | SentMessage (Tea.Result.Error err) ->
      let () = Js.log err in
      (model, Tea.Cmd.none)
  | PaginatedBackwards (Tea.Result.Ok res) ->
      let () = Js.log res in
      (model, Tea.Cmd.none)
  | PaginatedBackwards (Tea.Result.Error err) ->
      let () = Js.log err in
      (model, Tea.Cmd.none)

let update model = function
  | GoTo _ ->
      (model, Tea.Cmd.none)
  | SetCurrentRoom room_id -> (
      let room_in_store =
        !(model.matrix_client)##getRoom room_id |> Js.Nullable.toOption
      in
      let room_model =
        match Js.Dict.get model.rooms room_id with
        | Some room_model ->
            room_model
        | None ->
            Js.Dict.set model.rooms room_id init_room ;
            init_room
      in
      match room_in_store with
      | Some room ->
          ( {model with current_room= Some room}
          , first_scroll_down room_model room )
      | None ->
          (model, peek_room_cmd model room_id) )
  | GotRoomId (Tea.Result.Ok res) ->
      (model, Tea.Cmd.msg (SetCurrentRoom res##room_id))
  | GotRoomId (Tea.Result.Error err) ->
      let () = Js.log err in
      (model, Tea.Cmd.none)
  | Peeked (Tea.Result.Ok room) ->
      let room_model =
        match Js.Dict.get model.rooms room##roomId with
        | Some room_model ->
            room_model
        | None ->
            init_room
      in
      ({model with current_room= Some room}, first_scroll_down room_model room)
  | Peeked (Tea.Result.Error err) ->
      let () = Js.log err in
      (model, Tea.Cmd.none)
  | GotMessage (event, nullable_room) ->
      (* let () = Js.log event in *)
      let cmd =
        match
          ( model.current_room
          , nullable_room |> Js.Nullable.toOption
          , event##getType () )
        with
        | Some current_room, Some event_room, "m.room.message"
          when current_room = event_room -> (
          match Js.Dict.get model.rooms current_room##roomId with
          | Some room_model when room_model.scrolled_position = Down ->
              scroll_down_cmd
          | _ ->
              Tea.Cmd.none )
        | _ ->
            Tea.Cmd.none
      in
      (model, cmd)
  | GotAccountData (event, room, previous_event) ->
      let event_type = event##getType () in
      let event_content = event##getContent () in
      Js.log event_type ;
      Js.log event_content ;
      (* let display = [%raw {|event_content.display|}] in *)
      ( match (event_type, Js.Dict.get event_content "display") with
      | "display", Some display -> (
          Js.log @@ string_to_display display ;
          Js.log model.rooms ;
          match Js.Dict.get model.rooms room##roomId with
          | Some room_model ->
              Js.Dict.set model.rooms room##roomId
                {room_model with display= string_to_display display} ;
              Js.log model.rooms
          | None ->
              () )
      | _ ->
          () ) ;
      (model, Tea.Cmd.none)
  | RoomMsg (room, msg) -> (
    match Js.Dict.get model.rooms room##roomId with
    | Some room_model ->
        let new_room_model, cmd =
          update_room room room_model !(model.matrix_client) msg
        in
        Js.Dict.set model.rooms room##roomId new_room_model ;
        (model, Tea.Cmd.map (roomMsg room) cmd)
    | None ->
        (model, Tea.Cmd.none) )

let on_ctrl_enter ?(key = "") msg =
  let open Tea.Html in
  onCB "keydown" key (fun ev ->
      match Js.Undefined.toOption ev##target with
      | None ->
          None
      | Some target -> (
        match Js.Undefined.toOption target##value with
        | None ->
            None
        | Some value ->
            if ev##keyCode = 13 && [%raw {|ev.ctrlKey|}] then Some (msg value)
            else None ) )

let on_scroll_up ?(key = "") msg =
  let open Tea.Html in
  onCB "scroll" key (fun ev ->
      match Js.Undefined.toOption ev##target with
      | None ->
          None
      | Some target -> (
        match scrolled_position_element (Obj.magic target) with
        | Down ->
            Some (msg Down)
        | Middle ->
            Some (msg Middle)
        | Up ->
            Some (msg Up) ) )

let get_messages room =
  (room##getLiveTimeline ())##getEvents ()
  |. Belt.Array.keep (fun _matrix_event ->
         [%raw {|_matrix_event.event.type|}] = "m.room.message" )

let message_body matrix_event =
  let content = matrix_event##getContent () in
  match Js.Dict.get content "body" with Some body -> body | None -> ""

let message_view matrix_event =
  (* Js.log matrix_event; *)
  let open Tea.Html in
  (* let message_display = *)
  (*   Printf.sprintf *)
  (*     "<%s> %s" *)
  (*     matrix_event##sender##rawDisplayName *)
  (*     matrix_event##event##content##body *)
  (* in *)
  let date = matrix_event##getDate () in
  let iso_date = Js.Date.toISOString date in
  div
    [class' "message block h-8 "; id (matrix_event##getId ())]
    [ span
        [class' "message-sender font-bold float-left flex-auto mr-2"]
        [text matrix_event##sender##rawDisplayName]
    ; time
        [ class' "message-date float-right font-light mr-2"
        ; Vdom.prop "datetime" iso_date ]
        [text (T.chat_message_date {date})]
    ; div [class' "message-body"] [text @@ message_body matrix_event] ]

let input_area model room_id =
  let open Tea.Html in
  let new_message_value _model _room_id = model.new_message in
  div []
    [ textarea
        [ class'
            "w-10/12 ml-4 mt-4 border bg-cardboard-gray dark:bg-charcoal-gray \
             dark:text-cardboard-gray"
        ; value (new_message_value model room_id)
        ; on_ctrl_enter sendMessage
        ; onInput ~key:room_id saveMessage ]
        [text ""]
    ; button
        [ class' "border p-4 mt-4 mr-8 float-right w-1/12"
        ; type' "submit"
        ; onClick (sendMessage (new_message_value model room_id)) ]
        [text "Send"] ]

let display_selector model room =
  let room_id = room##roomId in
  let open Tea.Html in
  let current_display = model.display in
  Js.log current_display ;
  let is_current_display display =
    current_display = string_to_display display
  in
  let radio_input display =
    input'
      [ type' "radio"
      ; name "display"
      ; value display
      ; onChange ~key:room_id changeDisplay
      ; checked (is_current_display display) ]
      []
  in
  div []
    [ radio_input "chat"
    ; label [] [text "Chat"]
    ; radio_input "forum"
    ; label [] [text "Forum"]
    ; radio_input "statuses"
    ; label [] [text "Statuses"]
    ; radio_input "media"
    ; label [] [text "Media"] ]

let view_room model room =
  let open Tea.Html in
  let message_list =
    get_messages room |. Belt.Array.map message_view |> Belt.List.fromArray
  in
  div ~unique:"chat"
    [id "chat-view"; class' "h-full flex flex-col"]
    [ div
        [id "chat-header"; class' "flex p-4 font-bold items-center"]
        [h3 [class' "mr-4"] [text room##name]; Icons.icon "ellipsis-vertical"]
    ; display_selector model room
    ; div ~unique:room##roomId
        [ id "message-list"
        ; class' "pl-4 grow overflow-y-scroll"
        ; on_scroll_up scrolled ]
        message_list
    ; div ~unique:room##roomId
        [id "input-area"; class' "shrink-0"]
        [input_area model room##roomId] ]

let view model =
  let open Tea.Html in
  match model.current_room with
  | Some room ->
      let room_model =
        match Js.Dict.get model.rooms room##roomId with
        | Some room_model ->
            room_model
        | None ->
            init_room
      in
      view_room room_model room |> Vdom.map (roomMsg room)
  | None ->
      div [id "room-view"] [text (T.chat_room_not_found ())]

(* let view model = function *)
(*   | Router.Room _ -> *)
(*       match model.current_room with *)
(*       | Some room -> room_view room (Js.Dict.get model.new_messages room##roomId |> *)
(*       string_of_option) *)
(*       | None -> Tea.Html.div [] [] *)
