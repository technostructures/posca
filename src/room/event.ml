type model =
  { event: Matrix.matrix_event
  ; children: model array
  ; show_children: bool
  ; show_reply_box: bool
  ; new_reply: string }

type msg =
  | ShowChildren
  | HideChildren
  | ShowReplyBox
  | HideReplyBox
  | SaveReply of string
  | SendReply
[@@bs.deriving {accessors}]

let update event = function
  | ShowChildren ->
      ({event with show_children= true}, Tea.Cmd.none)
  | HideChildren ->
      ({event with show_children= false}, Tea.Cmd.none)
  | ShowReplyBox ->
      ({event with show_reply_box= true}, Tea.Cmd.none)
  | HideReplyBox ->
      ({event with show_reply_box= false}, Tea.Cmd.none)
  | SaveReply reply ->
      ({event with new_reply= reply}, Tea.Cmd.none)
  | SendReply ->
      (* let cmd = send_message_cmd message room in *)
      ({event with new_reply= ""}, Tea.Cmd.none)

let rec maybe_update_event event matrix_event msg =
  if event.event##getId () = matrix_event##getId () then
    let updated_event, cmd = update event msg in
    (updated_event, cmd)
  else
    let children, cmds =
      Belt.Array.map event.children (fun child ->
          maybe_update_event child matrix_event msg )
      |> Belt.Array.unzip
    in
    ({event with children}, Tea.Cmd.batch @@ Belt.List.fromArray cmds)

let update_events events matrix_event msg =
  let events, cmds =
    Belt.Array.map events (fun event ->
        maybe_update_event event matrix_event msg )
    |> Belt.Array.unzip
  in
  (events, Tea.Cmd.batch @@ Belt.List.fromArray cmds)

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
  {event; children; show_children= false; show_reply_box= false; new_reply= ""}

let build_tree events =
  let rest, first_level =
    Belt.Array.partition events (fun event ->
        Belt.Option.isSome @@ get_parent event )
  in
  (* Js.log rest ; *)
  (* Js.log first_level ; *)
  Belt.Array.map first_level (fun event -> make_tree event rest)
  |> Belt.Array.reverse

let init room = get_messages room |> build_tree
