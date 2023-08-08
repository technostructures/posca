type msg =
  | GoTo of Router.route
  | SetCurrentRoom of Matrix.room_id
  | GotRoomId of (< room_id: string > Js.t, string) Tea.Result.t
  | Peeked of (Matrix.room, string) Tea.Result.t
  | RoomMsg of Matrix.room * Room.msg
  | GotMessage of Matrix.matrix_event * Matrix.room Js.Nullable.t
  | GotAccountData of Matrix.matrix_event * Matrix.room * Matrix.matrix_event
[@@bs.deriving {accessors}]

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

type model =
  { (* { new_messages: string Js.Dict.t *)
    (* ; scrolled_positions: scroll_position Js.Dict.t *)
    (* ; current_display: string Js.Dict.t *)
    rooms: Room.model Js.Dict.t
  ; current_room: Matrix.room option }

let string_of_option = function Some str -> str | None -> ""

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

let peek_room_cmd model room_id =
  Tea_promise.result (Matrix.client##peekInRoom room_id) peeked

let resolve_alias_cmd model room_alias =
  Tea_promise.result (Matrix.client##resolveRoomAlias room_alias) gotRoomId

let set_chat_room model = function
  | Matrix.Id room_id ->
      Tea.Cmd.msg (SetCurrentRoom room_id)
  | Alias room_alias ->
      resolve_alias_cmd model room_alias

let scroll_down_cmd =
  Tea_cmd.call (fun _enqueue ->
      let _ = Scroll.timeout_scroll_down () in
      () )

let first_scroll_down scrolled_position room =
  match scrolled_position with
  | Scroll.Down ->
      scroll_down_cmd
  | _ ->
      Tea.Cmd.none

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
                let room_model = Room.init room in
                Js.Dict.set model.rooms room_id room_model ;
                room_model
          in
          ( {model with current_room= Some room}
          , first_scroll_down room_model.scrolled_position room )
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
            let room_model = Room.init room in
            Js.Dict.set model.rooms room##roomId room_model ;
            room_model
      in
      ( {model with current_room= Some room}
      , first_scroll_down room_model.scrolled_position room )
  | Peeked (Tea.Result.Error err) ->
      let () = Js.log err in
      (model, Tea.Cmd.none)
  | GotMessage (event, nullable_room) ->
      (* let () = Js.log event in *)
      let cmd =
        match (nullable_room |> Js.Nullable.toOption, event##getType ()) with
        (* | Some current_room, Some event_room, "m.room.message" *)
        (*   when current_room = event_room -> *)
        (*     Tea.Cmd.batch *)
        (*     ( *)
        (*   match Js.Dict.get model.rooms current_room##roomId with *)
        (*   | Some room_model when room_model.scrolled_position = Down -> *)
        (*       scroll_down_cmd *)
        (*   | _ -> *)
        (*       Tea.Cmd.none ) *)
        | Some event_room, "m.room.message" ->
            let is_current = model.current_room = Some event_room in
            Tea.Cmd.msg (RoomMsg (event_room, Room.GotEvent (event, is_current)))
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
              {room_model with display= Room.string_to_display display}
        (* Js.log model.rooms *)
        | None ->
            () )
      | _ ->
          () ) ;
      (model, Tea.Cmd.none)
  | RoomMsg (room, msg) -> (
    match Js.Dict.get model.rooms room##roomId with
    | Some room_model ->
        let new_room_model, cmd = Room.update room room_model msg in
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
