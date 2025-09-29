type traversal = Breadth | Depth

(* type order = Time | Likes *)

type children_display =
  | None
  | One of string
  (* | All of traversal * order *)
  | All

type state =
  { children: Belt.Set.String.t
  ; show_children: children_display
  ; traversal: traversal
  ; reply_editor: Editor.model
  ; new_reply: string }

let init event_id =
  { children= Belt.Set.String.empty
  ; show_children= None
  ; traversal= Breadth
  ; reply_editor= Editor.init event_id
  ; new_reply= "" }

type as_thread = bool

type msg =
  | GoTo of Router.route
  (* | ShowChildIndex of int *)
  | ShowChild of Matrix.matrix_event
  | AddChild of Matrix.matrix_event
  | ChangeTraversal of traversal
  | ShowChildren
  | HideChildren
  | CollapseOne
  | ShowReplyBox
  | HideReplyBox
  | Focus
  | Unfocus
  | SaveReply of string
  | SentReply of (< event_id: string > Js.t, string) result
  | Like
  | Upvote
  | Downvote
  | React of string
  | Reacted of (< event_id: string > Js.t, string) result
  | RedactedReaction of (< event_id: string > Js.t, string) result
  | EditorMsg of Editor.msg
[@@deriving accessors]

let msg_to_string = function
  | GoTo _ ->
      "GoTo"
  | ShowChild _event ->
      "ShowChild"
  | AddChild _event ->
      "AddChild"
  | ChangeTraversal _traversal ->
      "ChangeTraversal"
  | ShowChildren ->
      "ShowChildren"
  | HideChildren ->
      "HideChildren"
  | CollapseOne ->
      "CollapseOne"
  | ShowReplyBox ->
      "ShowReplyBox"
  | HideReplyBox ->
      "HideReplyBox"
  | Focus ->
      "Focus"
  | Unfocus ->
      "Unfocus"
  | SaveReply _reply ->
      "SaveReply"
  | SentReply _result ->
      "SentReply"
  | Like ->
      "Like"
  | Upvote ->
      "Upvote"
  | Downvote ->
      "Downvote"
  | React emoji ->
      "React with " ^ emoji
  | Reacted _ ->
      "Reacted"
  | RedactedReaction _ ->
      "RedactedReaction"
  | EditorMsg _msg ->
      "EditorMsg"

let get_parent event : string option =
  match event##getRelation () |> Js.Nullable.toOption with
  | None ->
      None
  | Some
      { Matrix_sdk.Event_relation.in_reply_to
      ; is_falling_back
      ; rel_type
      ; event_id
      ; _ } -> (
    match
      ( Js.Undefined.toOption in_reply_to
      , Js.Undefined.toOption is_falling_back
      , Js.Undefined.toOption rel_type
      , Js.Undefined.toOption event_id )
    with
    | Some {event_id}, Some false, _, _ ->
        Some event_id
    | _, _, Some "m.thread", Some thread_id ->
        Some thread_id
    | _, _, _, _ ->
        None )

let awaited_events : msg list Js.Dict.t = Js.Dict.empty ()

let await_event msg event_id =
  match Js.Dict.get awaited_events event_id with
  | None ->
      Js.Dict.set awaited_events event_id [msg]
  | Some msg_list ->
      Js.Dict.set awaited_events event_id @@ Belt.List.add msg_list msg

let awaited_event_msgs event_id =
  match Js.Dict.get awaited_events event_id with
  | None ->
      []
  | Some msgs ->
      msgs

