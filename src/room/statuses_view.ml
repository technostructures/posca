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

let rec message_view event parent left right =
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
  let change_traversal_button =
    match (event.show_children, event.traversal) with
    | All, Breadth ->
        a
          [ class' "cursor-pointer"
          ; onClick @@ eventMsg event.event (ChangeTraversal Depth) ]
          [text "traverse depth-first"]
    | All, Depth ->
        a
          [ class' "cursor-pointer"
          ; onClick @@ eventMsg event.event (ChangeTraversal Breadth) ]
          [text "traverse breadth-first"]
    | _ ->
        div [] []
  in
  (* let children_to_show = *)
  (*   match event.show_children with *)
  (*   | None -> *)
  (*       [||] *)
  (*   | One index -> ( *)
  (*     match Belt.Array.get event.children index with *)
  (*     | Some e -> *)
  (*         [|e|] *)
  (*     | None -> *)
  (*         [||] ) *)
  (*   | All -> *)
  (*       event.children *)
  (* in *)
  (* let comment_part () = *)
  (*   div *)
  (*     [class' "ml-5"] *)
  (*     ( Belt.Array.map children_to_show (fun child -> *)
  (*           (* comment_view child |> Vdom.map (eventMsg child.event) ) *) *)
  (*           message_view child (Some event) ) *)
  (*     |> Belt.List.fromArray ) *)
  (* in *)
  let maybe_sibling_button icon index =
    match Belt.Array.get event.children index with
    | Some e ->
        div
          [class' "flex flex-row items-center w-5"]
          [ a
              [ class' "cursor-pointer"
              ; onClick @@ eventMsg event.event (Event.showChild index) ]
              [Icons.icon icon] ]
    | None ->
        div [class' "w-5"] []
  in
  let replies =
    match event.show_children with
    | None ->
        noNode
    | One index -> (
      match Belt.Array.get event.children index with
      | Some e ->
          div []
            [ message_view e (Some event)
                (maybe_sibling_button "chevron-left" (index - 1))
                (maybe_sibling_button "chevron-right" (index + 1)) ]
      | None ->
          noNode )
    | All ->
        div
          [class' "ml-10"]
          ( Belt.Array.map event.children (fun child ->
                (* comment_view child |> Vdom.map (eventMsg child.event) ) *)
                message_view child (Some event) (div [] []) (div [] []) )
          |> Belt.List.fromArray )
  in
  let is_focused = match event.show_children with All -> true | _ -> false in
  div
    [ classList
        [("block my-20", event.level = 0); ("block my-5", event.level != 0)]
    ; id (matrix_event##getId ()) ]
    [ div
        [class' "flex flex-row items-stretch"]
        [ left
        ; div
            [ classList
                [ ("p-5 grow border border-coastal-fog/50", true)
                ; ("bg-beware-orange", is_focused)
                ; ("mx-5", event.level = 0) ] ]
            [ div
                [class' "font-bold flex-auto mr-2"]
                [text matrix_event##sender##rawDisplayName]
            ; div []
                [ a
                    [ class' "cursor-pointer"
                    ; onClick @@ eventMsg event.event (Event.focus parent) ]
                    [text @@ message_body matrix_event] ]
            ; time
                [class' "font-light mr-2"; Vdom.prop "datetime" iso_date]
                [text (T.chat_message_date {date})]
            ; replies_count
            ; reply_box
            ; change_traversal_button ]
        ; right ]
    ; replies ]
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
  let open Tea.Html in
  let message_list =
    model.events
    |. Belt.Array.map (fun event ->
           (* message_view event |> Vdom.map (eventMsg event.Event.event) ) *)
           message_view event None (div [] []) (div [] []) )
    |> Belt.List.fromArray
  in
  [ div ~unique:room##roomId
      [ id "message-list"
      ; class' "pl-4 grow overflow-y-scroll"
      ; Scroll.on_scroll_up scrolled ]
      [div [class' " max-w-screen-md mx-auto"] message_list]
  ; div ~unique:room##roomId
      [id "input-area"; class' "shrink-0"]
      (* [input_area model room##roomId] ] *)
      [] ]
