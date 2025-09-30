type msg =
  | GoTo of Router.route
  | SetCurrent of Matrix.event_id option
  | UnsetCurrent
  | InitializedRoom of Matrix.event_id option
  | LoadedTimelineWindow of
      Matrix.matrix_event option * (Matrix.timeline_window, string) result
  | ChangeDisplay of string
  | SentMessage of (< event_id: string > Js.t, string) result
  | ChangedDisplay of (bool, string) result
  | GotEvent of
      Matrix.matrix_event
      * bool Js.Undefined.t (* toStartOfTimeline *)
      * bool (* removed *)
      * Matrix_sdk.Client.room_timeline_data
      * bool
  | FetchedEvent of (Matrix.matrix_event, string) result
  | EventMsg of Matrix.matrix_event * Event.msg
  | TimelineMsg of string * Timeline.msg
  | JoinRoom
  | RoomJoined of (< room_id: string > Js.t, string) result
  | LeaveRoom
  | RoomLeft of (unit, string) result
  | ShowModal of Room_modals.modal
  | CloseModal of Room_modals.modal
  | RedactMessage of Matrix.matrix_event
  | RedactedMessage of (< event_id: string > Js.t, string) result
  | SetInviteUserId of string
  | SendInvite
  | InviteSent of (unit, string) result
  | SearchUserDirectory of string
  | UserDirectorySearchResult of (Matrix.user array, string) result
[@@deriving accessors]

type model =
  { display: Matrix.room_type
  ; room: Matrix.room
  ; current_room: bool
  ; timelines: Timeline.model Js.Dict.t
  ; current_thread: string option (* TODO: current_event may be enough *)
  ; current_event: Matrix.matrix_event option
  ; confirm_delete_message: Matrix.matrix_event option
  ; invite_user_id: string }

let display_to_string = function
  | Matrix.Chat ->
      "chat"
  | Forum ->
      "forum"
  | Microblogging ->
      "microblogging"
  | Media ->
      "media"
  | Space ->
      "space"

let display_to_identifier_string = function
  | Matrix.Chat ->
      "org.technostructures.posca.chat"
  | Forum ->
      "org.technostructures.posca.forum"
  | Microblogging ->
      "org.technostructures.posca.microblogging"
  | Media ->
      "org.technostructures.posca.media"
  | Space ->
      "org.technostructures.posca.space"

let string_to_display = function
  | "org.technostructures.posca.forum" ->
      Matrix.Forum
  | "org.technostructures.posca.microblogging" ->
      Microblogging
  | "org.technostructures.posca.media" ->
      Media
  | _ ->
      Chat

let msg_to_string = function
  | GoTo _ ->
      "GoTo"
  | SetCurrent None ->
      "Room.SetCurrent None"
  | SetCurrent (Some event_id) ->
      "Room.SetCurrent " ^ event_id
  | UnsetCurrent ->
      "Room.UnsetCurrent"
  | InitializedRoom _ ->
      "InitializedRoom"
  | LoadedTimelineWindow _ ->
      "LoadedTimelineWindow"
  | ChangeDisplay _ ->
      "ChangeDisplay"
  | SentMessage _ ->
      "SentMessage"
  | ChangedDisplay _ ->
      "ChangedDisplay"
  | GotEvent _ ->
      "GotEvent 2"
  | FetchedEvent _ ->
      "FetchedEvent"
  | EventMsg (_event_id, msg) ->
      Event.msg_to_string msg
  | TimelineMsg (_room_id, msg) ->
      Timeline.msg_to_string msg
  | JoinRoom ->
      "JoinRooms"
  | RoomJoined _ ->
      "RoomJoined"
  | LeaveRoom ->
      "LeaveRoom"
  | RoomLeft _ ->
      "RoomLeft"
  | ShowModal _ ->
      "ShowModal"
  | CloseModal _ ->
      "CloseModal"
  | RedactMessage _ ->
      "RedactMessage"
  | RedactedMessage _ ->
      "RedactedMessage"
  | SetInviteUserId _ ->
      "SetInviteUserId"
  | SendInvite ->
      "SendInvite"
  | InviteSent _ ->
      "InviteSent"
  | SearchUserDirectory _ ->
      "SearchUserDirectory"
  | UserDirectorySearchResult _ ->
      "UserDirectorySearchResult"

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

