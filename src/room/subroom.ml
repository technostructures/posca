type msg =
  | GoTo of Router.route
  | SetCurrent of Matrix.matrix_event option
  | LoadEvents
  | GotEvent of Matrix.matrix_event * bool
  | Scrolled of Scroll.scroll_position
  | PaginatedBackwards of int option * (bool, string) result
  | Focus of Matrix.event_id * Matrix.event_id option
  | Redact of Matrix.matrix_event
  | SentMessage of (< event_id: string > Js.t, string) result
  | EventMsg of Matrix.matrix_event * Event.msg
  | ShowSendBox
  | HideSendBox
  | SavePostTitle of string
  | EditorMsg of Editor.msg
  | ShowUploadModal
  | CloseUploadModal
  | UploadFile
  | FileUploaded of (unit, string) result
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
  | Focus _ ->
      "Focus"
  | Redact _ ->
      "Redact"
  | SentMessage _ ->
      "SentMessage"
  | EventMsg _ ->
      "EventMsg"
  | ShowSendBox ->
      "ShowSendBox"
  | HideSendBox ->
      "HideSendBox"
  | SavePostTitle _ ->
      "SavePostTitle"
  | EditorMsg _ ->
      "EditorMsg"
  | ShowUploadModal ->
      "ShowUploadModal"
  | CloseUploadModal ->
      "CloseUploadModal"
  | UploadFile ->
      "UploadFile"
  | FileUploaded _ ->
      "FileUploaded"

type model =
  { new_post_title: string
  ; send_editor: Editor.model
  ; id: string
  ; events: Event.model array
  ; timeline_window: Matrix.timeline_window
  ; scrolled_position: Scroll.scroll_position
  ; status: status
  ; current_event: Matrix.matrix_event option }

let init ?(events = [||]) id current_event timeline_window =
  let model =
    { new_post_title= ""
    ; send_editor= Editor.init ("sub" ^ id)
    ; id
    ; events
    ; timeline_window
    ; scrolled_position= Down
    ; status= (if events = [||] then Loaded else Loaded)
    ; current_event }
  in
  (model, Tea.Cmd.msg LoadEvents)

let paginate_backwards_cmd timeline_window scroll_height =
  Js.log "PAGINATE" ;
  timeline_window##paginate "b" 40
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
  | Statuses, Down ->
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
  | Statuses ->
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

let filter_context model timeline_window events =
  match model.current_event with
  | None ->
      events
  | Some event ->
      if
        Matrix.client##supportsThreads ()
        && Js.Undefined.testAny timeline_window##timelineSet##thread
      then [|event|]
      else events

let filter_displayable model events =
  (* Js.log @@ Belt.Array.map events (fun e -> e##getContent ()); *)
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
  (* Js.log @@ Belt.Array.map events (fun e -> e##getContent ()); *)
  match model.current_event with
  | Some event ->
      Js.log "a" ;
      Event.build_tree events |> Event.filter_for event
  | None ->
      Js.log "b" ;
      if Matrix.client##supportsThreads () then
        Event.build_tree_from_thread_roots events
      else Event.build_tree events

let init_events events timeline_window model =
  (* Js.log @@ Belt.Array.map events (fun e -> e##getContent ()); *)
  events
  (* |> filter_context model timeline_window *)
  |> filter_displayable model
  |> build_event_tree model

let redact_cmd matrix_event =
  let room_id = matrix_event##getRoomId () in
  Tea_promise.result
    (Matrix.client##redactEvent room_id (matrix_event##getId ()))
    sentMessage

let send_message_cmd message room =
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
    (Matrix.client##sendMessage room##roomId content)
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

(* let upload_and_send_image client room_id file =
  let open Js.Promise in
  client##uploadContent file (Js.Dict.empty ())
  |> then_ (fun response ->
      let content = Js.Dict.empty () in
      let () = Js.Dict.set content "msgtype" "m.image" in
      let () = Js.Dict.set content "url" response##content_uri in
      let () = Js.Dict.set content "body" (File.name file) in
      client##sendMessage room_id content)

let handle_file_upload client room file =
  upload_and_send_image client room##roomId file
  |> Js.Promise.then_ (fun _ -> Js.Promise.resolve ()) *)

let update room display model = function
  | GoTo _ ->
      (model, Tea.Cmd.none)
  | SetCurrent current_event ->
      ({model with current_event}, Tea.Cmd.none)
  | GotEvent (matrix_event, is_current) ->
      ( {model with events= Event.add_event model.events matrix_event}
      , new_event_scroll_cmd model.scrolled_position display )
  | LoadEvents ->
      let events =
        init_events
          (model.timeline_window##getEvents ())
          model.timeline_window model
      in
      Js.log @@ Event.debug_many events ;
      ({model with events; status= Loaded}, Tea.Cmd.none)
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
  | Focus (event_id, parent_id) ->
      let events = Event.focus_list model.events event_id parent_id in
      ({model with events}, Tea.Cmd.none)
  | Redact event ->
      (model, redact_cmd event)
  | SentMessage (Ok res) ->
      let () = Js.log res in
      (model, Tea.Cmd.none)
  | SentMessage (Error err) ->
      let () = Js.log err in
      (model, Tea.Cmd.none)
  | EventMsg (matrix_event, event_msg) ->
      let events, cmd =
        Event.update_events model.events matrix_event event_msg
      in
      ({model with events}, Tea.Cmd.map (eventMsg matrix_event) cmd)
  | ShowSendBox ->
      let send_editor, _cmd = Editor.update model.send_editor Show in
      ({model with send_editor}, Tea.Cmd.none)
  | HideSendBox ->
      let send_editor, _cmd = Editor.update model.send_editor Hide in
      ({model with send_editor}, Tea.Cmd.none)
  | SavePostTitle title ->
      ({model with new_post_title= title}, Tea.Cmd.none)
  | EditorMsg Send -> (
    match Editor.get_content model.send_editor with
    | Plain "" | Html ("", _) ->
        (model, Tea.Cmd.none)
    | _ as message_body ->
        let message_body = maybe_add_post_title model message_body in
        let cmd = send_message_cmd message_body room in
        let send_editor = Editor.after_send model.send_editor in
        ({model with send_editor; new_post_title= ""}, Tea.Cmd.none) )
  | EditorMsg editor_msg ->
      let send_editor, editor_cmd =
        Editor.update model.send_editor editor_msg
      in
      ({model with send_editor}, Tea.Cmd.map editorMsg editor_cmd)
  | ShowUploadModal ->
      let modal = Html.get_element_by_id "upload_modal" in
      let () = Html.show_modal_unsafe modal in
      (model, Tea.Cmd.none)
  | CloseUploadModal ->
      let modal = Html.get_element_by_id "upload_modal" in
      (match modal with
      | Some m -> Html.close_modal_unsafe (Some m)
      | None -> ());
      (model, Tea.Cmd.none)
  | UploadFile ->
      (match (Html.get_element_by_id "upload_modal", Html.get_element_by_id "file_input") with
      | Some modal, Some input -> (
          let input = Webapi.File input in
          match Js.Nullable.toOption (input##files##item 0) with
          | Some file ->
              let () = Html.close_modal_unsafe (Some modal) in
              ( model
              , handle_file_upload Matrix.client room file 
                |. Tea_promise.result fileUploaded )
          | None ->
              (model, Tea.Cmd.none))
      | _ ->
          (model, Tea.Cmd.none))
  | FileUploaded result -> (
      match result with
      | Ok () -> (model, Tea.Cmd.msg LoadEvents)
      | Error err ->
          let () = Js.log err in
          (model, Tea.Cmd.none))