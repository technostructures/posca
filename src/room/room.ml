type msg =
  | GoTo of Router.route
  | SetCurrent of Matrix.event_id option
  | SaveMessage of string
  | ChangeDisplay of string
  | SendMessage of string
  | Scrolled of Scroll.scroll_position
  | SentMessage of (< event_id: string > Js.t, string) Tea.Result.t
  | PaginatedBackwards of int option * (bool, string) Tea.Result.t
  | ChangedDisplay of (bool, string) Tea.Result.t
  | Focus of Matrix.event_id * Matrix.event_id option
  | Redact of Matrix.matrix_event
  | EventMsg of Matrix.matrix_event * Event.msg
  | GotEvent of Matrix.matrix_event * bool
  | GotEventTimeline of
      (Matrix.event_timeline * Matrix.matrix_event, string) Tea.Result.t
[@@bs.deriving {accessors}]

type model =
  { new_message: string
  ; scrolled_position: Scroll.scroll_position
  ; display: Matrix.room_type
  ; events: Event.model array
  ; timeline: Matrix.event_timeline
  ; current_event: Matrix.matrix_event option }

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

let string_to_display = function
  | "forum" ->
      Matrix.Forum
  | "statuses" ->
      Statuses
  | "media" ->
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
  | SendMessage _ ->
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
  | GotEventTimeline _ ->
      "GotEventTimeline"

let init room =
  let live_timeline = room##getLiveTimeline () in
  { new_message= ""
  ; scrolled_position= Down
  ; display= Matrix.room_type room
  ; events= Event.init live_timeline
  ; timeline= live_timeline
  ; current_event= None }

let paginate_backwards_cmd room scroll_height =
  let live_timeline = room##getLiveTimeline () in
  let opts = [%bs.obj {backwards= true; limit= 20}] in
  Matrix.client##paginateEventTimeline live_timeline opts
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

let scrolled_cmd display direction room =
  let scroll_height = Scroll.current_height () in
  match (display, direction) with
  | Matrix.Chat, Scroll.Up ->
      paginate_backwards_cmd room scroll_height
  | Forum, Up ->
      paginate_backwards_cmd room scroll_height
  | Statuses, Down ->
      paginate_backwards_cmd room None
  | Media, Down ->
      paginate_backwards_cmd room None
  | _ ->
      Tea.Cmd.none

let redact_cmd matrix_event =
  let room_id = matrix_event##getRoomId () in
  Tea_promise.result
    (Matrix.client##redactEvent room_id (matrix_event##getId ()))
    sentMessage

let update room model = function
  | GoTo _ ->
      (model, Tea.Cmd.none)
  | SetCurrent maybe_event -> (
    (* (model, Tea.Cmd.none) *)
    match maybe_event with
    | None ->
        let timeline = room##getLiveTimeline () in
        let events = Event.init timeline in
        ( {model with timeline; events; current_event= None}
        , Tea.Cmd.batch
            [ paginate_backwards_cmd room None
            ; init_scroll_cmd model.scrolled_position model.display ] )
    | Some event_id ->
        (model, get_event_timeline_cmd room event_id) )
  | SaveMessage message ->
      ({model with new_message= message}, Tea.Cmd.none)
  | ChangeDisplay display ->
      (* Js.log display ; *)
      let cmd = change_display_cmd display room in
      ({model with display= string_to_display display}, cmd)
  | SendMessage message ->
      let cmd = send_message_cmd message room in
      ({model with new_message= ""}, cmd)
  | Scrolled direction ->
      (* let cmd = scrolled_cmd model.display direction room in *)
      let cmd =
        match model.current_event with
        | None ->
            scrolled_cmd model.display direction room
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
      (* let events = Event.add_event model.events matrix_event in *)
      let events = Event.init model.timeline in
      (* temporary hack *)
      let cmd = new_event_scroll_cmd model.scrolled_position model.display in
      ({model with events}, cmd)
  | GotEventTimeline (Tea.Result.Ok (timeline, matrix_event)) ->
      (* let () = Js.log res in *)
      (* ({model with timeline}, Tea.Cmd.none) *)
      (* let parent_event = Event.get_parent matrix_event |. Belt.Option.map (fun parent_id -> room##findEventById parent_id) in *)
      (* ({model with timeline}, Tea.Cmd.msg (EventMsg (matrix_event, Focus parent_event))) *)
      let events = Event.init timeline |> Event.filter_for matrix_event in
      ( {model with timeline; events; current_event= Some matrix_event}
      , Tea.Cmd.none )
  | GotEventTimeline (Tea.Result.Error err) ->
      let () = Js.log err in
      (model, Tea.Cmd.none)
