type msg =
  | GoTo of Router.route
  | SetCurrent of Matrix.room_id * Matrix.event_id option
  | SetCurrentRoom of Matrix.room * Matrix.event_id option
  | GotRoomId of (Matrix.room_id * Matrix.event_id option, string) result
  | Peeked of (Matrix.room * Matrix.event_id option, string) result
  | AddRoom of Matrix.room
  | RoomMsg of Matrix.room * Room.msg
  | GotEvent of
      Matrix.matrix_event
      * Matrix.room Js.Nullable.t
      * bool Js.Undefined.t (* toStartOfTimeline *)
      * bool (* removed *)
      * Matrix_sdk.Client.room_timeline_data
  | GotAccountData of Matrix.matrix_event * Matrix.room * Matrix.matrix_event
  | GotRedaction of Matrix.matrix_event * Matrix.room
[@@deriving accessors]

let msg_to_string = function
  | SetCurrent (room_id, _) ->
      "Rooms.SetCurrent " ^ room_id
  | SetCurrentRoom _ ->
      "Rooms.SetCurrentRoom"
  | GoTo _ ->
      "GoTo"
  | GotRoomId _ ->
      "GotRoomId"
  | Peeked _ ->
      "Peeked"
  | AddRoom _ ->
      "AddRoom"
  | RoomMsg (_, room_msg) ->
      Room.msg_to_string room_msg
  | GotEvent _ ->
      "Rooms.GotEvent"
  | GotAccountData (_, _, _) ->
      "GotAccountData"
  | GotRedaction (_, _) ->
      "GotRedaction"

type current_room = NoRoom | Room of Matrix.room | Error of string | Loading

