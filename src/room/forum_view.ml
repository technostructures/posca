open Room

let new_reply_area event key current_input =
  let open Tea.Html in
  div []
    [ textarea
        [ class'
            "ml-4 mt-4 w-10/12 border bg-cardboard-gray dark:bg-charcoal-gray \
             dark:text-cardboard-gray"
        ; value current_input
        ; Html.on_ctrl_enter @@ eventMsg event Event.sendReply
        ; onInput ~key (fun text -> eventMsg event (Event.saveReply text)) ]
        [text ""]
    ; button
        [ class' "float-right mr-8 mt-4 w-1/12 cursor-pointer border p-4"
        ; type' "submit"
        ; onClick @@ eventMsg event Event.sendReply ]
        [text "Send"] ]

let message_body matrix_event =
  let content = matrix_event##getContent () in
  match Js.Dict.get content "body" with Some body -> body | None -> ""

let rec message_view room event parent left right =
  let open Tea.Html in
  let matrix_event = event.Event.event in
  (* Js.log @@ message_body matrix_event ; *)
  (* Js.log @@ matrix_event##getRelation () ; *)
  (* let message_display = *)
  (*   Printf.sprintf *)
  (*     "<%s> %s" *)
  (*     matrix_event##sender##rawDisplayName *)
  (*     matrix_event##event##content##body *)
  (* in *)
  let is_focused = match event.show_children with All -> true | _ -> false in
  let replies_count_view =
    div
      [class' "m-2 w-[10%] border-l-2 border-dominant-soft-dark pl-2"]
      (* TODO: show count of all thread events as reply count of threads *)
      [text ("Replies: " ^ string_of_int @@ Belt.Array.length event.children)]
  in
  let reply_box =
    if event.show_reply_box then
      div []
        [ a
            [ class' "cursor-pointer"
            ; onClick @@ eventMsg event.event HideReplyBox ]
            [text "Cancel"]
        ; new_reply_area event.event (matrix_event##getId ()) event.new_reply ]
    else
      div []
        [ a
            [ class' "cursor-pointer"
            ; onClick @@ eventMsg event.event ShowReplyBox ]
            [text "Reply"] ]
  in
  let change_traversal_button =
    match (event.show_children, event.traversal) with
    | All, Breadth ->
        a
          [ class' "cursor-pointer"
          ; onClick @@ eventMsg event.event (ChangeTraversal Depth) ]
          [text "Linear mode"]
    | All, Depth ->
        a
          [ class' "cursor-pointer"
          ; onClick @@ eventMsg event.event (ChangeTraversal Breadth) ]
          [text "Default mode"]
    | _ ->
        div [] []
  in
  let maybe_sibling_button icon index =
    match Belt.Array.get event.children index with
    | Some e ->
        div
          [class' "flex w-5 flex-row items-center"]
          [ a
              [ class' "cursor-pointer"
              ; onClick @@ eventMsg event.event (Event.showChild index) ]
              [Icons.icon icon] ]
    | None ->
        div [class' "w-5"] []
  in
  let replies_view =
    match event.show_children with
    | None ->
        noNode
    | One index -> (
      match Belt.Array.get event.children index with
      | Some e ->
          div []
            [ message_view room e (Some event)
                (maybe_sibling_button "chevron-left" (index - 1))
                (maybe_sibling_button "chevron-right" (index + 1)) ]
      | None ->
          noNode )
    | All ->
        div
          [class' "ml-10 mr-5"]
          ( Belt.Array.map event.children (fun child ->
                (* comment_view child |> Vdom.map (eventMsg child.event) ) *)
                message_view room child (Some event) (div [] []) (div [] []) )
          |> Belt.List.fromArray )
  in
  let avatar_view =
    let homeserver_url = Matrix.client##getHomeserverUrl () in
    let img =
      match
        matrix_event##sender##getAvatarUrl homeserver_url 100 100 "scale"
        |> Js.Nullable.toOption
      with
      | Some url ->
          img [class' "h-14 w-14 rounded-full"; src url] []
      | None ->
          noNode
    in
    div [class' "m-auto h-14 w-14"] [img]
  in
  let user_name_view =
    div
      [class' "mr-2 flex-auto font-bold"]
      [text matrix_event##sender##rawDisplayName]
  in
  let message_body_view =
    div
      [class' "message-body my-2 w-[70%] p-2"]
      [ Router.link
          ~props:[class' "cursor-pointer"]
          (* ; onClick @@ eventMsg event.event (Event.focus parent) ] *)
          goTo
          (Room (Id (event.event##getRoomId ()), Some (event.event##getId ())))
          [text @@ message_body matrix_event] ]
  in
  let time_view =
    let date = matrix_event##getDate () in
    let iso_date = Js.Date.toISOString date in
    Router.link goTo
      (Room (Id room##roomId, Some (matrix_event##getId ())))
      [ time
          [class' "mr-2 text-xs font-light"; Vdom.prop "datetime" iso_date]
          [text (T.chat_message_date {date})] ]
  in
  let metadata_view =
    div
      [ class'
          "m-2 flex w-[20%] flex-col border-r-2 border-dominant-soft-dark pr-2 \
           text-center" ]
      [avatar_view; user_name_view; time_view]
  in
  div
    [ classList
        [ ("my-20 block", event.level = 0)
        ; ("border-y-2", (not is_focused) && event.level = 0)
        ; ("my-5 block", event.level != 0) ]
    ; id (matrix_event##getId ()) ]
    [ div
        [class' "mx-5 flex w-full px-5 py-3"]
        [ left
        ; div
            [ classList
                [ (* ("grow border border-coastal-fog/50 p-5", true) *)
                  ("border-2", is_focused)
                ; ("mx-5 flex w-full px-5 py-3", event.level = 0)
                ; ( "mx-5 flex w-full border-b-2 border-b-dominant-soft-dark \
                     px-5 py-3"
                  , event.level != 0 ) ] ]
            [ metadata_view
            ; message_body_view
            ; replies_count_view (* ; reply_box *)
            ; change_traversal_button ]
        ; right ]
    ; replies_view ]

let input_area model room_id =
  let open Tea.Html in
  let new_message_value _model _room_id = model.new_message in
  div []
    [ textarea
        [ class'
            "ml-4 mt-4 w-10/12 border bg-cardboard-gray dark:bg-charcoal-gray \
             dark:text-cardboard-gray"
        ; value (new_message_value model room_id)
        ; Html.on_ctrl_enter_value sendMessage
        ; onInput ~key:room_id saveMessage ]
        [text ""]
    ; button
        [ class' "float-right mr-8 mt-4 w-1/12 border p-4"
        ; type' "submit"
        ; onClick (sendMessage (new_message_value model room_id)) ]
        [text "Send"] ]

let view model room =
  let open Tea.Html in
  let message_list =
    model.events
    |. Belt.Array.map (fun event ->
           (* message_view event |> Vdom.map (eventMsg event.Event.event) ) *)
           message_view room event None (div [] []) (div [] []) )
    |> Belt.List.fromArray
  in
  [ ( if room##maySendMessage () then
        div ~unique:room##roomId
          [id "input-area"; class' "shrink-0"]
          [input_area model room##roomId]
      else noNode )
  ; div ~unique:room##roomId
      [ id "message-list"
      ; class' "grow overflow-y-scroll"
      ; Scroll.on_scroll scrolled ]
      [div [class' ""] message_list] ]
