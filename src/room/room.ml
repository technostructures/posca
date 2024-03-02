type msg =
  | GoTo of Router.route
  | SetCurrent of Matrix.event_id option
  | SaveMessage of string
  | ChangeDisplay of string
  | SendMessage
  | Scrolled of Scroll.scroll_position
  | SentMessage of (< event_id: string > Js.t, string) Tea.Result.t
  | PaginatedBackwards of int option * (bool, string) Tea.Result.t
  | ChangedDisplay of (bool, string) Tea.Result.t
  | Focus of Matrix.event_id * Matrix.event_id option
  | Redact of Matrix.matrix_event
  | EventMsg of Matrix.matrix_event * Event.msg
  | LoadedTimelineWindow of
      string option * (Matrix.timeline_window, string) Tea.Result.t
  | GotEvent of Matrix.matrix_event * bool
  | GotEventTimeline of
      (Matrix.event_timeline * Matrix.matrix_event, string) Tea.Result.t
[@@bs.deriving {accessors}]

type status = Loading | Loaded

type model =
  { new_message: string
  ; scrolled_position: Scroll.scroll_position
  ; display: Matrix.room_type
  ; events: Event.model array
  ; timeline_window: Matrix.timeline_window
  ; current_event: Matrix.matrix_event option
  ; status: status }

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
  | SaveMessage _ ->
      "SaveMessage"
  | ChangeDisplay _ ->
      "ChangeDisplay"
  | SendMessage ->
      "SendMessage"
  | Scrolled _ ->
      "Scrolled"
  | SentMessage _ ->
      "SentMessage"
  | PaginatedBackwards _ ->
      "PaginatedBackwards"
  | ChangedDisplay _ ->
      "ChangedDisplay"
  | Focus _ ->
      "Focus"
  | Redact _ ->
      "Redact"
  | EventMsg _ ->
      "EventMsg"
  | GotEvent _ ->
      "GotEvent"
  | LoadedTimelineWindow _ ->
      "LoadedTimelineWindow"
  | GotEventTimeline _ ->
      "GotEventTimeline"

