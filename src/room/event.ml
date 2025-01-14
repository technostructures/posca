type traversal = Breadth | Depth

(* type order = Time | Likes *)

type children_display =
  | None
  | One of string
  (* | All of traversal * order *)
  | All

type state =
  { level: int
  ; thread: Matrix.matrix_event option
  ; children: Belt.Set.String.t
  ; show_children: children_display
  ; traversal: traversal
  ; reply_editor: Editor.model
  ; new_reply: string }

(* and ev = *)
(*   < posca: state> Js.t *)

let init event_id =
  { children= Belt.Set.String.empty
  ; thread= None
  ; level= 0
  ; show_children= None
  ; traversal= Breadth
  ; reply_editor= Editor.init event_id
  ; new_reply= "" }

type as_thread = bool

type msg =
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
  | Like
  | SaveReply of string
  | SentReply of (< event_id: string > Js.t, string) result
  | EditorMsg of Editor.msg
[@@deriving accessors]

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

(* let await_event update event_id = *)
(*   match Js.Dict.get awaited_events event_id with *)
(*   | None -> *)
(*       Js.Dict.set awaited_events event_id @@ update @@ init event_id *)
(*   | Some state -> *)
(*       Js.Dict.set awaited_events event_id @@ update state *)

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

let like_cmd event =
  (* let matrix_event = event.event in *)
  let room_id = event##getRoomId () in
  let content =
    { Matrix.relates_to=
        {event_id= event##getId (); key= {js|👍️|js}; rel_type= "m.annotation"} }
  in
  Tea_promise.result
    (Matrix.ReactionMessage.send_event Matrix.client room_id "m.reaction"
       content )
    sentReply

let eq e1 e2 = e1##getId () = e2##getId ()

let room_states : state Js.Dict.t = Js.Dict.empty ()

(* external set_state : Matrix.matrix_event -> state -> unit = "posca" [@@mel.set] *)

let set_state event = Js.Dict.set room_states (event##getId ())

(* external get_state_option : Matrix.matrix_event -> state option = "posca" *)
(* [@@mel.get] [@@mel.return nullable] *)

let get_state_option event = Js.Dict.get room_states (event##getId ())

let rec send_reply_cmd message event as_thread =
  let state = get_state event in
  let room_id = event##getRoomId () in
  let thread_id =
    if as_thread then
      match event##getThread () |> Js.Undefined.toOption with
      | Some t ->
          t##id
      | None ->
          Js.Exn.raiseError "Message parent has no thread"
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
  (* in statuses view replies in subthread should still reply to the replied message and not the last in subthread *)
  let relates_to =
    { Matrix.rel_type= "m.thread"
    ; event_id= thread_id
    ; is_falling_back= false (* true if not subthread? *)
    ; in_reply_to= {event_id= parent_id} }
  in
  let msgtype = "m.text" in
  let content =
    match message with
    | Editor.Plain text ->
        Matrix.thread_message_content ~relates_to ~msgtype ~body:text ()
    | Html (text, html) ->
        Matrix.thread_message_content ~relates_to ~msgtype ~body:text
          ~format:"org.matrix.custom.html" ~formatted_body:html ()
  in
  Tea_promise.result
    (Matrix.ThreadMessage.send_message Matrix.client room_id content)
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
        (* Js.Global.setTimeout 100 ~f:(fun () -> add_in_tree room event) |> ignore *)
        await_event (AddChild event) parent_id
    | Some parent ->
        update_state parent (fun state ->
            (* Belt.Array.push state.children event ; *)
            (* Js.log parent ; *)
            (* Js.log state.children ; *)
            (* if not @@ Belt.Array.some state.children (eq event) then *)
            (*   Belt.Array.push state.children event ; *)
            (* state *)
            (* let children = if not @@ Belt.Array.some state.children (eq event) then *)
            (*   Belt.Array.concat state.children [|event|] else state.children in *)
            (*  {state with children} *)
            (* {state with children= Belt.Array.concat state.children [|event|]}  *)
            (* let () = *)
            (*   match *)
            (*     Belt.Array.getIndexBy state.children (( = ) @@ event##getId ()) *)
            (*   with *)
            (*   | Some i -> *)
            (*       (* () *) *)
            (*       Belt.Array.setUnsafe state.children i (event##getId ()) *)
            (*   | None -> *)
            (*       Belt.Array.push state.children (event##getId ()) *)
            (* in *)
            let children =
              Belt.Set.String.add state.children (event##getId ())
            in
            {state with children} ) )

and init_state room event =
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
          Matrix.client##getRoom (event##getRoomId ()) |> Js.Nullable.toOption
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

(* let update (event : Matrix.matrix_event) = function *)
(* let rec update room (event : state) = function *)
and update room event state msg =
  (* Js.log msg ; *)
  match msg with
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
              (* Js.log "Failed to find parent event" ; *)
              (* Tea_time.delay 100.0 Focus *)
              (* let event_id = event##getId () in *)
              await_event (ShowChild event) parent_id ;
              Tea.Cmd.none
          | Some parent ->
              (* update_state parent (fun parent_state -> *)
              (* Js.log parent ; *)
              (*     Js.log parent_state.children ; *)
              (* match *)
              (*   Belt.Set.String.toArray (get_state parent).children *)
              (*   |. Belt.Array.getIndexBy (( = ) @@ event##getId ()) *)
              (* with *)
              (* | None -> *)
              (* Js.log "Found parent event but it does not contain child" ; *)
              (* update_state parent (fun state -> {state with children = Belt.Array.concat state.children [|event|]}); *)
              (* let event_id = event##getId () in *)
              (* await_event (ShowChild event) parent_id; *)
              (* Tea.Cmd.msg Focus *)
              (* Tea_time.delay 100.0 Focus *)
              (* parent_state *)
              (* Tea.Cmd.none *)
              update_event room parent (ShowChild event)
              (* | Some index -> *)
              (*     update_event room parent (ShowChildIndex index)  *) )
        (* {parent_state with show_children= One index} )  ) *)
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
      (* update_state event (fun state -> {state with show_children= All}) ; *)
      (* Tea.Cmd.none *)
      ({state with show_children= All}, Tea.Cmd.none)
  | HideChildren ->
      (* traverse event (fun state -> {state with show_children= None}) ; *)
      (* Tea.Cmd.none *)
      (* TODO: maybe this is needed *)
      (* Belt.Array.forEach state.children (fun child -> *)
      (*     update_event room child HideChildren |> ignore ) ; *)
      ({state with show_children= None}, Tea.Cmd.none)
      (* (hide_children_rec event, Tea.Cmd.none) *)
      (* | ShowChildIndex index -> *)
      (* ({event with show_children= One index}, Tea.Cmd.none) *)
      (* (event, Tea.Cmd.msg (Focus (Belt.Array.get event.children index))) *)
      (* (set_traversal event.traversal event, Tea.Cmd.none) *)
      (* (set_traversal event.traversal event, Tea.Cmd.msg (FocusChild (event.event, index))) *)
      (* update_state event (fun state -> *)
      (*     Belt.Array.forEachWithIndex state.children (fun i e -> *)
      (*         if i = index then set_traversal state.traversal e else () ) ; *)
      (*     {state with show_children= One index} ) ; *)
      (* Tea.Cmd.none *)
      (* let children = *)
      (*   Belt.Array.mapWithIndex event.children (fun i e -> *)
      (*       if i = index then set_traversal event.traversal e else e ) *)
      (* in *)
      (* ({event with children; show_children= One index}, Tea.Cmd.none) *)
      (* Js.log "showChildIndex" ; *)
      (* Js.log @@ event##getContent () ; *)
      (*****************************************************)
      (* get_parent event *)
      (* |. Belt.Option.flatMap (fun parent_id -> *)
      (*        room##findEventById parent_id |> Js.Undefined.toOption ) *)
      (* |. Belt.Option.forEach (fun parent -> *)
      (*        update_event room parent (ShowChild event) |> ignore ) ; *)
      (* Belt.Set.String.toArray state.children *)
      (* |. Belt.Array.forEachWithIndex (fun i child_id -> *)
      (*        if i = index then *)
      (*          room##findEventById child_id *)
      (*          |> Js.Undefined.toOption *)
      (*          |. Belt.Option.forEach (fun child -> *)
      (*                 update_event room child (ChangeTraversal Breadth) *)
      (*                 |> ignore ) ) ; *)
      (* ({state with show_children= One index}, Tea.Cmd.none) *)
  | ShowChild child ->
      get_parent event
      |. Belt.Option.flatMap (fun parent_id ->
             room##findEventById parent_id |> Js.Undefined.toOption )
      |. Belt.Option.forEach (fun parent ->
             update_event room parent (ShowChild event) |> ignore ) ;
      let children = Belt.Set.String.add state.children (child##getId ()) in
      let show_children = One (child##getId ()) in
      ({state with children; show_children}, Tea.Cmd.none)
      (* match *)
      (*   Belt.Set.String.toArray state.children *)
      (*   |. Belt.Array.getIndexBy (( = ) @@ event##getId ()) *)
      (* with *)
      (* | Some index -> *)
      (*     (* TODO: this may be needed *) *)
      (*     (* update_event room event (ChangeTraversal state.traversal) |> ignore; *) *)
      (*     ({state with show_children= One index}, Tea.Cmd.none) *)
      (* | None -> *)
      (*     (* Js.log "no child found" ; *) *)
      (*     (* update_state event (fun state -> {state with children = Belt.Array.concat state.children [|child|]}); *) *)
      (*     (* Js.log (get_state event).children ; *) *)
      (*     ( { state with *)
      (*         children= Belt.Set.String.add state.children (child##getId ()) *)
      (*       ; show_children= One (Belt.Set.String.size state.children) } *)
      (*     , Tea.Cmd.none ) ) *)
  | AddChild child ->
      ( { state with
          children= Belt.Set.String.add state.children (child##getId ()) }
      , Tea.Cmd.none )
  | CollapseOne -> (
      (*   let cmd = *)
      (*   get_parent event *)
      (* |. Belt.Option.map (fun parent_id -> Tea.Cmd.msg @@ *)
      (*           GoTo (Room (Id room##roomId, Some parent_id)) *)
      (*     ) *)
      (*   in *)
      (*     (state, cmd) *)
      (* ) *)
      (* collapse_one event ; Tea.Cmd.none (* (collapse_one event, Tea.Cmd.none) *) *)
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
  | ShowReplyBox ->
      let reply_editor, _cmd = Editor.update state.reply_editor Show in
      ({state with reply_editor}, Tea.Cmd.none)
  | HideReplyBox ->
      let reply_editor, _cmd = Editor.update state.reply_editor Hide in
      ({state with reply_editor}, Tea.Cmd.none)
  | SaveReply reply ->
      ({state with new_reply= reply}, Tea.Cmd.none)
  | SentReply (Ok res) ->
      let () = Js.log res in
      (* Tea.Cmd.none *)
      (state, Tea.Cmd.none)
  | SentReply (Error err) ->
      let () = Js.log err in
      (* Tea.Cmd.none *)
      (state, Tea.Cmd.none)
  | ChangeTraversal Depth ->
      (* let rec set_depth index e = *)
      (*   let show_children = *)
      (*     match e.show_children with One i -> One i | _ -> One 0 *)
      (*   in *)
      (*   { e with *)
      (*     show_children *)
      (*   ; traversal= Depth *)
      (*   ; children= Belt.Array.mapWithIndex e.children set_depth } *)
      (* in *)
      (* (set_depth 0 event, Tea.Cmd.none) *)
      Belt.Set.String.forEach state.children (fun child_id ->
          room##findEventById child_id
          |> Js.Undefined.toOption
          |. Belt.Option.forEach (fun child ->
                 update_event room child (ChangeTraversal Depth) |> ignore ) ) ;
      (* |. Belt.Option.flatMap (fun child_id -> room##findEventById child_id *)
      (* |> Js.Undefined.toOption)  *)
      let show_children =
        Belt.Set.String.toArray state.children
        |. Belt.Array.get 0
        |. Belt.Option.map (fun e -> One e)
        |. Belt.Option.getWithDefault None
      in
      ({state with show_children}, Tea.Cmd.none)
  | ChangeTraversal Breadth ->
      (* Tea.Cmd.none *)
      (state, Tea.Cmd.none)
  | EditorMsg Send -> (
    match Editor.get_content state.reply_editor with
    | Plain "" | Html ("", _) ->
        (state, Tea.Cmd.none)
    | _ as message_body ->
        let cmd = send_reply_cmd message_body event true in
        let reply_editor = Editor.after_send state.reply_editor in
        ({state with reply_editor}, Tea.Cmd.none) )
  | EditorMsg editor_msg ->
      let reply_editor, editor_cmd =
        Editor.update state.reply_editor editor_msg
      in
      ({state with reply_editor}, Tea.Cmd.map editorMsg editor_cmd)

and update_event room (event : Matrix.matrix_event) = function
  | Like ->
      like_cmd event
  | _ as msg ->
      (* update_state event (fun state -> update state msg) *)
      let state = get_state event in
      let new_state, cmd = update room event state msg in
      set_state event new_state ; cmd

(* let rec set_depth room event = *)
(*   update_state event (fun state -> *)
(*       Belt.Set.String.forEach state.children (fun child_id -> *)
(*           room##findEventById child_id *)
(*           |> Js.Undefined.toOption *)
(*           |. Belt.Option.forEach (fun child -> set_depth room child) ) ; *)
(*       {state with show_children= One 0; traversal= Depth} ) *)
(**)
(* let rec set_breadth room level event = *)
(*   update_state event (fun state -> *)
(*       Belt.Set.String.forEach state.children (fun child_id -> *)
(*           room##findEventById child_id *)
(*           |> Js.Undefined.toOption *)
(*           |. Belt.Option.forEach (fun child -> *)
(*                  set_breadth room (level + 1) child ) ) ; *)
(*       { state with *)
(*         show_children= (if level = 0 then All else None) *)
(*       ; traversal= Breadth } ) *)
(**)
(* let set_traversal room = function *)
(*   | Breadth -> *)
(*       set_breadth room 0 *)
(*   | Depth -> *)
(*       set_depth room *)

(* let rec traverse room event f = *)
(* let children = Belt.Array.map event.children (fun e -> map e f) in *)
(* f {event with children} *)
(* update_state event (fun state -> *)
(* Belt.Array.forEach state.children (fun child -> traverse child f) ; *)
(* f state ) *)

(* let traverse_many events f = Belt.Array.forEach events (fun e -> traverse e f) *)

(* let hide_children_rec event = traverse event (fun e -> {e with show_children= None}) *)

(* let rec collapse_one event = *)
(*   update_state event (fun state -> *)
(*       Belt.Array.forEach state.children (fun child -> collapse_one child) ; *)
(*       match state.show_children with *)
(*       | One _ *)
(*         when Belt.Array.some state.children (fun c -> *)
(*                  match (get_state c).show_children with *)
(*                  | All -> *)
(*                      true *)
(*                  | _ -> *)
(*                      false ) -> *)
(*           {state with show_children= All; traversal= Breadth} *)
(*       | All -> *)
(*           {state with show_children= None} *)
(*       | _ -> *)
(*           state ) *)

(* let children = Belt.Array.map event.children collapse_one in *)
(* match event.show_children with *)
(* | One _ *)
(*   when Belt.Array.some event.children (fun c -> *)
(*            match c.show_children with All -> true | _ -> false ) -> *)
(*     {event with children; show_children= All; traversal= Breadth} *)
(* | All -> *)
(*     {event with children; show_children= None} *)
(* | _ -> *)
(*     {event with children} *)

(* let rec maybe_update_event event matrix_event msg = *)
(*   if event.event##getId () = matrix_event##getId () then *)
(*     let updated_event, cmd = update event msg in *)
(*     (updated_event, cmd) *)
(*   else *)
(*     let children, cmds = *)
(*       Belt.Array.map event.children (fun child -> *)
(*           maybe_update_event child matrix_event msg ) *)
(*       |> Belt.Array.unzip *)
(*     in *)
(*     ({event with children}, Tea.Cmd.batch @@ Belt.List.fromArray cmds) *)
(**)
(* let update_events events matrix_event msg = *)
(*   let events, cmds = *)
(*     Belt.Array.map events (fun event -> *)
(*         maybe_update_event event matrix_event msg ) *)
(*     |> Belt.Array.unzip *)
(*   in *)
(*   (events, Tea.Cmd.batch @@ Belt.List.fromArray cmds) *)

(* let rec make_tree event thread level other_events = *)
(*   let thread = match thread with Some t -> Some t | None -> Some event in *)
(*   let children = *)
(*     Belt.Array.keep other_events (fun other -> *)
(*         match get_parent other with *)
(*         | Some parent -> *)
(*             (* Js.log parent ; *) *)
(*             parent = event##getId () *)
(*         | None -> *)
(*             false ) *)
(*     |. Belt.Array.map (fun child -> *)
(*            make_tree child thread (level + 1) other_events ) *)
(*   in *)
(*   { event *)
(*   ; children *)
(*   ; thread *)
(*   ; level *)
(*   ; show_children= None *)
(*   ; traversal= Breadth *)
(*   ; reply_editor= Editor.init @@ event##getId () *)
(*   ; new_reply= "" } *)

(* let build_tree events = *)
(*   let rest, first_level = *)
(*     Belt.Array.partition events (fun event -> *)
(*         get_parent event |> Belt.Option.isSome ) *)
(*   in *)
(*   (* Js.log rest; *) *)
(*   (* Js.log first_level; *) *)
(*   Belt.Array.map first_level (fun event -> make_tree event None 0 rest) *)
(*   |> Belt.Array.reverse *)

(* let build_tree_from_thread_roots roots = *)
(*   (* Js.log rest ; *) *)
(*   (* Js.log first_level ; *) *)
(*   Belt.Array.map roots (fun event -> *)
(*       let descendants = *)
(*         match event##getThread () |> Js.Undefined.toOption with *)
(*         | None -> *)
(*             [||] *)
(*         | Some thread -> *)
(*             ((thread##getUnfilteredTimelineSet ())##getLiveTimeline ())##getEvents *)
(*               () *)
(*       in *)
(*       make_tree event (Some event) 0 descendants ) *)
(*   |> Belt.Array.reverse *)

let sort events =
  let () =
    Belt.SortArray.stableSortInPlaceBy events (fun e1 e2 ->
        (* let e1_time = e1.event##getDate () |> Js.Date.getTime in *)
        (* let e2_time = e2.event##getDate () |> Js.Date.getTime in *)
        (* e1_time < e2_time *)
        (* let e1_time = e1.event##getDate () in *)
        (* let e2_time = e2.event##getDate () in *)
        [%raw {|e2.getDate() - e1.getDate()|}] )
  in
  events

let sort_reverse events =
  let () =
    Belt.SortArray.stableSortInPlaceBy events (fun e1 e2 ->
        (* let e1_time = e1.event##getDate () |> Js.Date.getTime in *)
        (* let e2_time = e2.event##getDate () |> Js.Date.getTime in *)
        (* e1_time < e2_time *)
        (* let e1_time = e1.event##getDate () in *)
        (* let e2_time = e2.event##getDate () in *)
        [%raw {|e1.getDate() - e2.getDate()|}] )
  in
  events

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
      timeline_window##load (Js.Undefined.return event_id) |> ignore ;
      None

(* let add_if_not_present array item = *)
(*   if Js.Array.some ~f:(fun i -> i.event##getId () = item.event##getId ()) array *)
(*   then array *)
(*   else Belt.Array.concat array [|item|] |> sort *)

(* let add_event events event = *)
(*   let new_model = *)
(*     { event *)
(*     ; children= [||] *)
(*     ; thread= None *)
(*     ; level= 0 *)
(*     ; show_children= None *)
(*     ; traversal= Breadth *)
(*     ; reply_editor= Editor.init @@ event##getId () *)
(*     ; new_reply= "" } *)
(*   in *)
(*   let rec add_child current parent_id child level = *)
(*     if current.event##getId () = parent_id then *)
(*       { current with *)
(*         children= *)
(*           add_if_not_present current.children *)
(*             {child with level; thread= current.thread} } *)
(*     else *)
(*       { current with *)
(*         children= *)
(*           Belt.Array.map current.children (fun c -> *)
(*               add_child c parent_id child (level + 1) ) } *)
(*   in *)
(*   match get_parent event with *)
(*   | Some parent_id -> *)
(*       Belt.Array.map events (fun e -> add_child e parent_id new_model 1) *)
(*   | None -> *)
(*       add_if_not_present events {new_model with thread= Some event} *)

(* let init timeline = get_messages timeline |> build_tree *)

(* TODO: use update for that *)
(* let rec focus event event_id parent_id = *)
(*   let current_id = event.event##getId () in *)
(*   if current_id = event_id then *)
(*     let show_children = if event.show_children = All then None else All in *)
(*     { event with *)
(*       show_children *)
(*     ; children= Belt.Array.map event.children hide_children_rec } *)
(*   else *)
(*     let children = *)
(*       Belt.Array.map event.children (fun e -> focus e event_id parent_id) *)
(*     in *)
(*     match *)
(*       Belt.Array.getIndexBy children (fun c -> *)
(*           match c.show_children with All -> true | One _ -> true | _ -> false ) *)
(*     with *)
(*     | Some index -> *)
(*         {event with children; show_children= One index; traversal= Breadth} *)
(*     | None -> *)
(*         {event with children; show_children= None} *)

(* let focus_list events event_id parent_id = *)
(*   (* Belt.Array.map events (fun e -> focus e event_id parent_id) *) *)
(*   events *)

(* let filter_for focused_event events = *)
(*   let rec filter_event focused_event e = *)
(*     (* match filter_event event e.childre *) *)
(*     if e.event = focused_event then *)
(*       let children = *)
(*         Belt.Array.map e.children (fun child -> *)
(*             {child with show_children= None} ) *)
(*       in *)
(*       Some {e with children; show_children= All} *)
(*     else *)
(*       let children = *)
(*         Tablecloth.Array.filter_map e.children ~f:(fun child -> *)
(*             filter_event focused_event child ) *)
(*       in *)
(*       match children with *)
(*       | [||] -> *)
(*           None *)
(*       | [|child|] -> *)
(*           Some {e with children; show_children= One 0} *)
(*       | _ -> *)
(*           None *)
(*   in *)
(*   Tablecloth.Array.filter_map events ~f:(fun e -> filter_event focused_event e) *)

(* let filter_for focused_event events = *)
(*   let rec filter_event focused_event e = *)
(*     if e.event##getId () = focused_event##getId () then *)
(*       let children = *)
(*         Belt.Array.map e.children (fun child -> *)
(*             {child with show_children= None} ) *)
(*       in *)
(*       {e with children; show_children= All} *)
(*     else *)
(*       let children = *)
(*         Js.Array.map e.children ~f:(fun child -> *)
(*             filter_event focused_event child ) *)
(*       in *)
(*       let show_children = *)
(*         match *)
(*           Js.Array.findIndex children ~f:(fun child -> *)
(*               match child.show_children with None -> false | _ -> true ) *)
(*         with *)
(*         | -1 -> *)
(*             None *)
(*         | i -> *)
(*             One i *)
(*       in *)
(*       {e with children; show_children} *)
(*   in *)
(*   Js.Array.map events ~f:(fun e -> filter_event focused_event e) *)

(* let debug event = *)
(*   let debug_content event = *)
(*     match Matrix.parse_message event with *)
(*     | Text (Body body) -> *)
(*         body *)
(*     | Text (FormattedBody formatted_body) -> *)
(*         formatted_body *)
(*     | Image image_params -> *)
(*         "image" *)
(*   in *)
(*   let rec string_of_event e level = *)
(*     [| Js.String.repeat ~count:level "-" *)
(*        ^ (if (get_state e).level = 0 then "" else ">") *)
(*        ^ debug_content e *)
(*        (* ; "\n" *) *)
(*      ; Belt.Array.joinWith (get_state e).children "" (fun ee -> *)
(*            string_of_event ee ((get_state ee).level + 1) ) |] *)
(*     |. Belt.Array.joinWith "\n" Fun.id *)
(*   in *)
(*   string_of_event event 0 *)

(* let debug_many events = Belt.Array.joinWith events "\n" debug *)
