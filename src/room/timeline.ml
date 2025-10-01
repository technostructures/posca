type msg =
  | GoTo of Router.route
  | SetCurrent of Matrix.matrix_event option
  | LoadedTimelineWindow
  | GotEvent of
      Matrix.matrix_event
      * bool Js.Undefined.t (* toStartOfTimeline *)
      * bool (* removed *)
      * Matrix_sdk.Client.room_timeline_data
      * bool
  | Scrolled of Scroll.scroll_type
  | PaginatedBackwards of int option * (bool, string) result
  | PaginatedForwards of (bool, string) result
  (* | Focus of Matrix.event_id * Matrix.event_id option *)
  | RedactReaction of Matrix.matrix_event
  | SentMessage of (< event_id: string > Js.t, string) result
  | RedactedReaction of (< event_id: string > Js.t, string) result
  | EventMsg of Matrix.matrix_event * Event.msg
  | ShowSendBox
  | HideSendBox
  | ReplyBoxUpdate of Matrix.matrix_event
  | SelectForRedaction of Matrix.matrix_event
  | ShowModal of Room_modals.modal
  | CloseModal of Room_modals.modal
  | SavePostTitle of string
  | GoToLive
  | EditorMsg of Editor.msg
  | SetInReplyTo of Matrix.matrix_event option
[@@deriving accessors]

type status = Loading | Loaded

let msg_to_string = function
  | GoTo _ ->
      "GoTo"
  | SetCurrent _ ->
      "SetCurrent"
  | LoadedTimelineWindow ->
      "LoadedTimelineWindow"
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
  | RedactReaction _ ->
      "RedactReaction"
  | SentMessage _ ->
      "SentMessage"
  | RedactedReaction _ ->
      "RedactedReaction"
  | EventMsg (_event_id, msg) ->
      Event.msg_to_string msg
  | ShowSendBox ->
      "ShowSendBox"
  | HideSendBox ->
      "HideSendBox"
  | ShowModal _ ->
      "ShowModal"
  | CloseModal _ ->
      "CloseModal"
  | SavePostTitle _ ->
      "SavePostTitle"
  | GoToLive ->
      "GoToLive"
  | EditorMsg _ ->
      "EditorMsg"
  | SelectForRedaction _ ->
      "SelectForRedaction"
  | ReplyBoxUpdate _ ->
      "ReplyBoxUpdate"
  | SetInReplyTo _ ->
      "SetInReplyTo"