let thread_id_of_event event =
  match event##threadRootId |> Js.Undefined.toOption with
  | Some thread_id ->
      thread_id
  | None ->
      ""

let thread_id_of_event_option = function
  | Some event ->
      thread_id_of_event event
  | None ->
      ""

let timeline_id_of_event display event =
  match event##threadRootId |> Js.Undefined.toOption with
  | Some thread_id ->
      thread_id
  | None -> (
    match display with Matrix.Chat -> "" | _ -> event##getId () )

let timeline_id_of_event_option display = function
  | Some event ->
      timeline_id_of_event display event
  | None ->
      ""

let get_timeline model maybe_event =
  (* timeline_id_of_event_option maybe_event in *)
  let timeline_id =
    match maybe_event with
    | Some event ->
        timeline_id_of_event model.display event
    | None ->
        ""
  in
  Js.Dict.get model.timelines timeline_id

let get_current_timeline model = get_timeline model model.current_event

let log_timeline_window tw =
  Js.log @@ Belt.Array.map (tw##getEvents ()) (fun e -> e##getContent ())

let init_room_cmd room maybe_event_id =
  (* let () = Js.log "init_room_cmd" in *)
  (* let () = Js.log room in *)
  (* we may want to populate the list of threads? *)
  room##createThreadsTimelineSets ()
  |> Js.Promise.then_ (fun _ -> room##fetchRoomThreads ())
  |> Js.Promise.catch (fun _ -> Js.Promise.resolve ())
  |. Tea_promise.cmd (fun _ -> Some (InitializedRoom maybe_event_id))
(* Tea.Cmd.msg (InitializedRoom maybe_event_id) *)
(* Tea.Cmd.none *)

let fetch_event_cmd room event_id =
  ( match room##findEventById event_id |> Js.Undefined.toOption with
  | Some e ->
      Js.Promise.resolve e
  | None ->
      Matrix.Client.client##fetchRoomEvent room##roomId event_id
      |> Js.Promise.then_ (fun _t ->
             let e = [%raw {| matrixc.getEventMapper()(_t)|}] in
             Js.Promise.resolve e ) )
  |. Tea_promise.result fetchedEvent

let load_timeline_window_live_cmd timeline_window =
  (* Js.log "load timeline window live" ; *)
  (* Js.log timeline_window ; *)
  timeline_window##load Js.Undefined.empty
  |> Js.Promise.then_ (fun _ -> timeline_window##paginate "b" 60 true)
  |> Js.Promise.then_ (fun _ -> Js.Promise.resolve timeline_window)
  (* |. Tea_promise.result (loadedTimelineWindow None) *)
  |. Tea_promise.result (fun result ->
         (* Js.log "end of live load cmd" ; *)
         LoadedTimelineWindow (None, result) )

let load_timeline_window_event_cmd timeline_window event =
  (* Js.log "load timeline window event" ; *)
  (* Js.log timeline_window ; *)
  (* Js.Promise.resolve timeline_window *)
  let event_id = event##getId () in
  timeline_window##load (Js.Undefined.return event_id)
  |> Js.Promise.then_ (fun _ -> timeline_window##paginate "f" 200 true)
  |> Js.Promise.then_ (fun _ -> timeline_window##paginate "b" 200 true)
  |> Js.Promise.then_ (fun _ -> Js.Promise.resolve timeline_window)
  (* |. Tea_promise.result (loadedTimelineWindow (Some event)) *)
  |. Tea_promise.result (fun result ->
         (* TimelineMsg *)
         (*   ( timeline_id_of_event event *)
         (*   , Timeline.LoadedTimelineWindow (Some event, result) ) ) *)
         LoadedTimelineWindow (Some event, result) )

let init room maybe_event_id =
  (* let () = Js.log "INIT ROOM" in *)
  ( { display= Matrix.room_type room
    ; timelines= Js.Dict.empty ()
    ; room
    ; current_room= false
    ; current_thread= None
    ; current_event= None
    ; confirm_delete_message= None
    ; invite_user_id= "" }
  , init_room_cmd room maybe_event_id )

let change_display_cmd display room =
  let content : string Js.Dict.t = Js.Dict.fromList [("display", display)] in
  Tea_promise.result
    (Matrix.Client.client##setRoomAccountData
       room##roomId "org.technostructures.posca.display" content )
    changedDisplay

let leave_room_cmd room_id =
  Matrix.Client.client##leave room_id |. Tea_promise.result roomLeft

let redact_cmd event msg =
  let room_id = event##getRoomId () in
  Tea_promise.result
    (Matrix.Client.client##redactEvent room_id (event##getId ()))
    msg

let set_or_create_timeline model timeline_index timeline_window =
  match Js.Dict.get model.timelines timeline_index with
  | Some timeline ->
      Js.Dict.set model.timelines timeline_index {timeline with timeline_window} ;
      Tea.Cmd.none
  | None ->
      let timeline_model, timeline_cmd =
        Timeline.init model.display timeline_index model.current_event
          timeline_window
      in
      Js.Dict.set model.timelines timeline_index timeline_model ;
      Tea.Cmd.map (timelineMsg timeline_index) timeline_cmd

let join_room_cmd room_id =
  (* Matrix.Client.client##joinRoom room_id join_opts *)
  let current_user_id = Matrix.Client.client##getUserId () in
  let join_opts = [%mel.obj {reason= ""; user_id= current_user_id}] in
  Matrix.Client.client##joinRoom room_id join_opts
  |. Tea_promise.result roomJoined

let search_user_directory_cmd search_term =
  if String.length search_term < 2 then Tea.Cmd.none
  else
    let search_params = [%mel.obj {term= search_term}] in
    let () = Js.log ("Searching:", search_params) in
    Matrix.Client.client##searchUserDirectory search_params
    |. Tea_promise.result (function
         | Ok response ->
             let users =
               Belt.Array.keepMap response##results Js.Nullable.toOption
             in
             userDirectorySearchResult (Ok users)
         | Error err ->
             userDirectorySearchResult (Error err) )

let update (room : Matrix.room) model = function
  | GoTo _ ->
      (model, Tea.Cmd.none)
  | SetCurrent None ->
      (* Js.log "SetCurrent None" ; *)
      (* let set_timeline_current_cmd = *)
      (*   Tea.Cmd.msg (TimelineMsg ("", Timeline.SetCurrent None)) *)
      (* in *)
      let timeline_window =
        Matrix_sdk.Timeline_window.create Matrix.Client.client
          (room##getUnfilteredTimelineSet ())
      in
      let init_timeline_cmd = set_or_create_timeline model "" timeline_window in
      let load_live_timeline_cmd =
        load_timeline_window_live_cmd timeline_window
      in
      let unfocus_cmd =
        match model.current_event with
        | None ->
            Tea.Cmd.none
        | Some previous_event ->
            Tea.Cmd.msg (EventMsg (previous_event, Event.Unfocus))
      in
      ( {model with current_room= true; current_event= None}
      , Tea.Cmd.batch [init_timeline_cmd; load_live_timeline_cmd; unfocus_cmd]
      )
  | SetCurrent (Some event_id) ->
      ({model with current_room= true}, fetch_event_cmd room event_id)
  | UnsetCurrent ->
      ({model with current_room= false}, Tea.Cmd.none)
  | InitializedRoom _ ->
      (* let () = Js.log "InitializedRoom" in *)
      let timeline_window =
        Matrix_sdk.Timeline_window.create Matrix.Client.client
          (room##getUnfilteredTimelineSet ())
      in
      let init_timeline_cmd = set_or_create_timeline model "" timeline_window in
      (model, init_timeline_cmd)
  | FetchedEvent (Ok event) ->
      let timeline_index = timeline_id_of_event model.display event in
      (* Js.log timeline_index ; *)
      let set_current_or_load_cmd =
        match Js.Dict.get model.timelines timeline_index with
        | Some timeline
          when not
               @@ Js.Undefined.testAny
                    (timeline.timeline_window##timelineSet##findEventById
                       (event##getId ()) ) ->
            Tea.Cmd.msg
              (TimelineMsg (timeline_index, Timeline.SetCurrent (Some event)))
        | _ ->
            let timeline_set =
              timeline_set_for_event model.display room event
            in
            let timeline_window =
              Matrix_sdk.Timeline_window.create Matrix.Client.client
                timeline_set
            in
            let timeline_model, timeline_cmd =
              Timeline.init model.display timeline_index model.current_event
                timeline_window
            in
            Js.Dict.set model.timelines timeline_index timeline_model ;
            Tea.Cmd.batch
              [ Tea.Cmd.map (timelineMsg timeline_index) timeline_cmd
              ; load_timeline_window_event_cmd timeline_window event ]
      in
      let focus_cmd =
        (* Tea.Cmd.msg (TimelineMsg (timeline_index, Timeline.SetCurrent (Some event))) *)
        Tea.Cmd.msg (EventMsg (event, Event.Focus))
      in
      let unfocus_cmd =
        match model.current_event with
        | None ->
            Tea.Cmd.none
        | Some previous_event ->
            Tea.Cmd.msg (EventMsg (previous_event, Event.Unfocus))
      in
      ( {model with current_event= Some event}
      , Tea.Cmd.batch [set_current_or_load_cmd; focus_cmd; unfocus_cmd] )
  | FetchedEvent (Error err) ->
      let () = Js.log "EVENT NOT FOUND" in
      let () = Js.log err in
      (model, Tea.Cmd.none)
  | ChangeDisplay display ->
      (* Js.log display ; *)
      let () = Html.close_modal "display_modal" in
      let cmd = change_display_cmd display room in
      ({model with display= string_to_display display}, cmd)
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
  | GotEvent (event, to_start_of_timeline, removed, data, is_current) ->
      Event.get_state_with_room room event |> ignore ;
      (* Js.log @@ event##getContent () ; *)
      (* Event.add_in_tree room event ; *)
      Belt.List.forEach
        (Event.awaited_event_msgs @@ event##getId ())
        (fun msg -> Event.update_event room event msg |> ignore) ;
      (* let timeline_index = *)
      (*   match event##getThread () |> Js.Undefined.toOption with *)
      (*   | None -> *)
      (*       "" *)
      (*   | Some thread -> *)
      (*       thread##id *)
      (* in *)
      let event_timeline = thread_id_of_event event in
      let current_timeline = thread_id_of_event_option model.current_event in
      (* Js.log event_timeline ; *)
      let is_current_timeline =
        is_current && event_timeline = current_timeline
      in
      ( model
      , Tea.Cmd.msg
          (TimelineMsg
             ( event_timeline
             , Timeline.GotEvent
                 ( event
                 , to_start_of_timeline
                 , removed
                 , data
                 , is_current_timeline ) ) ) )
  | LoadedTimelineWindow (current_event, Ok _timeline_window) ->
      (* Js.log room##roomId; *)
      (* Js.log @@ "TW: room " ^ timeline_window##timelineSet##room##roomId ; *)
      (* Js.log current_event; *)
      (* Js.log timeline_window ; *)
      (* Js.log @@ log_timeline_window timeline_window ; *)
      (* Js.log (timeline_window##getEvents ()) ; *)
      (* Js.log @@ "TW: room " ^ timeline_window##timelineSet##room##roomId ; *)
      let timeline_index =
        timeline_id_of_event_option model.display current_event
      in
      (* Js.log timeline_index ; *)
      ( model
      , Tea.Cmd.batch
          [ Tea.Cmd.msg
              (TimelineMsg (timeline_index, Timeline.LoadedTimelineWindow))
          ; Tea.Cmd.msg
              (TimelineMsg (timeline_index, Timeline.SetCurrent current_event))
          ] )
  | LoadedTimelineWindow (_current_event, Error err) ->
      Js.log err ; (model, Tea.Cmd.none)
  | EventMsg (_event, GoTo route) ->
      (model, Tea.Cmd.msg (GoTo route))
  | EventMsg (event, event_msg) ->
      let event_cmd = Event.update_event room event event_msg in
      (model, Tea.Cmd.map (eventMsg event) event_cmd)
  | TimelineMsg (_timeline_id, GoTo route) ->
      (model, Tea.Cmd.msg (GoTo route))
  | TimelineMsg (_, Scrolled _) when not model.current_room ->
      (* Js.log "ignored scroll"; *)
      (model, Tea.Cmd.none)
  | TimelineMsg (_timeline_id, SelectForRedaction event) ->
      ( {model with confirm_delete_message= Some event}
      , Tea.Cmd.msg (showModal ConfirmDeleteMessage) )
  | TimelineMsg (_timeline_id, ShowModal modal) ->
      (model, Tea.Cmd.msg (ShowModal modal))
  | TimelineMsg (_timeline_id, CloseModal modal) ->
      (model, Tea.Cmd.msg (CloseModal modal))
  | TimelineMsg (_timeline_id, EventMsg (event, event_msg)) ->
      let event_cmd = Event.update_event room event event_msg in
      (model, Tea.Cmd.map (eventMsg event) event_cmd)
  | TimelineMsg (timeline_id, msg) -> (
    (* TODO *)
    match Js.Dict.get model.timelines timeline_id with
    | None ->
        (* let () = *)
        (*   Js.log @@ "TimelineMsg for non existing timeline\n" ^ room##roomId *)
        (*   ^ "\n" ^ timeline_id *)
        (* in *)
        (* let () = Js.log msg in *)
        (model, Tea.Cmd.none)
    | Some timeline ->
        let timeline_model, timeline_cmd =
          Timeline.update room model.display timeline msg
        in
        let () = Js.Dict.set model.timelines timeline_id timeline_model in
        (model, Tea.Cmd.map (timelineMsg timeline_id) timeline_cmd) )
  | JoinRoom ->
      (model, join_room_cmd room##roomId)
  | LeaveRoom ->
      (model, leave_room_cmd room##roomId)
  | RoomLeft (Ok ()) ->
      let () = Matrix.Client.client##forget room##roomId |> ignore in
      let cmd = goTo Index |> Tea.Cmd.msg in
      (model, cmd)
  | RoomLeft (Error err) ->
      let () = Js.log err in
      (model, Tea.Cmd.none)
  | ShowModal modal ->
      let () = Room_modals.show modal in
      (model, Tea.Cmd.none)
  | CloseModal modal ->
      let () = Room_modals.close modal in
      (model, Tea.Cmd.none)
  | RedactMessage event ->
      ( {model with confirm_delete_message= None}
      , Tea.Cmd.batch
          [ redact_cmd event redactedMessage
          ; Tea.Cmd.msg (CloseModal ConfirmDeleteMessage) ] )
  | RedactedMessage (Ok _res) ->
      (* let () = Js.log res in *)
      (model, Tea.Cmd.none)
  | RedactedMessage (Error err) ->
      let () = Js.log err in
      (* TODO: show an error message *)
      (model, Tea.Cmd.none)
  | RoomJoined _ ->
      (model, Tea.Cmd.none)
  | SetInviteUserId search_term ->
      ( {model with invite_user_id= search_term}
      , Tea.Cmd.msg (SearchUserDirectory search_term) )
  | SendInvite ->
      let cmd =
        if model.invite_user_id = "" then Tea.Cmd.none
        else
          Matrix.Client.client##invite room##roomId model.invite_user_id None
          |. Tea_promise.result inviteSent
      in
      ({model with invite_user_id= ""}, cmd)
  | InviteSent (Ok _res) ->
      (* TODO: Show success message *)
      (model, Tea.Cmd.msg (CloseModal InviteUser))
  | InviteSent (Error err) ->
      (* TODO: Show error message *)
      let () = Js.log ("Invite failed: " ^ err) in
      (model, Tea.Cmd.none)
  | SearchUserDirectory search_term ->
      (model, search_user_directory_cmd search_term)
  | UserDirectorySearchResult (Ok user_ids) ->
      let () = Js.log ("Search result: ", user_ids) in
      (model, Tea.Cmd.none)
  | UserDirectorySearchResult (Error err) ->
      let () = Js.log ("Search failed: " ^ err) in
      (model, Tea.Cmd.none)
