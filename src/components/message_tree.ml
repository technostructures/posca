type arrow_direction = Left | Right

let rec message_tree ~(model : Room.model) ~timeline ~room ~event
    ~container_view ?left_sibling ?right_sibling ?(is_indented = false)
    ?(level = 0) ?(reverse = false) () =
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
    match state.show_children with
    | None ->
        []
    | One child_id ->
        (* Js.log "one" ; *)
        let events =
          Event.get_children_sorted ~reverse state room
            timeline.Timeline.timeline_window
        in
        let previous_child, next_child = Event.get_siblings events child_id in
        room##findEventById child_id
        |> Js.Undefined.toOption
        |. Belt.Option.map (fun e ->
               (* Js.log "found selected child" ; *)
               [ message_tree ~model ~timeline ~room ~event:e ~container_view
                   ?left_sibling:previous_child ?right_sibling:next_child
                   ~level:(level + 1) () ] )
        |. Belt.Option.getWithDefault []
    | All ->
        (* Js.log "all" ; *)
        let events =
          Event.get_children_sorted ~reverse state room timeline.timeline_window
        in
        Belt.Array.map events (fun child ->
            (* comment_view child |> Vdom.map (eventMsg child) ) *)
            message_tree ~model ~timeline ~room ~event:child ~container_view
              ~is_indented:true ~level:(level + 1) () )
        |> Belt.List.fromArray
  in
  (* right now we don't need to pass the level
     though maybe it will be useful when we use this function for the
     microblogging and media trees? *)
  container_view ~room ~timeline ~event ~children ~_level:level ~is_indented
    ?left_sibling ?right_sibling ()
