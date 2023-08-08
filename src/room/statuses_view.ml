open Room

let input_area event key current_input =
  let open Tea.Html in
  div []
    [ textarea
        [ class'
            "w-10/12 ml-4 mt-4 border bg-cardboard-gray dark:bg-charcoal-gray \
             dark:text-cardboard-gray"
        ; value current_input
        ; Html.on_ctrl_enter @@ eventMsg event Event.sendReply
        ; onInput ~key (fun text -> eventMsg event (Event.saveReply text)) ]
        [text ""]
    ; button
        [ class' "border p-4 mt-4 mr-8 float-right w-1/12 cursor-pointer"
        ; type' "submit"
        ; onClick @@ eventMsg event Event.sendReply ]
        [text "Send"] ]

let message_body matrix_event =
  let content = matrix_event##getContent () in
  match Js.Dict.get content "body" with Some body -> body | None -> ""

let rec comment_view event parent =
  let matrix_event = event.Event.event in
  let open Tea.Html in
  let date = matrix_event##getDate () in
  let iso_date = Js.Date.toISOString date in
  let replies_count =
    div []
      [text ("replies: " ^ string_of_int @@ Belt.Array.length event.children)]
  in
  let reply_box =
    if event.show_reply_box then
      div []
        [ a
            [ class' "cursor-pointer"
            ; onClick @@ eventMsg event.event Event.HideReplyBox ]
            [text "cancel"]
        ; input_area event.event (matrix_event##getId ()) event.new_reply ]
    else
      div []
        [ a
            [ class' "cursor-pointer"
            ; onClick @@ eventMsg event.event Event.ShowReplyBox ]
            [text "reply"] ]
  in
  let children_to_show =
    match event.show_children with
    | None ->
        [||]
    | One child ->
        Belt.Array.keep event.children (fun e ->
            e.event##getId () = child##getId () )
    | All Breadth ->
        event.children
    | All Depth -> (
      match Belt.Array.get event.children 0 with Some e -> [|e|] | None -> [||]
      )
  in
  let comment_part () =
    div
      [class' "ml-5"]
      ( Belt.Array.map children_to_show (fun child ->
            (* comment_view child |> Vdom.map (eventMsg child.event) ) *)
            comment_view child (Some event) )
      |> Belt.List.fromArray )
  in
  (* let comment_part () = *)
  (*   match Belt.Array.length event.children with *)
  (*   | n when n > 0 -> *)
  (*       if event.show_children then *)
  (*         div [] *)
  (*           [ a *)
  (*               [onClick @@ eventMsg event.event HideChildren] *)
  (*               [text "hide replies"] *)
  (*           ; div *)
  (*               [class' "ml-5"] *)
  (*               ( Belt.Array.map event.children (fun child -> *)
  (*                     (* comment_view child |> Vdom.map (eventMsg child.event) ) *) *)
  (*                     comment_view child ) *)
  (*               |> Belt.List.fromArray ) ] *)
  (*       else *)
  (*         div [] *)
  (*           [ span [] [text ("there are " ^ string_of_int n ^ " replies / ")] *)
  (*           ; a *)
  (*               [onClick @@ eventMsg event.event ShowChildren] *)
  (*               [text "show replies"] ] *)
  (*   | _ -> *)
  (*       div [] [] *)
  (* in *)
  div
    [class' "message block my-2"; id (matrix_event##getId ())]
    [ div
        [class' "message-sender font-bold flex-auto mr-2"]
        [text matrix_event##sender##rawDisplayName]
    ; div
        [class' "message-body"]
        [ a
            [ class' "cursor-pointer"
            ; onClick @@ eventMsg event.event (Event.focus parent) ]
            [text @@ message_body matrix_event] ]
    ; time
        [class' "message-date font-light mr-2"; Vdom.prop "datetime" iso_date]
        [text (T.chat_message_date {date})]
    ; replies_count
    ; reply_box
    ; comment_part () ]

let message_view event parent =
  let matrix_event = event.Event.event in
  (* Js.log @@ message_body matrix_event ; *)
  (* Js.log @@ matrix_event##getRelation () ; *)
  let open Tea.Html in
  (* let message_display = *)
  (*   Printf.sprintf *)
  (*     "<%s> %s" *)
  (*     matrix_event##sender##rawDisplayName *)
  (*     matrix_event##event##content##body *)
  (* in *)
  let date = matrix_event##getDate () in
  let iso_date = Js.Date.toISOString date in
  let replies_count =
    div []
      [text ("replies: " ^ string_of_int @@ Belt.Array.length event.children)]
  in
  let reply_box =
    if event.show_reply_box then
      div []
        [ a
            [ class' "cursor-pointer"
            ; onClick @@ eventMsg event.event HideReplyBox ]
            [text "cancel"]
        ; input_area event.event (matrix_event##getId ()) event.new_reply ]
    else
      div []
        [ a
            [ class' "cursor-pointer"
            ; onClick @@ eventMsg event.event ShowReplyBox ]
            [text "reply"] ]
  in
  let children_to_show =
    match event.show_children with
    | None ->
        Js.log "none" ; [||]
    | One child ->
        Js.log "one" ;
        Belt.Array.keep event.children (fun e ->
            e.event##getId () = child##getId () )
    | All Breadth ->
        Js.log "breadth" ; event.children
    | All Depth -> (
        Js.log "depth" ;
        match Belt.Array.get event.children 0 with
        | Some e ->
            [|e|]
        | None ->
            [||] )
  in
  let comment_part () =
    div
      [class' "ml-5"]
      ( Belt.Array.map children_to_show (fun child ->
            (* comment_view child |> Vdom.map (eventMsg child.event) ) *)
            comment_view child (Some event) )
      |> Belt.List.fromArray )
  in
  (*   match event.show_children with *)
  (*   | None -> div [] [] *)
  (*   match Belt.Array.length event.children with *)
  (*   | n when n > 0 -> *)
  (*       if event.show_children then *)
  (*         div [] *)
  (*           [ a *)
  (*               [onClick @@ eventMsg event.event HideChildren] *)
  (*               [text "hide replies"] *)
  (*           ; div *)
  (*               [class' "ml-5"] *)
  (*               ( Belt.Array.map event.children (fun child -> *)
  (*                     (* comment_view child |> Vdom.map (eventMsg child.event) ) *) *)
  (*                     comment_view child ) *)
  (*               |> Belt.List.fromArray ) ] *)
  (*       else *)
  (*         div [] *)
  (*           [ span [] [text ("there are " ^ string_of_int n ^ " replies / ")] *)
  (*           ; a *)
  (*               [onClick @@ eventMsg event.event ShowChildren] *)
  (*               [text "show replies"] ] *)
  (*   | _ -> *)
  (*       div [] [] *)
  (* in *)
  div
    [ class'
        "message block max-w-screen-md mx-auto m-5 p-5 border \
         border-coastal-fog/50"
    ; id (matrix_event##getId ()) ]
    [ div
        [class' "message-sender font-bold flex-auto mr-2"]
        [text matrix_event##sender##rawDisplayName]
    ; div
        [class' "message-body"]
        [ a
            [ class' "cursor-pointer"
            ; onClick @@ eventMsg event.event (Event.focus parent) ]
            [text @@ message_body matrix_event] ]
    ; time
        [class' "message-date font-light mr-2"; Vdom.prop "datetime" iso_date]
        [text (T.chat_message_date {date})]
    ; replies_count
    ; reply_box
    ; comment_part () ]
(**)
(* let input_area model room_id = *)
(*   let open Tea.Html in *)
(*   let new_message_value _model _room_id = model.new_message in *)
(*   div [] *)
(*     [ textarea *)
(*         [ class' *)
(* "w-10/12 ml-4 mt-4 border bg-cardboard-gray dark:bg-charcoal-gray \ *)
   (*              dark:text-cardboard-gray" *)
(*         ; value (new_message_value model room_id) *)
(*         ; Html.on_ctrl_enter sendMessage *)
(*         ; onInput ~key:room_id saveMessage ] *)
(*         [text ""] *)
(*     ; button *)
(*         [ class' "border p-4 mt-4 mr-8 float-right w-1/12" *)
(*         ; type' "submit" *)
(*         ; onClick (sendMessage (new_message_value model room_id)) ] *)
(*         [text "Send"] ] *)

let view model room =
  let message_list =
    model.events
    |. Belt.Array.map (fun event ->
           (* message_view event |> Vdom.map (eventMsg event.Event.event) ) *)
           message_view event None )
    |> Belt.List.fromArray
  in
  let open Tea.Html in
  [ div ~unique:room##roomId
      [ id "message-list"
      ; class' "pl-4 grow overflow-y-scroll"
      ; Scroll.on_scroll_up scrolled ]
      message_list
  ; div ~unique:room##roomId
      [id "input-area"; class' "shrink-0"]
      (* [input_area model room##roomId] ] *)
      [] ]