let load_timeline_window_cmd room timeline_window maybe_event_id =
  room##createThreadsTimelineSets ()
  |> Js.Promise.then_ (fun _ -> room##fetchRoomThreads ())
  |> Js.Promise.catch (fun _ -> Js.Promise.resolve ())
  |> Js.Promise.then_ (fun _ ->
         match maybe_event_id with
         | Some event_id -> (
           match room##findEventById event_id |> Js.Undefined.toOption with
           | Some e ->
               Js.Promise.resolve (Some e)
           | None ->
               Matrix.client##fetchRoomEvent room##roomId event_id
               |> Js.Promise.then_ (fun t ->
                      let e = [%raw {| matrixc.getEventMapper()(t)|}] in
                      Js.Promise.resolve (Some e) ) )
         | None ->
             Js.Promise.resolve None )
  |> Js.Promise.then_ (fun maybe_event ->
         let new_timeline_window =
           Tablecloth.Option.andThen maybe_event ~f:(fun event ->
               event##getThread () |> Js.Undefined.toOption )
           |> Tablecloth.Option.map ~f:(fun thread ->
                  thread##getUnfilteredTimelineSet ()
                  |> Matrix_sdk.Timeline_window.create Matrix.client )
           |. Belt.Option.getWithDefault timeline_window
         in
         new_timeline_window##load (Js.Undefined.fromOption maybe_event_id)
         |> Js.Promise.then_ (fun _ -> Js.Promise.resolve new_timeline_window) )
  |. Tea_promise.result (loadedTimelineWindow maybe_event_id)

let init room ?timeline_set maybe_event_id =
  let timeline_window =
    Belt.Option.getWithDefault timeline_set (room##getUnfilteredTimelineSet ())
    |> Matrix_sdk.Timeline_window.create Matrix.client
  in
  ( { new_message= ""
    ; scrolled_position= Down
    ; display= Matrix.room_type room
    ; events= [||]
    ; timeline_window
    ; current_event= None
    ; status= Loading }
  , load_timeline_window_cmd room timeline_window maybe_event_id )

let paginate_backwards_cmd timeline_window scroll_height =
  timeline_window##paginate "b" 40
  (* |> Js.Promise.then_ (fun result -> *)
  (*        let _ = *)
  (*          Scroll.timeout_scroll_down ~offset:(Scroll.current_height ()) () *)
  (*        in *)
  (*        Js.Promise.resolve result ) *)
  |. Tea_promise.result (paginatedBackwards scroll_height)

let get_event_timeline_cmd room event_id =
  Matrix.client##getEventTimeline (room##getUnfilteredTimelineSet ()) event_id
  |> Js.Promise.then_ (fun timeline ->
         match room##findEventById event_id |> Js.Undefined.toOption with
         | Some event ->
             Js.Promise.resolve (timeline, event)
         | None ->
             Js.Promise.reject @@ Js.Exn.raiseError "Cannot find event" )
  |. Tea_promise.result gotEventTimeline

let change_display_cmd display room =
  let content : string Js.Dict.t = Js.Dict.fromList [("display", display)] in
  Tea_promise.result
    (Matrix.client##setRoomAccountData
       room##roomId "org.technostructures.posca.display" content )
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

let scroll_down_cmd ?offset () =
  Tea_cmd.call (fun _enqueue ->
      let _ = Scroll.timeout_scroll_down ?offset () in
      () )

let keep_scrolled_down scrolled_position =
  match scrolled_position with
  | Scroll.Down ->
      scroll_down_cmd ()
  | _ ->
      Tea.Cmd.none

let init_scroll_cmd scrolled_position = function
  | Matrix.Chat ->
      keep_scrolled_down scrolled_position
  | Forum ->
      keep_scrolled_down scrolled_position
  | Statuses ->
      Tea.Cmd.none
  | Media ->
      Tea.Cmd.none
  | Space ->
      Tea.Cmd.none

let new_event_scroll_cmd scrolled_position = function
  | Matrix.Chat ->
      keep_scrolled_down scrolled_position
  | Forum ->
      keep_scrolled_down scrolled_position
  | Statuses ->
      Tea.Cmd.none
  | Media ->
      Tea.Cmd.none
  | Space ->
      Tea.Cmd.none

let paginated_scroll_cmd offset = function
  | Matrix.Chat ->
      scroll_down_cmd ~offset ()
  | Forum ->
      scroll_down_cmd ~offset ()
  | Statuses ->
      Tea.Cmd.none
  | Media ->
      Tea.Cmd.none
  | Space ->
      Tea.Cmd.none

let scrolled_cmd display direction timeline_window =
  let scroll_height = Scroll.current_height () in
  match (display, direction) with
  | Matrix.Chat, Scroll.Up ->
      paginate_backwards_cmd timeline_window scroll_height
  | Forum, Up ->
      paginate_backwards_cmd timeline_window scroll_height
  | Statuses, Down ->
      paginate_backwards_cmd timeline_window None
  | Media, Down ->
      paginate_backwards_cmd timeline_window None
  | _ ->
      Tea.Cmd.none

let redact_cmd matrix_event =
  let room_id = matrix_event##getRoomId () in
  Tea_promise.result
    (Matrix.client##redactEvent room_id (matrix_event##getId ()))
    sentMessage

let get_events model = model.timeline_window##getEvents ()

let filter_context model events =
  match model.current_event with
  | None ->
      events
  | Some event ->
      if
        Matrix.client##supportsThreads ()
        && Js.Undefined.testAny model.timeline_window##timelineSet##thread
      then [|event|]
      else events

let filter_displayable model events =
  Belt.Array.keep events (fun event ->
      match
        ( event##isRedaction ()
        , event##getContent () = [%raw {|{}|}]
        , event##isRelation (Js.Undefined.return "m.room.redaction") ()
        , event##isRelation (Js.Undefined.return "m.replace") ()
        , event##getType () )
      with
      | false, false, false, false, "m.room.message" ->
          true
      | _ ->
          false )

let build_event_tree model events =
  match model.current_event with
  | Some event ->
      Event.build_tree events |> Event.filter_for event
  | None ->
      if Matrix.client##supportsThreads () then
        Event.build_tree_from_thread_roots events
      else Event.build_tree events

let init_events room model =
  let events =
    get_events model |> filter_context model |> filter_displayable model
  in
  events |> build_event_tree model

let update room model = function
  | GoTo _ ->
      (model, Tea.Cmd.none)
  | SetCurrent maybe_event_id ->
      if
        maybe_event_id
        = Belt.Option.map model.current_event (fun e -> e##getId ())
      then (model, Tea.Cmd.none)
      else init room maybe_event_id
  | SaveMessage message ->
      ({model with new_message= message}, Tea.Cmd.none)
  | ChangeDisplay display ->
      (* Js.log display ; *)
      let cmd = change_display_cmd display room in
      ({model with display= string_to_display display}, cmd)
  | SendMessage ->
      if model.new_message == "" then (model, Tea.Cmd.none)
      else
        let cmd = send_message_cmd model.new_message room in
        ({model with new_message= ""}, cmd)
  | Scrolled direction ->
      (* let cmd = scrolled_cmd model.display direction room in *)
      let cmd =
        match model.current_event with
        | None ->
            scrolled_cmd model.display direction model.timeline_window
        | Some _ ->
            Tea.Cmd.none
      in
      ({model with scrolled_position= direction}, cmd)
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
  | PaginatedBackwards (offset, Tea.Result.Ok res) ->
      let () = Js.log res in
      (model, paginated_scroll_cmd offset model.display)
  | PaginatedBackwards (_, Tea.Result.Error err) ->
      let () = Js.log err in
      (model, Tea.Cmd.none)
  | Focus (event_id, parent_id) ->
      let events = Event.focus_list model.events event_id parent_id in
      ({model with events}, Tea.Cmd.none)
  | Redact event ->
      (model, redact_cmd event)
  | EventMsg (matrix_event, event_msg) ->
      let events, cmd =
        Event.update_events model.events matrix_event event_msg
      in
      ({model with events}, Tea.Cmd.map (eventMsg matrix_event) cmd)
  | GotEvent (matrix_event, is_current) ->
      let events = Event.add_event model.events matrix_event in
      let cmd = new_event_scroll_cmd model.scrolled_position model.display in
      ({model with events}, cmd)
  | GotEventTimeline (Tea.Result.Ok (timeline, matrix_event)) ->
      let events = init_events room model in
      ( {model with events; current_event= Some matrix_event; status= Loaded}
      , Tea.Cmd.none )
  | GotEventTimeline (Tea.Result.Error err) ->
      let () = Js.log "ERROR in GotEventTimeline" in
      let () = Js.log err in
      (model, Tea.Cmd.none)
  | LoadedTimelineWindow (maybe_event_id, Tea.Result.Ok timeline_window) ->
      let current_event =
        Tablecloth.Option.andThen maybe_event_id ~f:(fun event_id ->
            room##findEventById event_id |> Js.Undefined.toOption )
      in
      let model = {model with current_event; timeline_window} in
      let events = init_events room model in
      ({model with events; status= Loaded}, Tea.Cmd.none)
  | LoadedTimelineWindow (maybe_event_id, Tea.Result.Error err) ->
      Js.log err ; (model, Tea.Cmd.none)
