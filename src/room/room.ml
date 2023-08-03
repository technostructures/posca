type display = Chat | Forum | Statuses | Media

type msg =
  | SaveMessage of string
  | ChangeDisplay of string
  | SendMessage of string
  | Scrolled of Scroll.scroll_position
  | SentMessage of (< event_id: string > Js.t, string) Tea.Result.t
  | PaginatedBackwards of (bool, string) Tea.Result.t
  | ChangedDisplay of (bool, string) Tea.Result.t
[@@bs.deriving {accessors}]

type event = {event: Matrix.matrix_event; children: event array}

type model =
  { new_message: string
  ; scrolled_position: Scroll.scroll_position
  ; display: display
  ; events: event array }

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

let init room =
  let events = get_messages room |> build_tree in
  {new_message= ""; scrolled_position= Down; display= Chat; events}

let paginate_backwards_cmd room =
  let live_timeline = room##getLiveTimeline () in
  let opts = [%bs.obj {backwards= true; limit= 20}] in
  Matrix.client##paginateEventTimeline live_timeline opts
  |> Js.Promise.then_ (fun result ->
         let _ =
           Scroll.timeout_scroll_down ~offset:(Scroll.current_height ()) ()
         in
         Js.Promise.resolve result )
  |. Tea_promise.result paginatedBackwards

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

let update room model = function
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