let react_cmd event emoji =
  (* let matrix_event = event.event in *)
  let room_id = event##getRoomId () in
  let content =
    { Matrix_event.relates_to=
        {event_id= event##getId (); key= emoji; rel_type= "m.annotation"} }
  in
  Tea_promise.result
    (Matrix_event.ReactionMessage.send_event Matrix.Client.client room_id
       "m.reaction" content )
    reacted

let redact_cmd event msg =
  let room_id = event##getRoomId () in
  Tea_promise.result
    (Matrix.Client.client##redactEvent room_id (event##getId ()))
    msg

let eq e1 e2 = e1##getId () = e2##getId ()

let room_states : state Js.Dict.t = Js.Dict.empty ()

let set_state event = Js.Dict.set room_states (event##getId ())

let get_state_option event = Js.Dict.get room_states (event##getId ())

let rec send_reply_cmd message event as_thread =
  let room_id = event##getRoomId () in
  let thread_id =
    if as_thread then
      match event##getThread () |> Js.Undefined.toOption with
      | Some t ->
          t##id
      | None ->
          event##getId ()
    else ""
  in
  let parent_id = event##getId () in
  (* let last_event_id = *)
  (*   match Belt.Array.get (Belt.Array.reverse event.children) 0 with *)
  (*   | Some e -> *)
  (*       e.event##getId () *)
  (*   | None -> *)
  (*       parent_id *)
  (* in *)
  (* in microblogging view replies in subthread should still reply to the replied message and not the last in subthread *)
  let relates_to =
    { Matrix_event.rel_type= "m.thread"
    ; event_id= thread_id
    ; is_falling_back= false (* true if not subthread? *)
    ; in_reply_to= {event_id= parent_id} }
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
    sentReply

and add_in_tree room event =
  (* Js.log "ADDING IN TREE" ; *)
  (* Js.log @@ event##getContent () ; *)
  match get_parent event with
  | None ->
      (* Js.log "event has no parent" ; *)
      ()
  | Some parent_id -> (
    match room##findEventById parent_id |> Js.Undefined.toOption with
    | None ->
        (* Js.log "Failed to find parent event" ; *)
        (* Js.log parent_id ; *)
        await_event (AddChild event) parent_id
    | Some parent ->
        update_state parent (fun state ->
            let children =
              Belt.Set.String.add state.children (event##getId ())
            in
            {state with children} ) )

and init_state room event =
  (* Js.log ("init " ^ event##getId ()) ; *)
  add_in_tree room event ;
  Belt.List.reduce
    (awaited_event_msgs @@ event##getId ())
    (init @@ event##getId ())
    (fun state msg ->
      let s, _ = update room event state msg in
      s )

and get_state event =
  match get_state_option event with
  | Some state ->
      state
  | None ->
      let state =
        match
          Matrix.Client.client##getRoom (event##getRoomId ())
          |> Js.Nullable.toOption
        with
        | None ->
            Js.log "not found room for event state creation" ;
            init @@ event##getId ()
        | Some room ->
            init_state room event
      in
      set_state event state ; state

and get_state_with_room room event =
  match get_state_option event with
  | Some state ->
      state
  | None ->
      let state = init_state room event in
      set_state event state ; state

and update_state event fn =
  let state = get_state event in
  set_state event @@ fn state

and update room event state msg =
  (* Js.log msg ; *)
  match msg with
  | GoTo _ ->
      Js.log "this should be gated" ;
      (state, Tea.Cmd.none)
  | Focus ->
      (* Js.log "FOCUS GOT" ; *)
      (* Js.log @@ event##getContent () ; *)
      let cmd =
        match get_parent event with
        | None ->
            Tea.Cmd.none
        | Some parent_id -> (
          match room##findEventById parent_id |> Js.Undefined.toOption with
          | None ->
              await_event (ShowChild event) parent_id ;
              Tea.Cmd.none
          | Some parent ->
              update_event room parent (ShowChild event) )
      in
      Belt.Set.String.forEach state.children (fun child_id ->
          room##findEventById child_id
          |> Js.Undefined.toOption
          |. Belt.Option.forEach (fun child ->
                 update_event room child HideChildren |> ignore ) ) ;
      ({state with show_children= All}, cmd)
  | Unfocus ->
      let show_children =
        if state.show_children = All then None else state.show_children
      in
      ({state with show_children}, Tea.Cmd.none)
  | ShowChildren ->
      ({state with show_children= All}, Tea.Cmd.none)
  | HideChildren ->
      ({state with show_children= None}, Tea.Cmd.none)
  | ShowChild child ->
      get_parent event
      |. Belt.Option.flatMap (fun parent_id ->
             room##findEventById parent_id |> Js.Undefined.toOption )
      |. Belt.Option.forEach (fun parent ->
             update_event room parent (ShowChild event) |> ignore ) ;
      let children = Belt.Set.String.add state.children (child##getId ()) in
      let show_children = One (child##getId ()) in
      ({state with children; show_children}, Tea.Cmd.none)
  | AddChild child ->
      ( { state with
          children= Belt.Set.String.add state.children (child##getId ()) }
      , Tea.Cmd.none )
  | CollapseOne -> (
      Belt.Set.String.forEach state.children (fun child_id ->
          room##findEventById child_id
          |> Js.Undefined.toOption
          |. Belt.Option.forEach (fun child ->
                 update_event room child CollapseOne |> ignore ) ) ;
      match state.show_children with
      | One _
        when Belt.Set.String.some state.children (fun child_id ->
                 room##findEventById child_id
                 |> Js.Undefined.toOption
                 |. Belt.Option.map (fun child ->
                        match (get_state child).show_children with
                        | All ->
                            true
                        | _ ->
                            false )
                 |. Belt.Option.getWithDefault false ) ->
          ({state with show_children= All; traversal= Breadth}, Tea.Cmd.none)
      | All ->
          ({state with show_children= None}, Tea.Cmd.none)
      | _ ->
          (state, Tea.Cmd.none) )
  | Like ->
      failwith "gated"
  | Upvote ->
      failwith "gated"
  | Downvote ->
      failwith "gated"
  | React _ ->
      failwith "gated"
  | ShowReplyBox ->
      let reply_editor, _cmd = Editor.update state.reply_editor Show in
      ({state with reply_editor}, Tea.Cmd.none)
  | HideReplyBox ->
      let reply_editor, _cmd = Editor.update state.reply_editor Hide in
      ({state with reply_editor}, Tea.Cmd.none)
  | SaveReply new_reply ->
      ({state with new_reply}, Tea.Cmd.none)
  | SentReply (Ok res) ->
      (* Js.log "sent reply" ; *)
      (* Js.log res ; *)
      (* let cmd = *)
      (*   room##findEventById res##event_id *)
      (*   |> Js.Undefined.toOption *)
      (*   |. Belt.Option.mapWithDefault Tea.Cmd.none (fun event -> *)
      (*          if event##getType () = "m.room.message" then *)
      (*            Tea.Cmd.msg (GoTo (Room (Id room##roomId, Some res##event_id))) *)
      (*          else Tea.Cmd.none ) *)
      (* in *)
      let cmd =
        if Matrix.room_type room != Chat then
          Tea.Cmd.msg (GoTo (Room (Id room##roomId, Some res##event_id)))
        else Tea.Cmd.NoCmd
      in
      (state, cmd)
  | SentReply (Error err) ->
      let () = Js.log err in
      (* TODO: show an error message *)
      (state, Tea.Cmd.none)
  | Reacted (Ok _res) ->
      (state, Tea.Cmd.none)
  | Reacted (Error err) ->
      let () = Js.log err in
      (* TODO: show an error message *)
      (state, Tea.Cmd.none)
  | RedactedReaction (Ok _res) ->
      (* let () = Js.log res in *)
      (state, Tea.Cmd.none)
  | RedactedReaction (Error err) ->
      let () = Js.log err in
      (* TODO: show an error message *)
      (state, Tea.Cmd.none)
  | ChangeTraversal Depth ->
      Belt.Set.String.forEach state.children (fun child_id ->
          room##findEventById child_id
          |> Js.Undefined.toOption
          |. Belt.Option.forEach (fun child ->
                 update_event room child (ChangeTraversal Depth) |> ignore ) ) ;
      let show_children =
        Belt.Set.String.toArray state.children
        |. Belt.Array.get 0
        |. Belt.Option.map (fun e -> One e)
        |. Belt.Option.getWithDefault None
      in
      ({state with show_children}, Tea.Cmd.none)
  | ChangeTraversal Breadth ->
      (state, Tea.Cmd.none)
  | EditorMsg Send -> (
    match Editor.get_content state.reply_editor with
    | Plain "" | Html ("", _) ->
        (state, Tea.Cmd.none)
    | message_body ->
        let cmd = send_reply_cmd message_body event true in
        let reply_editor = Editor.after_send state.reply_editor in
        ({state with reply_editor}, cmd) )
  | EditorMsg editor_msg ->
      let reply_editor, editor_cmd =
        Editor.update state.reply_editor editor_msg
      in
      ({state with reply_editor}, Tea.Cmd.map editorMsg editor_cmd)

and update_event room (event : Matrix.matrix_event) = function
  | Like ->
      react_cmd event Matrix.like_emoji
  | Upvote ->
      let react_cmd = react_cmd event Matrix.upvote_emoji in
      let redact_opposite =
        match Matrix.personal_downvote room (event##getId ()) with
        | Some reaction ->
            redact_cmd reaction redactedReaction
        | None ->
            Tea.Cmd.none
      in
      Tea.Cmd.batch [react_cmd; redact_opposite]
  | Downvote ->
      let react_cmd = react_cmd event Matrix.downvote_emoji in
      let redact_opposite =
        match Matrix.personal_upvote room (event##getId ()) with
        | Some reaction ->
            redact_cmd reaction redactedReaction
        | None ->
            Tea.Cmd.none
      in
      Tea.Cmd.batch [react_cmd; redact_opposite]
  | React emoji ->
      react_cmd event emoji
  | _ as msg ->
      (* update_state event (fun state -> update state msg) *)
      let state = get_state event in
      let new_state, cmd = update room event state msg in
      set_state event new_state ; cmd

(* sort events:
  - is there performance consideration to have here?
    if not maybe don't sort in place and make it [events -> events]
  - do we really need [sort_reverse] or can we just keep all events [sort]ed
    and be abble to get a reversed view of it.
  - if there is issues with events order, add something about it in the type *)
let sort events =
  Belt.SortArray.stableSortInPlaceBy events (fun _e1 _e2 ->
      (* let e1_time = e1.event##getDate () |> Js.Date.getTime in *)
      (* let e2_time = e2.event##getDate () |> Js.Date.getTime in *)
      (* e1_time < e2_time *)
      (* let e1_time = e1.event##getDate () in *)
      (* let e2_time = e2.event##getDate () in *)
      [%raw {|_e2.getDate() - _e1.getDate()|}] )

let sort_reverse events =
  Belt.SortArray.stableSortInPlaceBy events (fun _e1 _e2 ->
      [%raw {|_e1.getDate() - _e2.getDate()|}] )

let get_siblings events child_id =
  Belt.Array.getIndexBy events (fun e -> e##getId () = child_id)
  |. Belt.Option.map (fun child_index ->
         ( Belt.Array.get events (child_index - 1)
         , Belt.Array.get events (child_index + 1) ) )
  |. Belt.Option.getWithDefault (None, None)

(* sometimes we have knowledge of a event that eventually disappears *)
(* this is a dirty hack for that case until we know how to fix it *)
let find_or_fetch_event room timeline_window event_id =
  match room##findEventById event_id |> Js.Undefined.toOption with
  | Some child ->
      Some child
  | None ->
      Js.log "! doing weird hack for disappearing event" ;
      (* Js.log event_id ; *)
      Matrix.Client.client##getEventTimeline
        (room##getUnfilteredTimelineSet ())
        event_id
      |> Js.Promise.then_ (fun maybe_timeline ->
             match Js.Undefined.toOption maybe_timeline with
             | Some _timeline ->
                 Js.Promise.resolve maybe_timeline
             | None ->
                 Matrix.Client.client##getEventTimeline
                   timeline_window##timelineSet
                   event_id )
      |> ignore ;
      None

let get_children_sorted ?(reverse = false) state room timeline_window =
  let events =
    Belt.Set.String.toArray state.children
    |. Belt.Array.keepMap (find_or_fetch_event room timeline_window)
  in
  (match reverse with false -> sort events | true -> sort_reverse events) ;
  events
