type msg =
  | GoTo of Router.route
  | SetCurrent of Matrix.event_id option
  | InitializedRoom of Matrix.event_id option
  | LoadedTimelineWindow of
      Matrix.matrix_event option * (Matrix.timeline_window, string) result
  | ChangeDisplay of string
  | ShowDisplayModal
  | HideDisplayModal
  | SentMessage of (< event_id: string > Js.t, string) result
  | ChangedDisplay of (bool, string) result
  | GotEvent of Matrix.matrix_event * bool
  | FetchedEvent of (Matrix.matrix_event, string) result
  | SubRoomMsg of string * Subroom.msg
  | ShowInviteModal
  | HideInviteModal
  | SentInvite of (bool, string) result
  | SetInviteUserId of string
  | SendInvite of Matrix.room_id * string
  | SetInviteError of string
[@@deriving accessors]

type model =
  { display: Matrix.room_type
  ; room: Matrix.room
  ; subrooms: Subroom.model Js.Dict.t
  ; current_event: Matrix.matrix_event option
  ; invite_user_id: string
  ; invite_room_id: string
  ; invite_error: string }

let display_to_string = function
  | Matrix.Chat ->
      "chat"
  | Forum ->
      "forum"
  | Statuses ->
      "statuses"
  | Media ->
      "media"
  | Space ->
      "space"

let display_to_identifier_string = function
  | Matrix.Chat ->
      "org.technostructures.posca.chat"
  | Forum ->
      "org.technostructures.posca.forum"
  | Statuses ->
      "org.technostructures.posca.statuses"
  | Media ->
      "org.technostructures.posca.media"
  | Space ->
      "org.technostructures.posca.space"

let string_to_display = function
  | "org.technostructures.posca.forum" ->
      Matrix.Forum
  | "org.technostructures.posca.statuses" ->
      Statuses
  | "org.technostructures.posca.media" ->
      Media
  | _ ->
      Chat

let msg_to_string = function
  | GoTo _ ->
      "GoTo"
  | SetCurrent _ ->
      "SetCurrent"
  | InitializedRoom _ ->
      "InitializedRoom"
  | LoadedTimelineWindow _ ->
      "LoadedTimelineWindow"
  | ChangeDisplay _ ->
      "ChangeDisplay"
  | ShowDisplayModal ->
      "ShowDisplayModal"
  | HideDisplayModal ->
      "HideDisplayModal"
  | SentMessage _ ->
      "SentMessage"
  | ChangedDisplay _ ->
      "ChangedDisplay"
  | GotEvent _ ->
      "GotEvent 2"
  | FetchedEvent _ ->
      "FetchedEvent"
  | SubRoomMsg (room_id, msg) ->
      Subroom.msg_to_string msg
  | HideInviteModal ->
      "HideInviteModal"
  | ShowInviteModal ->
      "ShowInviteModal"
  | SetInviteUserId _ ->
      "SetInviteUserId"
  | SendInvite _ ->
      "SendInvite"
  | SentInvite _ ->
      "SentInvite"
  | SetInviteError _ ->
      "SetInviteError"

