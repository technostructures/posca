type msg =
  | GoTo of Router.route
  | SetCurrent of Matrix.matrix_event option
  | LoadEvents
  | GotEvent of
      Matrix.matrix_event
      * bool Js.Undefined.t (* toStartOfTimeline *)
      * bool (* removed *)
      * Matrix_sdk.Client.room_timeline_data
      * bool
  | Scrolled of Scroll.scroll_position
  | PaginatedBackwards of int option * (bool, string) result
  | PaginatedForwards of (bool, string) result
  (* | Focus of Matrix.event_id * Matrix.event_id option *)
  | RedactMessage of Matrix.matrix_event
  | RedactReaction of Matrix.matrix_event
  | SentMessage of (< event_id: string > Js.t, string) result
  | RedactedMessage of (< event_id: string > Js.t, string) result
  | RedactedReaction of (< event_id: string > Js.t, string) result
  | EventMsg of Matrix.matrix_event * Event.msg
  | ShowSendBox
  | HideSendBox
  | ShowDeleteMessageModal of Matrix.matrix_event
  | HideDeleteMessageModal
  | ShowComingSoonModal
  | HideComingSoonModal
  | SavePostTitle of string
  | EditorMsg of Editor.msg
[@@deriving accessors]

type status = Loading | Loaded

let msg_to_string = function
  | GoTo _ ->
      "GoTo"
  | SetCurrent _ ->
      "SetCurrent"
  | LoadEvents ->
      "LoadEvents"
  | GotEvent _ ->
      "GotEvent 3"
  | Scrolled _ ->
      "Scrolled"
  | PaginatedBackwards _ ->
      "PaginatedBackwards"
  | PaginatedForwards _ ->
      "PaginatedForwards"
  (* | Focus _ -> *)
  (*     "Focus" *)
  | RedactMessage _ ->
      "RedactMessage"
  | RedactReaction _ ->
      "RedactReaction"
  | SentMessage _ ->
      "SentMessage"
  | RedactedMessage _ ->
      "RedactedMessage"
  | RedactedReaction _ ->
      "RedactedReaction"
  | EventMsg (_event_id, msg) ->
      Event.msg_to_string msg
  | ShowSendBox ->
      "ShowSendBox"
  | HideSendBox ->
      "HideSendBox"
  | ShowDeleteMessageModal _ ->
      "ShowDeleteMessageModal"
  | HideDeleteMessageModal ->
      "HideDeleteMessageModal"
  | ShowComingSoonModal ->
      "ShowComingSoonModal"
  | HideComingSoonModal ->
      "HideComingSoonModal"
  | SavePostTitle _ ->
      "SavePostTitle"
  | EditorMsg _ ->
      "EditorMsg"

type model =
  { new_post_title: string
  ; send_editor: Editor.model
  ; id: string (* ; events: Event.model array *)
  ; timeline_window: Matrix.timeline_window
  ; scrolled_position: Scroll.scroll_position
  ; status: status
  ; current_event: Matrix.matrix_event option
  ; current_event_delete_prompt: Matrix.matrix_event option }

let init ?(events = [||]) id current_event timeline_window =
  let model =
    { new_post_title= ""
    ; send_editor= Editor.init ("sub" ^ id)
    ; id (* ; events *)
    ; timeline_window
    ; scrolled_position= Down
    ; status= (if events = [||] then Loaded else Loaded)
    ; current_event
    ; current_event_delete_prompt= None }
  in
  (model, Tea.Cmd.msg LoadEvents)

let paginate_backwards_cmd timeline_window scroll_height =
  (* Js.log "PAGINATE" ; *)
  timeline_window##paginate "b" 40 true
  (* |> Js.Promise.then_ (fun result -> *)
  (*        let _ = *)
  (*          Scroll.timeout_scroll_down ~offset:(Scroll.current_height ()) () *)
  (*        in *)
  (*        Js.Promise.resolve result ) *)
  |. Tea_promise.result (paginatedBackwards scroll_height)

