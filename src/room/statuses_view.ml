open Room

let message_mxc matrix_event =
  let content = matrix_event##getContent () in
  match Js.Dict.get content "mxc" with
  | Some x ->
      x
  | None ->  ""

let message_media matrix_event =
  let open Tea.Html in
  (* let uri = matrix_event##get_http_uri_for_mxc (message_mxc matrix_event) in *)
  let uri = Matrix.client##getHttpUriForMxc (message_mxc matrix_event) in
img [src uri] []



let new_reply_area event key current_input =
  let open Tea.Html in
  div []
    [ textarea
        [ class'
            "w-10/12 h-10 mt-4 border rounded-2xl bg-cardboard-gray \
             dark:bg-dominant-dark dark:text-cardboard-gray"
        ; value current_input
        ; Html.on_ctrl_enter @@ eventMsg event Event.sendReply
        ; onInput ~key (fun text -> eventMsg event (Event.saveReply text)) ]
        [text ""]
    ; button ~key
        [ class'
            "border h-10 py-0 px-4 mt-4 rounded-2xl float-right w-1/16 \
             cursor-pointer"
        ; type' "submit"
        ; onClick @@ eventMsg event Event.sendReply ]
        [text "Send"] ]

let message_body matrix_event =
  let content = matrix_event##getContent () in
  match Js.Dict.get content "body" with Some body -> body | None -> ""

let rec message_view room event parent is_indented left right =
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
  let shows_children =
    match event.show_children with None -> false | _ -> true
  in
  let replies_count_view =
    let key_prefix, msg =
      if event.show_reply_box then ("hide", eventMsg event.event HideReplyBox)
      else ("close", eventMsg event.event ShowReplyBox)
    in
    a
      ~key:(key_prefix ^ matrix_event##getId ())
      [ class' "cursor-pointer rounded-3xl h-fit bg-dominant-dark flex"
      ; onClick msg ]
      [ Icons.icon
          ~class':
            "w-8 h-8 rounded-full border-4 l-0 p-1 border-dominant-soft-dark \
             w8 "
          "reply"
      ; span
          [class' "py-1 pl-2 pr-5"]
          [text (string_of_int @@ Belt.Array.length event.children)] ]
  in
  let reply_box =
    if event.show_reply_box && room##maySendMessage () then
      new_reply_area event.event (matrix_event##getId ()) event.new_reply
    else noNode
  in
  let change_traversal_button =
    match (event.show_children, event.traversal) with
    | All, Breadth ->
        a
          ~key:(matrix_event##getId ())
          [ class' "cursor-pointer"
          ; onClick @@ eventMsg event.event (ChangeTraversal Depth) ]
          [text "traverse depth-first"]
    | All, Depth ->
        a
          ~key:(matrix_event##getId ())
          [ class' "cursor-pointer"
          ; onClick @@ eventMsg event.event (ChangeTraversal Breadth) ]
          [text "traverse breadth-first"]
    | _ ->
        div [] []
  in
  let maybe_sibling_button icon index =
    match Belt.Array.get event.children index with
    | Some e ->
        div
          [class' "flex flex-row items-center w-5"]
          [ a
              ~key:(matrix_event##getId ())
              [ class' "cursor-pointer"
              ; onClick @@ eventMsg event.event (Event.showChild index) ]
              [Icons.icon ~class':"h-5 w-5" icon] ]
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
            [ message_view room e (Some event) false
                (maybe_sibling_button "chevron-left" (index - 1))
                (maybe_sibling_button "chevron-right" (index + 1)) ]
      | None ->
          noNode )
    | All ->
        div
          [class' "ml-14 mr-5"]
          ( Belt.Array.map event.children (fun child ->
                (* comment_view child |> Vdom.map (eventMsg child.event) ) *)
                message_view room child (Some event) true (div [] [])
                  (div [] []) )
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
          img
            [ class' "rounded-full w-10 h-10 border-2 border-contrast-dark"
            ; src url ]
            []
      | None ->
          noNode
    in
    div [class' "w-10 h-10 mr-5 shrink-0"] [img]
  in
  let user_name_view =
    div
      [class' "font-bold text-xl flex-auto mr-2"]
      [text matrix_event##sender##rawDisplayName]
  in
  let message_body_view =
    div []
      [ a
          ~key:(matrix_event##getId ())
          [ class' "cursor-pointer"
          ; onClick @@ eventMsg event.event (Event.focus parent) ]
          [text @@ message_body matrix_event] ]
  in
  let time_view =
    let date = matrix_event##getDate () in
    let iso_date = Js.Date.toISOString date in
    Router.link
      ~key:(matrix_event##getId ())
      goTo
      (Room (Id room##roomId, Some (matrix_event##getId ())))
      [ time
          [ class' "mr-2 italic text-base text-alternate-gray"
          ; Vdom.prop "datetime" iso_date ]
          [text (T.chat_message_date {date})] ]
  in
  let message_card =
    div
      [ classList
          [ ("p-5 grow", true)
          ; ("bg-dominant-soft-dark cut-corners", not is_focused)
          ; ( "border-cardboard-gray cut-corners-borders bg-dominant-dark \
               border-contrast-dark"
            , is_focused )
          ; ("mx-5", event.level = 0) ] ]
      (* [class' "bg-dominant-soft-dark rounded-2xl min-w-full"] *)
      [ div
          [class' "grow flex"]
          [ avatar_view
          ; div
              [class' "grow mr-10"]
              [ div
                  [class' "w-full mb-5 flex items-end"]
                  [user_name_view; time_view]
              ;
              message_media matrix_event
              ; 
              message_body_view ]
          ; div [class' "flex flex-col my-auto"] [replies_count_view] ]
      ; reply_box
      ; change_traversal_button ]
  in
  div
    (* ~key:(matrix_event##getId ()) *)
    [ classList
        [ ("block my-20 relative", event.level = 0)
        ; ( "before:border-l-4 before:absolute before:left-6 before:top-5 \
             before:bottom-0"
          , event.level = 0 && shows_children
            && Belt.Array.length event.children != 0 )
        ; ( "before:absolute before:left-[28px] before:mt-5 before:w-0 \
             before:h-0 before:border-y-[10px] before:border-l-[10px] \
             before:border-l-contrast-dark before:border-y-[transparent]"
          , is_indented )
        ; ("block my-5", event.level != 0) ]
    ; id (matrix_event##getId ()) ]
    [ div [class' "flex flex-row items-stretch"] [left; message_card; right]
    ; replies_view ]

let input_area model room_id =
  let open Tea.Html in
  let new_message_value _model _room_id = model.new_message in
  div []
    [ textarea
        [ class'
            "w-10/12 h-10 mt-4 mx-4 border rounded-2xl dark:bg-dominant-dark"
        ; value (new_message_value model room_id)
        ; Html.on_ctrl_enter_value sendMessage
        ; onInput ~key:room_id saveMessage ]
        [text ""]
    ; button
        [ class'
            "border h-10 py-0 px-4 mt-4 rounded-2xl float-right w-1/16 \
             cursor-pointer mr-24"
        ; type' "submit"
        ; onClick (sendMessage (new_message_value model room_id)) ]
        [text "Send"] ]

let view model room =
  let open Tea.Html in
  let message_list =
    model.events
    |. Belt.Array.map (fun event ->
           (* message_view event |> Vdom.map (eventMsg event.Event.event) ) *)
           message_view room event None false (div [] []) (div [] []) )
    |> Belt.List.fromArray
  in
  [ ( if room##maySendMessage () then
        div ~unique:room##roomId
          [id "input-area"; class' "shrink-0"]
          [input_area model room##roomId]
      else noNode )
  ; div ~unique:room##roomId
      [ id "message-list"
      ; class' "pl-4 grow overflow-y-scroll"
      ; Scroll.on_scroll scrolled ]
      [div [class' "max-w-screen-md mx-auto relative"] message_list] ]