type model =
  { (* { new_messages: string Js.Dict.t *)
    (* ; scrolled_positions: scroll_position Js.Dict.t *)
    (* ; current_display: string Js.Dict.t *)
    rooms: Room.model Js.Dict.t
  ; current_room: current_room }

let string_of_option = function Some str -> str | None -> ""

let init () = {current_room= NoRoom; rooms= Js.Dict.empty ()}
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

let subscriptions () =
  Tea.Sub.batch
    [ Matrix_subscriptions.subscribe_to_room_accountdata gotAccountData
    ; Matrix_subscriptions.subscribe_to_room_redaction gotRedaction ]

let peek_room_cmd room_id maybe_event_id msg =
  (* if Matrix.Client.client##isLoggedIn () then *)
  Matrix.Client.client##peekInRoom room_id
  |> Js.Promise.then_ (fun room -> Js.Promise.resolve (room, maybe_event_id))
  |. Tea_promise.result msg

let resolve_alias_cmd room_alias msg =
  Tea_promise.result (Matrix.Client.client##getRoomIdForAlias room_alias) msg

let set_route = function
  | Matrix.Id room_id, maybe_event_id ->
      let () = Js.log "Rooms.set_route" in
      Tea.Cmd.msg (SetCurrent (room_id, maybe_event_id))
  | Alias room_alias, maybe_event_id ->
      Matrix.Client.client##getRoomIdForAlias room_alias
      |> Js.Promise.then_ (fun room_obj ->
             Js.Promise.resolve (room_obj##room_id, maybe_event_id) )
      |. Tea_promise.result gotRoomId

(* | (Matrix.Id room_id, None) -> *)
(*     Tea.Cmd.msg (SetCurrentRoom room_id) *)
(* | (Matrix.Id room_id, Some event_id) -> *)
(*     Tea.Cmd.batch [ *)
(*     Tea.Cmd.msg (SetCurrentRoom room_id) *)
(*     ; Tea.Cmd.msg (SetCurrentEvent event_id) *)
(*     ] *)
(* | (Alias room_alias, None) -> *)
(*     resolve_alias_cmd room_alias *)
(* | (Alias room_alias, Some event_id) -> *)
(*     Tea.Cmd.batch [ *)
(*     resolve_alias_cmd room_alias *)
(*     ; Tea.Cmd.msg (SetCurrentEvent event_id) *)
(*     ] *)

let update model = function
  | GoTo _ ->
      (model, Tea.Cmd.none)
  | SetCurrent (room_id, maybe_event_id) -> (
    (* let _ = Js.log @@ Matrix.Client.client##getSyncState () in *)
    match Js.Dict.get model.rooms room_id with
    | Some room_model ->
        (model, Tea.Cmd.msg (SetCurrentRoom (room_model.room, maybe_event_id)))
    | None -> (
      match Matrix.Client.client##getSyncState () |> Js.Nullable.toOption with
      | None ->
          let _ = Js.log "sync not prepared, try again in 100 ms" in
          (* Js.log @@ Matrix.Client.client##getRoom room_id ; *)
          ( {model with current_room= Loading}
          , Tea_time.delay 100.0 (SetCurrent (room_id, maybe_event_id)) )
      | Some _ -> (
          let room_in_store =
            Matrix.Client.client##getRoom room_id |> Js.Nullable.toOption
          in
          match room_in_store with
          | Some room ->
              let _ = Js.log "room found in store" in
              let room_model, room_cmd = Room.init room maybe_event_id in
              Js.Dict.set model.rooms room_id room_model ;
              ( model (* , Tea.Cmd.map (roomMsg room) room_cmd ) *)
              , Tea.Cmd.batch
                  [ Tea.Cmd.msg
                      (SetCurrentRoom (room_model.room, maybe_event_id))
                  ; Tea.Cmd.map (roomMsg room) room_cmd ] )
          | None ->
              let _ = Js.log "room not found in store" in
              (model, peek_room_cmd room_id maybe_event_id peeked) ) ) )
  | SetCurrentRoom (room, maybe_event_id) ->
      let unset_old_room_cmd =
        match model.current_room with
        | Room old_room when old_room <> room ->
            Tea.Cmd.msg (RoomMsg (old_room, Room.UnsetCurrent))
        | _ ->
            Tea.Cmd.none
      in
      ( {model with current_room= Room room}
      , Tea.Cmd.batch
          [ Tea.Cmd.msg (RoomMsg (room, Room.SetCurrent maybe_event_id))
          ; unset_old_room_cmd ] )
  | GotRoomId (Ok (room_id, maybe_event_id)) ->
      (model, Tea.Cmd.msg (SetCurrent (room_id, maybe_event_id)))
  | GotRoomId (Error err) ->
      let () = Js.log err in
      ({model with current_room= Error err}, Tea.Cmd.none)
  | Peeked (Ok (room, maybe_event_id)) ->
      let room_model, room_cmd =
        match Js.Dict.get model.rooms room##roomId with
        | Some room_model ->
            (room_model, Tea.Cmd.none)
        | None ->
            Room.init room maybe_event_id
      in
      Js.Dict.set model.rooms room##roomId room_model ;
      (* ( {model with current_room= Some room} *)
      (* , first_scroll_down room_model.scrolled_position room ) *)
      ({model with current_room= Room room}, Tea.Cmd.map (roomMsg room) room_cmd)
      (* , Tea.Cmd.msg (RoomMsg (room, Room.SetCurrent maybe_event_id)) ) *)
  | Peeked (Error err) ->
      let () = Js.log "ERROR WHEN PEEKING:" in
      let () = Js.log err in
      ({model with current_room= Error err}, Tea.Cmd.none)
  | AddRoom room -> (
    match Js.Dict.get model.rooms room##roomId with
    | Some _room_model ->
        (model, Tea.Cmd.none)
    | None ->
        let room_model, room_cmd = Room.init room None in
        Js.Dict.set model.rooms room##roomId room_model ;
        (model, Tea.Cmd.map (roomMsg room) room_cmd) )
  | GotEvent (event, nullable_room, to_start_of_timeline, removed, data) ->
      (* let () = Js.log @@ event in *)
      (* let () = Js.log @@ event##getContent () in *)
      (* let () = *)
      (*   Js.log *)
      (*     ( "Rooms.GotEvent\n  " *)
      (*     ^ event##getType () *)
      (*     ^ " in " *)
      (*     ^ data##timeline##toString () ) *)
      (* in *)
      (* let () = Js.log @@ data##timeline##getTimelineSet () in *)
      (* let () = Js.log @@ event##getType () in *)
      let cmd =
        match (nullable_room |> Js.Nullable.toOption, event##getType ()) with
        | Some event_room, "m.room.message"
        | Some event_room, "m.room.redaction" ->
            let is_current = model.current_room = Room event_room in
            Tea.Cmd.msg
              (RoomMsg
                 ( event_room
                 , Room.GotEvent
                     (event, to_start_of_timeline, removed, data, is_current) )
              )
        | Some event_room, "m.room.encrypted" ->
            Js.log "Got msgtype m.room.encrypted" ;
            let is_current = model.current_room = Room event_room in
            Tea.Cmd.msg
              (RoomMsg
                 ( event_room
                 , Room.GotEvent
                     (event, to_start_of_timeline, removed, data, is_current) )
              )
        | _ ->
            Tea.Cmd.none
      in
      (model, cmd)
  | GotRedaction (_event, _room) ->
      (model, Tea.Cmd.none)
  | GotAccountData (event, room, _previous_event) ->
      let event_type = event##getType () in
      let event_content = event##getContent () in
      (* Js.log event_type ; *)
      (* Js.log event_content ; *)
      (* let display = [%raw {|event_content.display|}] in *)
      ( match (event_type, Js.Dict.get event_content "display") with
      | "org.technostructures.posca.display", Some display -> (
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
  | RoomMsg (_room, GoTo route) ->
      (model, Tea.Cmd.msg (GoTo route))
  | RoomMsg (room, msg) ->
      (* Js.log @@ "room msg for " ^ room##roomId ; *)
      (* Js.log msg; *)
      let before_room_model, before_room_cmd =
        match Js.Dict.get model.rooms room##roomId with
        | Some room_model ->
            (* Js.log "found" ; *)
            (room_model, Tea.Cmd.none)
        | None ->
            (* Js.log "not found" ; *)
            Room.init room None
      in
      let new_room_model, new_room_cmd =
        Room.update room before_room_model msg
      in
      let () = Js.Dict.set model.rooms room##roomId new_room_model in
      ( model
      , Tea.Cmd.map (roomMsg room)
          (Tea.Cmd.batch [before_room_cmd; new_room_cmd]) )