let scrolled_cmd display direction timeline_window =
  let scroll_height = Scroll.current_height () in
  match (display, direction) with
  | Matrix.Chat, Scroll.Up ->
      paginate_backwards_cmd timeline_window scroll_height
  | Forum, Up ->
      paginate_backwards_cmd timeline_window scroll_height
  | Microblogging, Down ->
      paginate_backwards_cmd timeline_window None
  | Media, Down ->
      paginate_backwards_cmd timeline_window None
  | _ ->
      Tea.Cmd.none

let scroll_down_cmd ?offset () =
  Tea_cmd.call (fun _enqueue ->
      let _ = Scroll.timeout_scroll_down ?offset () in
      () )

let paginated_scroll_cmd offset = function
  | Matrix.Chat ->
      scroll_down_cmd ~offset ()
  | Forum ->
      scroll_down_cmd ~offset ()
  | Microblogging ->
      Tea.Cmd.none
  | Media ->
      Tea.Cmd.none
  | Space ->
      Tea.Cmd.none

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
  | Microblogging ->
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
  | Microblogging ->
      Tea.Cmd.none
  | Media ->
      Tea.Cmd.none
  | Space ->
      Tea.Cmd.none

(* let filter_context model timeline_window events = *)
(*   match model.current_event with *)
(*   | None -> *)
(*       events *)
(*   | Some event -> *)
(*       if *)
(*         Matrix.Client.client##supportsThreads () *)
(*         && Js.Undefined.testAny timeline_window##timelineSet##thread *)
(*       then [|event|] *)
(*       else events *)

let filter_displayable events =
  (* Js.log @@ Belt.Array.map events (fun e -> e##getContent ()); *)
  Belt.Array.keep events (fun event ->
      match
        ( event##isRedaction ()
        , event##isRelation (Js.Undefined.return "m.room.redaction") ()
        , event##isRelation (Js.Undefined.return "m.replace") ()
        , event##getType () )
      with
      | false, false, false, "m.room.message" ->
          true
      | _ ->
          false )

(* let build_event_tree model events = *)
(*   (* Js.log @@ Belt.Array.map events (fun e -> e##getContent ()); *) *)
(*   match model.current_event with *)
(*   | Some event -> *)
(*       Js.log "a" ; *)
(*       Event.build_tree events |> Event.filter_for event *)
(*   | None -> *)
(*       Js.log "b" ; *)
(*       if Matrix.Client.client##supportsThreads () then *)
(*         Event.build_tree_from_thread_roots events *)
(*       else Event.build_tree events *)

(* let init_events events timeline_window model = *)
(*   (* Js.log @@ Belt.Array.map events (fun e -> e##getContent ()); *) *)
(*   events *)
(*   (* |> filter_context model timeline_window *) *)
(*   |> filter_displayable model *)
(*   |> build_event_tree model *)

let redact_cmd event msg =
  let room_id = event##getRoomId () in
  Tea_promise.result
    (Matrix.Client.client##redactEvent room_id (event##getId ()))
    msg

let send_root_message_cmd message room =
  let content =
    match message with
    | Editor.Plain text ->
        Js.Dict.fromList [("msgtype", "m.text"); ("body", text)]
    | Html (text, html) ->
        Js.Dict.fromList
          [ ("msgtype", "m.text")
          ; ("body", text)
          ; ("format", "org.matrix.custom.html")
          ; ("formatted_body", html) ]
  in
  Tea_promise.result
    (Matrix.Client.client##sendMessage room##roomId content)
    sentMessage

let maybe_add_post_title model message_body =
  match (model.new_post_title, message_body) with
  | "", message_body ->
      message_body
  | title, Editor.Plain text ->
      Html
        ( "## " ^ title ^ "\n\n" ^ text
        , "<h2>" ^ title ^ "</h2><p>" ^ text ^ "</p>" )
  | title, Editor.Html (text, html) ->
      Html ("## " ^ title ^ "\n\n" ^ text, "<h2>" ^ title ^ "</h2>" ^ html)

let send_threaded_message_cmd model room message =
  let room_id = room##roomId in
  let thread =
    room##getThread model.id |> Js.Nullable.toOption |. Belt.Option.getExn
  in
  let last_event_id =
    thread##lastReply ()
    |> Js.Nullable.toOption
    |. Belt.Option.map (fun e -> e##getId ())
    |. Belt.Option.getWithDefault model.id
  in
  let relates_to =
    { Matrix_event.rel_type= "m.thread"
    ; event_id= model.id
    ; is_falling_back= true
    ; in_reply_to= {event_id= last_event_id} }
  in
  let msgtype = "m.text" in
  let content =
    match message with
    | Editor.Plain text ->
        Matrix_event.thread_message_content ~relates_to ~msgtype ~body:text ()
    | Html (text, html) ->
        Matrix_event.thread_message_content ~relates_to ~msgtype ~body:text
          ~format:"org.matrix.custom.html" ~formatted_body:html ()
  in
  Tea_promise.result
    (Matrix_event.ThreadMessage.send_message Matrix.Client.client room_id
       content )
    sentMessage

let send_message_cmd model room message_body =
  if model.id = "" then
    let message_body = maybe_add_post_title model message_body in
    send_root_message_cmd message_body room
  else send_threaded_message_cmd model room message_body

let paginate_forward_cmd model size make_request =
  (* Js.log "PAGINATE fw" ; *)
  model.timeline_window##paginate "f" size make_request
  (* |> Js.Promise.then_ (fun result -> *)
  (*        let _ = *)
  (*          Scroll.timeout_scroll_down ~offset:(Scroll.current_height ()) () *)
  (*        in *)
  (*        Js.Promise.resolve result ) *)
  |. Tea_promise.result paginatedForwards

let update room display model = function
  | GoTo _ ->
      (model, Tea.Cmd.none)
  | SetCurrent current_event ->
      ({model with current_event}, Tea.Cmd.none)
  (* | SetCurrent None -> *)
  (*     ({model with current_event=None}, Tea.Cmd.none) *)
  (* | SetCurrent ( Some current_event) -> *)
  (*     Js.log "FOCUS SENT"; *)
  (*     ({model with current_event = Some current_event}, Tea.Cmd.msg (EventMsg (current_event, Event.Focus))) *)
  | GotEvent (_event, to_start_of_timeline, _removed, data, _is_current) ->
      (* Js.log @@ event##getContent () ; *)
      (* Js.log to_start_of_timeline ; *)
      (* Js.log data ; *)
      (* TODO: add scroll *)
      (* , new_event_scroll_cmd model.scrolled_position display ) *)
      if
        (not (Js.Undefined.toOption to_start_of_timeline = Some true))
        && Js.Undefined.toOption data##liveEvent = Some true
      then (model, paginate_forward_cmd model 1 false)
      else (model, Tea.Cmd.none)
  | LoadEvents ->
      (* let events = *)
      (*   init_events *)
      (*     (model.timeline_window##getEvents ()) *)
      (*     model.timeline_window model *)
      (* in *)
      (* Js.log @@ Event.debug_many events ; *)
      (* ({model with events; status= Loaded}, Tea.Cmd.none) *)
      ({model with status= Loaded}, Tea.Cmd.none)
  | Scrolled direction ->
      (* let cmd = scrolled_cmd model.display direction room in *)
      (* let cmd = *)
      (*   match model.current_event with *)
      (*   | None -> *)
      (*       scrolled_cmd model.display direction model.timeline_window *)
      (*   | Some _ -> *)
      (*       Tea.Cmd.none *)
      (* in *)
      let cmd = scrolled_cmd display direction model.timeline_window in
      ({model with scrolled_position= direction}, cmd)
  | PaginatedBackwards (offset, Ok res) ->
      let () = Js.log res in
      (model, paginated_scroll_cmd offset display)
  | PaginatedBackwards (_, Error err) ->
      let () = Js.log err in
      (model, Tea.Cmd.none)
  | PaginatedForwards (Ok res) ->
      let () = Js.log res in
      (model, paginated_scroll_cmd None display)
  | PaginatedForwards (Error err) ->
      let () = Js.log err in
      (model, Tea.Cmd.none)
  (* | Focus (event_id, parent_id) -> *)
  (*     (* let events = Event.focus_list model.events event_id parent_id in *) *)
  (*     (* ({model with events}, Tea.Cmd.none) *) *)
  (*     (model, Tea.Cmd.none) *)
  | RedactMessage event ->
      ( model
      , Tea.Cmd.batch
          [redact_cmd event redactedMessage; Tea.Cmd.msg HideDeleteMessageModal]
      )
  | RedactReaction event ->
      (model, redact_cmd event redactedReaction)
  | SentMessage (Ok _res) ->
      (* let () = Js.log res in *)
      (model, Tea.Cmd.none)
  | SentMessage (Error err) ->
      let () = Js.log err in
      (model, Tea.Cmd.none)
  | RedactedMessage (Ok _res) ->
      (* let () = Js.log res in *)
      (model, Tea.Cmd.none)
  | RedactedMessage (Error err) ->
      let () = Js.log err in
      (* TODO: show an error message *)
      (model, Tea.Cmd.none)
  | RedactedReaction (Ok _res) ->
      (* let () = Js.log res in *)
      (model, Tea.Cmd.none)
  | RedactedReaction (Error err) ->
      let () = Js.log err in
      (* TODO: show an error message *)
      (model, Tea.Cmd.none)
  | EventMsg (_event, _event_msg) ->
      failwith "gated"
  (* let event_cmd = Event.update_event room event event_msg in *)
  (* (model, Tea.Cmd.map (eventMsg event) event_cmd) *)
  (* let event_state = Event.get_state event in *)
  (* let event_new_state, event_cmd = *)
  (*   Event.update event_state event_msg in *)
  (* Event.set_state event event_new_state; *)
  (* (model, Tea.Cmd.map (eventMsg event) event_cmd) *)
  (* let events, cmd = *)
  (*   Event.update_events model.events event event_msg *)
  (* in *)
  (* ({model with events}, Tea.Cmd.map (eventMsg event) cmd) *)
  | ShowSendBox ->
      let send_editor, _cmd = Editor.update model.send_editor Show in
      ({model with send_editor}, Tea.Cmd.none)
  | HideSendBox ->
      let send_editor, _cmd = Editor.update model.send_editor Hide in
      ({model with send_editor}, Tea.Cmd.none)
  | ShowDeleteMessageModal event ->
      let modal = Html.get_element_by_id "delete_message_modal" in
      let () = Html.show_modal_unsafe modal in
      ({model with current_event_delete_prompt= Some event}, Tea.Cmd.none)
  | HideDeleteMessageModal ->
      let modal = Html.get_element_by_id "delete_message_modal" in
      let () = Html.close_modal_unsafe modal in
      ({model with current_event_delete_prompt= None}, Tea.Cmd.none)
  | ShowComingSoonModal ->
      let modal = Html.get_element_by_id "coming_soon_modal" in
      let () = Html.show_modal_unsafe modal in
      (model, Tea.Cmd.none)
  | HideComingSoonModal ->
      let modal = Html.get_element_by_id "coming_soon_modal" in
      let () = Html.close_modal_unsafe modal in
      (model, Tea.Cmd.none)
  | SavePostTitle title ->
      ({model with new_post_title= title}, Tea.Cmd.none)
  | EditorMsg Send -> (
    match Editor.get_content model.send_editor with
    | Plain "" | Html ("", _) ->
        (model, Tea.Cmd.none)
    | message_body ->
        let cmd = send_message_cmd model room message_body in
        let send_editor = Editor.after_send model.send_editor in
        ({model with send_editor; new_post_title= ""}, cmd) )
  | EditorMsg editor_msg ->
      let send_editor, editor_cmd =
        Editor.update model.send_editor editor_msg
      in
      ({model with send_editor}, Tea.Cmd.map editorMsg editor_cmd)
