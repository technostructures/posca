type display = Chat | Forum | Statuses | Media

type room_msg =
  | SaveMessage of string
  | ChangeDisplay of string
  | SendMessage of string
  | Scrolled of Scroll.scroll_position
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

type event = {event: Matrix.matrix_event; children: event array}

type room_model =
  { new_message: string
  ; scrolled_position: Scroll.scroll_position
  ; display: display
  ; events: event array }

type model =
  { (* { new_messages: string Js.Dict.t *)
    (* ; scrolled_positions: scroll_position Js.Dict.t *)
    (* ; current_display: string Js.Dict.t *)
    rooms: room_model Js.Dict.t
  ; current_room: Matrix.room option }

let string_of_option = function Some str -> str | None -> ""

let get_messages room =
  (room##getLiveTimeline ())##getEvents ()
  |. Belt.Array.keep (fun _matrix_event ->
         [%raw {|_matrix_event.event.type|}] = "m.room.message" )

let get_parent event =
  match event##getRelation () |> Js.Nullable.toOption with
  | None ->
      None
  | Some relation -> (
    match
      ( Js.Undefined.toOption relation.Matrix_sdk.Event_relation.rel_type
      , Js.Undefined.toOption relation.subthread
      , Js.Undefined.toOption relation.event_id )
    with
    | Some "m.thread", Some subthread_part, _ ->
        Some subthread_part.event_id
    | Some "m.thread", None, Some thread_id ->
        Some thread_id
    | _, _, _ ->
        None )

let rec make_tree event other_events =
  let children =
    Belt.Array.keep other_events (fun other ->
        match get_parent other with
        | Some parent ->
            parent = event##getId ()
        | None ->
            false )
    |. Belt.Array.map (fun child -> make_tree child other_events)
  in
  {event; children}

let build_tree events =
  let rest, first_level =
    Belt.Array.partition events (fun event ->
        Belt.Option.isSome @@ get_parent event )
  in
  (* Js.log rest ; *)
  (* Js.log first_level ; *)
  Belt.Array.map first_level (fun event -> make_tree event rest)
  |> Belt.Array.reverse

let init_room room =
  let events = get_messages room |> build_tree in
  {new_message= ""; scrolled_position= Down; display= Chat; events}

let init () = {current_room= None; rooms= Js.Dict.empty ()}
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
    [ Matrix.subscribe_to_timeline gotMessage
    ; Matrix.subscribe_to_room_accountdata gotAccountData ]

let change_display_cmd display room =
  let content : string Js.Dict.t = Js.Dict.fromList [("display", display)] in
  Tea_promise.result
    (Matrix.client##setRoomAccountData room##roomId "display" content)
    changedDisplay

let send_message_cmd message room =
  (* let content : Matrix.event_content = *)
  (*   [%bs.obj {body= message; msgtype= "m.room.message"}] *)
  (* in *)
  let content : string Js.Dict.t =
    Js.Dict.fromList [("body", message); ("msgtype", "m.room.message")]
  in
  Tea_promise.result
    (Matrix.client##sendMessage room##roomId content)
    sentMessage

let peek_room_cmd model room_id =
  Tea_promise.result (Matrix.client##peekInRoom room_id) peeked

let resolve_alias_cmd model room_alias =
  Tea_promise.result (Matrix.client##resolveRoomAlias room_alias) gotRoomId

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

let paginate_backwards_cmd room =
  let live_timeline = room##getLiveTimeline () in
  let opts = [%bs.obj {backwards= true; limit= 20}] in
  Matrix.client##paginateEventTimeline live_timeline opts
  |> Js.Promise.then_ (fun result ->
         let _ = timeout_scroll_down ~offset:(current_height ()) () in
         Js.Promise.resolve result )
  |. Tea_promise.result paginatedBackwards

let update_room room model = function
  | SaveMessage message ->
      ({model with new_message= message}, Tea.Cmd.none)
  | ChangeDisplay display ->
      (* Js.log display ; *)
      let cmd = change_display_cmd display room in
      ({model with display= string_to_display display}, cmd)
  | SendMessage message ->
      let cmd = send_message_cmd message room in
      ({model with new_message= ""}, cmd)
  | Scrolled b ->
      let cmd =
        match b with Up -> paginate_backwards_cmd room | _ -> Tea.Cmd.none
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
        Matrix.client##getRoom room_id |> Js.Nullable.toOption
      in
      match room_in_store with
      | Some room ->
          let room_model =
            match Js.Dict.get model.rooms room_id with
            | Some room_model ->
                room_model
            | None ->
                let room_model = init_room room in
                Js.Dict.set model.rooms room_id room_model ;
                room_model
          in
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
            let room_model = init_room room in
            Js.Dict.set model.rooms room##roomId room_model ;
            room_model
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
      (* Js.log event_type ; *)
      (* Js.log event_content ; *)
      (* let display = [%raw {|event_content.display|}] in *)
      ( match (event_type, Js.Dict.get event_content "display") with
      | "display", Some display -> (
        (* Js.log @@ string_to_display display ; *)
        (* Js.log model.rooms ; *)
        match Js.Dict.get model.rooms room##roomId with
        | Some room_model ->
            Js.Dict.set model.rooms room##roomId
              {room_model with display= string_to_display display}
        (* Js.log model.rooms *)
        | None ->
            () )
      | _ ->
          () ) ;
      (model, Tea.Cmd.none)
  | RoomMsg (room, msg) -> (
    match Js.Dict.get model.rooms room##roomId with
    | Some room_model ->
        let new_room_model, cmd = update_room room room_model msg in
        Js.Dict.set model.rooms room##roomId new_room_model ;
        (model, Tea.Cmd.map (roomMsg room) cmd)
    | None ->
        (model, Tea.Cmd.none) )

(* let view model = function *)
(*   | Router.Room _ -> *)
(*       match model.current_room with *)
(*       | Some room -> room_view room (Js.Dict.get model.new_messages room##roomId |> *)
(*       string_of_option) *)
(*       | None -> Tea.Html.div [] [] *)