let timeline_set_for_event display (room : Matrix.room) event =
  match event##getThread () |> Js.Undefined.toOption with
  | Some thread ->
      thread##getUnfilteredTimelineSet ()
  | None -> (
    match display with
    | Matrix.Chat ->
        room##getUnfilteredTimelineSet ()
    | _ ->
        let thread = room##createThread (event##getId ()) event [||] false in
        thread##getUnfilteredTimelineSet () )

let subroom_id_of_event_option maybe_event =
  maybe_event
  |. Belt.Option.map (fun event -> event##getId ())
  |. Belt.Option.getWithDefault ""

let get_subroom model maybe_event =
  let subroom_id = subroom_id_of_event_option maybe_event in
  Js.Dict.get model.subrooms subroom_id

let get_current_subroom model = get_subroom model model.current_event

let init_room_cmd room maybe_event_id =
  (* let () = Js.log "init_room_cmd" in *)
  (* let () = Js.log room in *)
  room##createThreadsTimelineSets ()
  |> Js.Promise.then_ (fun _ -> room##fetchRoomThreads ())
  |> Js.Promise.catch (fun _ -> Js.Promise.resolve ())
  |. Tea_promise.cmd (fun _ -> Some (InitializedRoom maybe_event_id))

let fetch_event_cmd room event_id =
  ( match room##findEventById event_id |> Js.Undefined.toOption with
  | Some e ->
      Js.Promise.resolve e
  | None ->
      Matrix.client##fetchRoomEvent room##roomId event_id
      |> Js.Promise.then_ (fun t ->
             let e = [%raw {| matrixc.getEventMapper()(t)|}] in
             Js.Promise.resolve e ) )
  |. Tea_promise.result fetchedEvent

let load_timeline_window_live_cmd timeline_window =
  timeline_window##load Js.Undefined.empty
  |> Js.Promise.then_ (fun _ -> timeline_window##paginate "b" 200)
  |> Js.Promise.then_ (fun _ -> Js.Promise.resolve timeline_window)
  (* |. Tea_promise.result (loadedTimelineWindow None) *)
  |. Tea_promise.result (fun result ->
         Js.log "end of live load cmd" ;
         LoadedTimelineWindow (None, result) )

let load_timeline_window_event_cmd timeline_window event =
  Js.log "0" ;
  let event_id = event##getId () in
  timeline_window##load (Js.Undefined.return event_id)
  |> Js.Promise.then_ (fun _ -> timeline_window##paginate "f" 200)
  |> Js.Promise.then_ (fun _ -> timeline_window##paginate "b" 200)
  |> Js.Promise.then_ (fun _ -> Js.Promise.resolve timeline_window)
  (* |. Tea_promise.result (loadedTimelineWindow (Some event)) *)
  |. Tea_promise.result (fun result ->
         (* SubRoomMsg *)
         (*   ( subroom_id_of_event display event *)
         (*   , Subroom.LoadedTimelineWindow (Some event, result) ) ) *)
         LoadedTimelineWindow (Some event, result) )

let init room ?timeline_set maybe_event_id =
  let () = Js.log "INIT ROOM" in
  ( { display= Matrix.room_type room
    ; subrooms= Js.Dict.empty ()
    ; room
    ; current_event= None
    ; invite_user_id= ""
    ; invite_room_id= ""
    ; invite_error= "" }
  , init_room_cmd room maybe_event_id )

let change_display_cmd display room =
  let content : string Js.Dict.t = Js.Dict.fromList [("display", display)] in
  Tea_promise.result
    (Matrix.client##setRoomAccountData
       room##roomId "org.technostructures.posca.display" content )
    changedDisplay

let update (room : Matrix.room) model = function
  | GoTo _ ->
      (model, Tea.Cmd.none)
  | SetCurrent None ->
      Js.log "n" ;
      ( {model with current_event= None}
      , Tea.Cmd.msg (SubRoomMsg ("", Subroom.SetCurrent None)) )
  | SetCurrent (Some event_id) ->
      Js.log "s" ;
      (model, fetch_event_cmd room event_id)
  | InitializedRoom _ ->
      let () = Js.log "InitializedRoom" in
      let timeline_window =
        Matrix_sdk.Timeline_window.create Matrix.client
          (room##getUnfilteredTimelineSet ())
      in
      (model, load_timeline_window_live_cmd timeline_window)
  | FetchedEvent (Ok event) ->
      Js.log "f" ;
      let subroom_id = event##getId () in
      let cmd1 =
        match Js.Dict.get model.subrooms subroom_id with
        | Some _subroom ->
            Tea.Cmd.none
        | None ->
            let timeline_set =
              timeline_set_for_event model.display room event
            in
            let timeline_window =
              Matrix_sdk.Timeline_window.create Matrix.client timeline_set
            in
            Js.log "2" ;
            load_timeline_window_event_cmd timeline_window event
      in
      let cmd2 =
        Tea.Cmd.msg (SubRoomMsg (subroom_id, Subroom.SetCurrent (Some event)))
      in
      ({model with current_event= Some event}, Tea.Cmd.batch [cmd1; cmd2])
  | FetchedEvent (Error err) ->
      let () = Js.log "EVENT NOT FOUND" in
      let () = Js.log err in
      (model, Tea.Cmd.none)
  | ChangeDisplay display ->
      (* Js.log display ; *)
      let modal = Html.get_element_by_id "display_modal" in
      let () = Html.close_modal_unsafe modal in
      let cmd = change_display_cmd display room in
      ({model with display= string_to_display display}, cmd)
  | ShowDisplayModal ->
      let modal = Html.get_element_by_id "display_modal" in
      let () = Html.show_modal_unsafe modal in
      (model, Tea.Cmd.none)
  | HideDisplayModal ->
      let modal = Html.get_element_by_id "display_modal" in
      let () = Html.close_modal_unsafe modal in
      (model, Tea.Cmd.none)
  | ChangedDisplay (Ok res) ->
      let () = Js.log res in
      (model, Tea.Cmd.none)
  | ChangedDisplay (Error err) ->
      let () = Js.log err in
      (model, Tea.Cmd.none)
  | SentMessage (Ok res) ->
      let () = Js.log res in
      (model, Tea.Cmd.none)
  | SentMessage (Error err) ->
      let () = Js.log err in
      (model, Tea.Cmd.none)
  | GotEvent (event, _is_current) ->
      let subroom_index =
        match event##getThread () |> Js.Undefined.toOption with
        | None ->
            ""
        | Some thread ->
            thread##id
      in
      (* TODO *)
      let is_current_subroom = false in
      ( model
      , Tea.Cmd.msg
          (SubRoomMsg
             (subroom_index, Subroom.GotEvent (event, is_current_subroom)) ) )
  | LoadedTimelineWindow (current_event, Ok timeline_window) ->
      (* Js.log room; *)
      (* Js.log @@ "TW: room " ^ timeline_window##timelineSet##room##roomId ^ " subroom_id " ^ model.id ; *)
      (* Js.log current_event; *)
      (* Js.log timeline_window ; *)
      (* Js.log (timeline_window##getEvents ()); *)
      (* Js.log @@ "TW: room " ^ timeline_window##timelineSet##room##roomId ; *)
      let subroom_index = subroom_id_of_event_option current_event in
      let subroom_model, subroom_cmd =
        Subroom.init subroom_index model.current_event timeline_window
      in
      Js.Dict.set model.subrooms subroom_index subroom_model ;
      (model, Tea.Cmd.map (subRoomMsg subroom_index) subroom_cmd)
  | LoadedTimelineWindow (maybe_event_id, Error err) ->
      Js.log err ; (model, Tea.Cmd.none)
  | SubRoomMsg (_subroom_id, GoTo route) ->
      (model, Tea.Cmd.msg (GoTo route))
  | SubRoomMsg (subroom_id, msg) -> (
    match Js.Dict.get model.subrooms subroom_id with
    | None ->
        let () = Js.log "subroommsg for non existing subroom" in
        (* let () = Js.log msg in *)
        (model, Tea.Cmd.none)
    | Some subroom ->
        let subroom_model, subroom_cmd =
          Subroom.update room model.display subroom msg
        in
        let () = Js.Dict.set model.subrooms subroom_id subroom_model in
        (model, Tea.Cmd.map (subRoomMsg subroom_id) subroom_cmd) )
  | ShowInviteModal ->
      let modal = Html.get_element_by_id "invite_modal" in
      let () = Html.show_modal_unsafe modal in
      (model, Tea.Cmd.none)
  | HideInviteModal ->
      let modal = Html.get_element_by_id "invite_modal" in
      let () = Html.close_modal_unsafe modal in
      (model, Tea.Cmd.none)
  | SetInviteUserId user_id ->
      ({model with invite_user_id= user_id}, Tea.Cmd.none)
  | SendInvite (room_id, user_id) ->
      let cmd =
        if model.invite_user_id = "" then Tea.Cmd.none
        else
          Tea_promise.result
            (Matrix.client##invite room_id model.invite_user_id)
            sentInvite
      in
      ({model with invite_user_id= ""}, cmd)
  | SentInvite (Ok _) ->
      Js.log "invite sent" ;
      ({model with invite_error= ""}, Tea.Cmd.msg hideInviteModal)
  | SentInvite (Error err) ->
      Js.log ("error sending invite: " ^ err) ;
      (model, Tea.Cmd.msg (setInviteError err))
  | SetInviteError err ->
      ({model with invite_error= err}, Tea.Cmd.none)