let init_scroll_position display current_event =
  match current_event with
  | Some event ->
      Scroll.Event (event##getId ())
  | None -> (
    match display with
    | Matrix.Chat ->
        Bottom
    | Forum ->
        Top
    | Microblogging ->
        Top
    | Media ->
        Top
    | Space ->
        Top )

let scroll_to_position_to_bottom_cmd ?(ms = 0) position_to_bottom =
  Tea_cmd.call (fun _enqueue ->
      Scroll.scroll_to_position_to_bottom_timeout ~ms position_to_bottom )

let scroll_to_bottom_cmd ?offset:_ ?ms () =
  Tea_cmd.call (fun _enqueue -> Scroll.scroll_to_bottom_timeout ?ms ())

let scroll_to_top_cmd ?offset:_ ?ms () =
  Tea_cmd.call (fun _enqueue -> Scroll.scroll_to_top_timeout ?ms ())

let scroll_to_position_cmd ?ms position =
  Tea_cmd.call (fun _enqueue -> Scroll.scroll_to_position_timeout ?ms position)

let scroll_to_event_cmd ?ms event_id =
  Tea_cmd.call (fun _enqueue -> Scroll.scroll_to_event_timeout ?ms event_id)

let init_scroll_cmd scroll =
  Tea_cmd.call (fun _enqueue -> Scroll.init_scroll scroll)

type paginating = Forwards | Backwards | No

type model =
  { new_post_title: string
  ; send_editor: Editor.model
  ; id: string (* ; events: Event.model array *)
  ; timeline_window: Matrix.timeline_window
  ; scroll: Scroll.scroll_type
  ; status: status
  ; current_event: Matrix.matrix_event option
  ; current_reply_box: string option
  ; paginating: paginating
  ; in_reply_to: Matrix.matrix_event option }

let init ?(events = [||]) display id current_event timeline_window =
  (* Js.log "initing"; *)
  let model =
    { new_post_title= ""
    ; send_editor= Editor.init ("sub" ^ id)
    ; id (* ; events *)
    ; timeline_window
    ; scroll= init_scroll_position display current_event
    ; status= (if events = [||] then Loading else Loaded)
    ; current_event
    ; current_reply_box= None
    ; paginating= No
    ; in_reply_to= None }
  in
  (model, Tea.Cmd.none)

let paginate_backwards_cmd timeline_window scroll_position_to_bottom =
  (* Js.log "PAGINATE bw" ; *)
  timeline_window##paginate "b" 40 true
  |. Tea_promise.result (paginatedBackwards scroll_position_to_bottom)

let paginate_forwards_cmd timeline_window size make_request =
  (* Js.log "PAGINATE fw" ; *)
  timeline_window##paginate "f" size make_request
  |. Tea_promise.result paginatedForwards

let paginate_if_needed model display scroll timeline_window =
  (* Js.log scroll ; *)
  match (display, scroll) with
  | Matrix.Chat, Scroll.Top ->
      let scroll_position_to_bottom =
        Scroll.current_scroll_position_to_bottom ()
      in
      ( {model with paginating= Backwards}
      , paginate_backwards_cmd timeline_window scroll_position_to_bottom )
  | Matrix.Chat, Bottom ->
      ( {model with paginating= Forwards}
      , paginate_forwards_cmd timeline_window 40 true )
  | _, Bottom ->
      ( {model with paginating= Backwards}
      , paginate_backwards_cmd timeline_window None )
  | _ ->
      (model, Tea.Cmd.none)

let paginated_backwards_scroll_cmd = function
  | Some position_to_bottom ->
      scroll_to_position_to_bottom_cmd position_to_bottom
  | None ->
      Tea.Cmd.none

let new_event_scroll_cmd scroll current_event display =
  match (display, current_event, scroll) with
  | Matrix.Chat, _, Scroll.Bottom ->
      scroll_to_bottom_cmd ()
  | Forum, Some _, Scroll.Bottom ->
      scroll_to_bottom_cmd ()
  | _, _, Free (_, position_to_bottom) ->
      scroll_to_position_to_bottom_cmd position_to_bottom
  | _, _, Event event_id ->
      scroll_to_event_cmd event_id
  | _ ->
      Tea.Cmd.none

let scroll_to_live_cmd display current_event =
  match (display, current_event) with
  | Matrix.Chat, _ | Forum, Some _ ->
      scroll_to_bottom_cmd ()
  | _ ->
      scroll_to_top_cmd ()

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
  (* Belt.Array.keep events (fun event -> *)
  (*     match *)
  (*       ( event##isRedaction () *)
  (*       , event##isRelation (Js.Undefined.return "m.room.redaction") () *)
  (*       , event##isRelation (Js.Undefined.return "m.replace") () *)
  (*       , event##getType () ) *)
  (*     with *)
  (*     | false, false, false, "m.room.message" -> *)
  (*         true *)
  (*     | false, false, false, _ when Matrix_event.is_state_event event -> *)
  (*         true *)
  (*     | _ -> *)
  (*         false ) *)
  Belt.Array.keep events (fun event ->
      match Matrix.Event.parse_event event with
      | Message _ when event##isRelation (Js.Undefined.return "m.replace") () ->
          false
      | Message _ ->
          true
      | StateEvent _ ->
          true
      | Redaction ->
          false
      | UnknownEvent ->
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

let send_rich_reply_cmd message_body target_event room =
  let room_id = room##roomId in
  let target_id = target_event##getId () in
  let relates_to = {Matrix_event.in_reply_to= {event_id= target_id}} in
  let msgtype = "m.text" in
  let content =
    match message_body with
    | Editor.Plain text ->
        Matrix_event.rich_reply_message_content ~relates_to ~msgtype ~body:text
          ()
    | Html (text, html) ->
        Matrix_event.rich_reply_message_content ~relates_to ~msgtype ~body:text
          ~format:"org.matrix.custom.html" ~formatted_body:html ()
  in
  Tea_promise.result
    (Matrix_event.RichReplyMessage.send_message Matrix.Client.client room_id
       content )
    sentMessage

let send_message_cmd model room message_body =
  if model.id = "" then
    let message_body = maybe_add_post_title model message_body in
    send_root_message_cmd message_body room
  else send_threaded_message_cmd model room message_body

let update room display model = function
  | GoTo _ ->
      (model, Tea.Cmd.none)
  | SetCurrent current_event ->
      let cmd =
        match current_event with
        | Some event ->
            scroll_to_event_cmd (event##getId ())
        | None ->
            Tea.Cmd.none
      in
      (* Js.log model.scroll ; *)
      ({model with current_event}, cmd)
  (* | SetCurrent None -> *)
  (*     ({model with current_event=None}, Tea.Cmd.none) *)
  (* | SetCurrent ( Some current_event) -> *)
  (*     Js.log "FOCUS SENT"; *)
  (*     ({model with current_event = Some current_event}, Tea.Cmd.msg (EventMsg (current_event, Event.Focus))) *)
  | GotEvent (_event, to_start_of_timeline, _removed, data, _is_current) ->
      (* Js.log @@ event##getContent () ; *)
      (* Js.log to_start_of_timeline ; *)
      (* Js.log data ; *)
      if
        (not (Js.Undefined.toOption to_start_of_timeline = Some true))
        && Js.Undefined.toOption data##liveEvent = Some true
      then
        ( {model with status= Loaded}
        , Tea.Cmd.batch
            [ paginate_forwards_cmd model.timeline_window 1 false
            ; new_event_scroll_cmd model.scroll model.current_event display ] )
      else ({model with status= Loaded}, Tea.Cmd.none)
  | LoadedTimelineWindow ->
      (* let events = *)
      (*   init_events *)
      (*     (model.timeline_window##getEvents ()) *)
      (*     model.timeline_window model *)
      (* in *)
      (* Js.log @@ Event.debug_many events ; *)
      (* ({model with events; status= Loaded}, Tea.Cmd.none) *)
      (* (model, Tea.Cmd.none) *)
      ( {model with status= Loaded}
      , init_scroll_cmd (init_scroll_position display model.current_event) )
  | Scrolled scroll ->
      (* Js.log @@ "scroll in " ^ room##roomId; *)
      paginate_if_needed {model with scroll} display scroll
        model.timeline_window
  | PaginatedBackwards (scroll_position_to_bottom, Ok _res) ->
      (* let () = Js.log res in *)
      ( {model with paginating= No}
      , paginated_backwards_scroll_cmd scroll_position_to_bottom )
  | PaginatedBackwards (_, Error err) ->
      let () = Js.log err in
      ({model with paginating= No}, Tea.Cmd.none)
  | PaginatedForwards (Ok _res) ->
      (* let () = Js.log res in *)
      ({model with paginating= No}, Tea.Cmd.none)
  | PaginatedForwards (Error err) ->
      let () = Js.log err in
      ({model with paginating= No}, Tea.Cmd.none)
  (* | Focus (event_id, parent_id) -> *)
  (*     (* let events = Event.focus_list model.events event_id parent_id in *) *)
  (*     (* ({model with events}, Tea.Cmd.none) *) *)
  (*     (model, Tea.Cmd.none) *)
  | RedactReaction event ->
      (model, redact_cmd event redactedReaction)
  | SentMessage (Ok _res) ->
      (* let () = Js.log res in *)
      (model, Tea.Cmd.none)
  | SentMessage (Error err) ->
      let () = Js.log err in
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
      ({model with send_editor; current_reply_box= None}, Tea.Cmd.none)
  | HideSendBox ->
      let send_editor, _cmd = Editor.update model.send_editor Hide in
      ({model with send_editor}, Tea.Cmd.none)
  | SelectForRedaction _ ->
      failwith "gated"
  | ShowModal _modal ->
      failwith "gated"
  | CloseModal _modal ->
      failwith "gated"
  | SavePostTitle title ->
      ({model with new_post_title= title}, Tea.Cmd.none)
  | EditorMsg Send -> (
    match Editor.get_content model.send_editor with
    | Plain "" | Html ("", _) ->
        (model, Tea.Cmd.none)
    | message_body ->
        let cmd =
          match model.in_reply_to with
          | Some target_event ->
              send_rich_reply_cmd message_body target_event room
          | None ->
              send_message_cmd model room message_body
        in
        let send_editor = Editor.after_send model.send_editor in
        ({model with send_editor; new_post_title= ""; in_reply_to= None}, cmd) )
  | GoToLive ->
      let current_event_id =
        if display = Chat then None
        else Belt.Option.map model.current_event (fun event -> event##getId ())
      in
      ( model
      , Tea.Cmd.batch
          [ Tea.Cmd.msg (GoTo (Room (Id room##roomId, current_event_id)))
          ; scroll_to_live_cmd display model.current_event ] )
  | EditorMsg editor_msg ->
      let send_editor, editor_cmd =
        Editor.update model.send_editor editor_msg
      in
      ({model with send_editor}, Tea.Cmd.map editorMsg editor_cmd)
  | ReplyBoxUpdate event ->
      let event_id = Some (event##getId ()) in
      let send_editor, _cmd = Editor.update model.send_editor Hide in
      Js.log2 "Clicked on reply button" event_id ;
      if event_id <> model.current_reply_box then
        ( {model with current_reply_box= Some (event##getId ()); send_editor}
        , Tea.Cmd.none )
      else ({model with current_reply_box= None; send_editor}, Tea.Cmd.none)
  | SetInReplyTo in_reply_to ->
      ({model with in_reply_to}, Tea.Cmd.none)

let rec message_tree ~model ~timeline ~room ~event ~message ~container_view
    ?left_sibling ?right_sibling ?(is_indented = false) ?(level = 0)
    ?(reverse = false) () =
  (* let event_id = event##getId () in *)
  let state = Event.get_state event in
  (* Js.log @@ Matrix.likes room event_id ; *)
  (* let () = Js.log event in *)
  (* Js.log @@ message_body event ; *)
  (* Js.log @@ event##getRelation () ; *)
  (* let message_display = *)
  (*   Printf.sprintf *)
  (*     "<%s> %s" *)
  (*     event##sender##rawDisplayName *)
  (*     event##event##content##body *)
  (* in *)
  (* let shows_children = *)
  (*   match state.show_children with None -> false | _ -> true *)
  (* in *)
  let children =
    match state.Event.show_children with
    | None ->
        []
    | One child_id ->
        (* Js.log "one" ; *)
        let events =
          Event.get_children_sorted ~reverse state room timeline.timeline_window
        in
        let previous_child, next_child = Event.get_siblings events child_id in
        room##findEventById child_id
        |> Js.Undefined.toOption
        |. Belt.Option.flatMap (fun e ->
               match Matrix.Event.parse_event event with
               | Message m ->
                   Some (e, m)
               | _ ->
                   None )
        |. Belt.Option.map (fun (e, m) ->
               (* Js.log "found selected child" ; *)
               [ message_tree ~model ~timeline ~room ~event:e ~message:m
                   ~container_view ?left_sibling:previous_child
                   ?right_sibling:next_child ~level:(level + 1) () ] )
        |. Belt.Option.getWithDefault []
    | All ->
        (* Js.log "all" ; *)
        let events =
          Event.get_children_sorted ~reverse state room timeline.timeline_window
        in
        events
        |. Belt.Array.keepMap (fun e ->
               match Matrix.Event.parse_event event with
               | Message m ->
                   Some (e, m)
               | _ ->
                   None )
        |. Belt.Array.map (fun (e, m) ->
               (* comment_view child |> Vdom.map (eventMsg child) ) *)
               message_tree ~model ~timeline ~room ~event:e ~message:m
                 ~container_view ~is_indented:true ~level:(level + 1) () )
        |> Belt.List.fromArray
  in
  (* right now we don't need to pass the level
     though maybe it will be useful when we use this function for the
     microblogging and media trees? *)
  container_view ~room ~timeline ~event ~message ~children ~_level:level
    ~is_indented ?left_sibling ?right_sibling ()
