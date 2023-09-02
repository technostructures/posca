open Room

let new_reply_area event key current_input =
  let open Tea.Html in
  div []
    [ textarea
        [ class'
            "mt-4 h-10 w-10/12 rounded-2xl border bg-dominant-soft-light \
             dark:bg-dominant-dark dark:text-dominant-soft-light"
        ; value current_input
        ; Html.on_ctrl_enter @@ eventMsg event Event.sendReply
        ; onInput ~key (fun text -> eventMsg event (Event.saveReply text)) ]
        [text ""]
    ; button ~key
        [ class'
            "w-1/16 float-right mt-4 h-10 cursor-pointer rounded-2xl border \
             px-4 py-0"
        ; type' "submit"
        ; onClick @@ eventMsg event Event.sendReply ]
        [text "Send"] ]

let message_body matrix_event =
  let content = matrix_event##getContent () in
  match Js.Dict.get content "body" with Some body -> body | None -> ""

let rec message_view model room event parent is_indented left right =
  let open Tea.Html in
  let matrix_event = event.Event.event in
  let event_id = matrix_event##getId () in
  (* Js.log @@ Matrix.likes room event_id ; *)
  (* let () = Js.log matrix_event in *)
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
  let message_card =
    let avatar_view =
      let homeserver_url = Matrix.client##getHomeserverUrl () in
      let img =
        match
          matrix_event##sender##getAvatarUrl homeserver_url 100 100 "scale"
          |> Js.Nullable.toOption
        with
        | Some url ->
            img
              [ class' "h-10 w-10 rounded-full border-2 border-contrast-dark"
              ; src url ]
              []
        | None ->
            noNode
      in
      div [class' "mr-5 h-10 w-10 shrink-0"] [img]
    in
    let user_name_view =
      div
        [class' "mr-2 flex-auto text-xl font-bold"]
        [text matrix_event##sender##rawDisplayName]
    in
    let time_view =
      let date = matrix_event##getDate () in
      let iso_date = Js.Date.toISOString date in
      Router.link ~key:event_id goTo
        (Room (Id room##roomId, Some event_id))
        [ time
            [ class' "mr-2 text-base italic text-dominant-soft-dark"
            ; Vdom.prop "datetime" iso_date ]
            [text (T.chat_message_date {date})] ]
    in
    let message_body_view =
      div []
        [ a ~key:event_id
            [class' "cursor-pointer"; onClick @@ focus event_id parent]
            [text @@ message_body matrix_event] ]
    in
    let replies_count_view =
      let content =
        [ Icons.icon
            ~class':
              "l-0 h-8 w-8 rounded-full border-4 border-dominant-soft-light \
               p-1 dark:border-dominant-soft-dark"
            "reply"
        ; span
            [class' "py-1 pl-2 pr-5"]
            [text (string_of_int @@ Belt.Array.length event.children)] ]
      in
      let key_prefix, msg =
        if event.show_reply_box then ("hide", eventMsg event.event HideReplyBox)
        else ("close", eventMsg event.event ShowReplyBox)
      in
      if room##maySendMessage () then
        a ~unique:(key_prefix ^ event_id)
          [ class'
              "flex h-fit cursor-pointer rounded-3xl bg-dominant-light \
               dark:bg-dominant-dark"
          ; onClick msg ]
          content
      else
        div
          [ class'
              "flex h-fit cursor-pointer rounded-3xl bg-dominant-light \
               dark:bg-dominant-dark" ]
          content
    in
    let likes_count_view =
      let personal_like = Matrix.personal_like room event_id in
      let content =
        [ Icons.icon
            ~class':
              "l-0 h-8 w-8 rounded-full border-4 border-dominant-soft-light \
               p-1 dark:border-dominant-soft-dark"
            "heart"
        ; span
            [class' "py-1 pl-2 pr-5"]
            [text (string_of_int @@ Matrix.like_count room event_id)] ]
      in
      let additional_classes =
        match personal_like with
        | Some _ ->
            "border-white border-4"
        | None ->
            ""
      in
      let key_prefix, msg =
        match personal_like with
        | Some reaction ->
            ("unlike", redact reaction)
        | None ->
            ("like", eventMsg event.event Like)
      in
      if room##maySendMessage () then
        a ~unique:(key_prefix ^ event_id)
          [ class'
            @@ "flex h-fit cursor-pointer rounded-3xl bg-dominant-light \
                dark:bg-dominant-dark " ^ additional_classes
          ; onClick msg ]
          content
      else
        div
          [ class'
            @@ "flex h-fit cursor-pointer rounded-3xl bg-dominant-light \
                dark:bg-dominant-dark " ^ additional_classes ]
          content
    in
    let reply_box =
      if event.show_reply_box && room##maySendMessage () then
        new_reply_area event.event event_id event.new_reply
      else noNode
    in
    div
      [ classList
          [ ("grow p-5", true)
          ; ( "cut-corners bg-dominant-soft-light dark:bg-dominant-soft-dark"
            , not is_focused )
          ; ( "cut-corners-borders border-contrast-light \
               border-dominant-soft-light bg-dominant-light \
               dark:border-contrast-dark dark:bg-dominant-dark"
            , is_focused )
          ; ("mx-5", event.level = 0) ] ]
      (* [class' "min-w-full rounded-2xl bg-dominant-soft-dark"] *)
      [ div
          [class' "flex grow"]
          [ avatar_view
          ; div
              [class' "mr-10 grow"]
              [ div
                  [class' "mb-5 flex w-full items-end"]
                  [user_name_view; time_view]
              ; message_body_view ]
          ; div
              [class' "my-auto flex flex-col"]
              [replies_count_view; likes_count_view] ]
      ; reply_box ]
  in
  let sticky_buttons =
    let collapse_thread_button =
      match model.current_event with
      | None when shows_children && Belt.Array.length event.children != 0 ->
          Components.rpill_button ~icon_only:true
            (eventMsg event.event HideChildren)
            "chevron-left" "collapse thread"
      | _ ->
          noNode
    in
    let back_to_room_button =
      match model.current_event with
      | Some _ ->
          Components.rpill_button ~icon_only:true
            (goTo (Room (Id room##roomId, None)))
            "arrow-left" "back to room"
      | None ->
          noNode
    in
    let collapse_one_button =
      match event.traversal with
      | Breadth
        when shows_children
             && Belt.Array.some event.children (fun e ->
                    match e.show_children with None -> false | _ -> true ) ->
          Components.rpill_button ~icon_only:true
            (eventMsg event.event CollapseOne)
            "chevron-top" "collapse one level"
      | _ ->
          noNode
    in
    let change_order_button =
      if shows_children && Belt.Array.length event.children != 0 then
        Components.rpill_button ~icon_only:true
          (eventMsg event.event (ChangeTraversal Depth))
          "heart" "sort by likes (NOT IMPLEMENTED)"
      else noNode
    in
    let change_traversal_button =
      match event.traversal with
      | Breadth when shows_children && Belt.Array.length event.children != 0 ->
          Components.rpill_button (* ~key:("depth-" ^ matrix_event##getId ()) *)
            ~icon_only:true
            (eventMsg event.event (ChangeTraversal Depth))
            "room-menu" "traverse depth-first"
      (* | Depth when shows_children && Belt.Array.length event.children != 0 -> *)
      (*     Components.rpill_button *)
      (*     (* ~key:("breadth-" ^ matrix_event##getId ()) *) *)
      (*       ~icon_only:true *)
      (*       (eventMsg event.event (ChangeTraversal Breadth)) *)
      (*       "room-menu" "traverse breadth-first" *)
      | _ ->
          noNode
    in
    if event.level = 0 then
      div
        [class' "sticky left-8 top-12 float-left flex flex-row"]
        [ collapse_thread_button
        ; back_to_room_button
        ; collapse_one_button
        ; change_order_button
        ; change_traversal_button ]
    else noNode
  in
  let replies_view =
    let maybe_sibling_button icon index =
      match Belt.Array.get event.children index with
      | Some e ->
          div
            [class' "flex w-5 flex-row items-center"]
            [ a ~key:event_id
                [ class' "cursor-pointer"
                ; onClick @@ eventMsg event.event (Event.showChild index) ]
                [Icons.icon ~class':"h-5 w-5" icon] ]
      | None ->
          div [class' "w-5"] []
    in
    match event.show_children with
    | None ->
        noNode
    | One index -> (
      match Belt.Array.get event.children index with
      | Some e ->
          div []
            [ message_view model room e (Some event_id) false
                (maybe_sibling_button "chevron-left" (index - 1))
                (maybe_sibling_button "chevron-right" (index + 1)) ]
      | None ->
          noNode )
    | All ->
        div
          [class' "ml-14 mr-5"]
          ( Belt.Array.map event.children (fun child ->
                (* comment_view child |> Vdom.map (eventMsg child.event) ) *)
                message_view model room child (Some event_id) true (div [] [])
                  (div [] []) )
          |> Belt.List.fromArray )
  in
  div []
    [ sticky_buttons
    ; div
        (* ~key:(matrix_event##getId ()) *)
        [ classList
            [ ("mx-auto max-w-screen-md", true)
            ; ("relative my-20 block", event.level = 0)
            ; ( "before:absolute before:bottom-0 before:left-6 before:top-5 \
                 before:border-l-4"
              , event.level = 0 && shows_children
                && Belt.Array.length event.children != 0 )
            ; ( "before:absolute before:left-[28px] before:mt-5 before:h-0 \
                 before:w-0 before:border-y-[10px] before:border-l-[10px] \
                 before:border-y-[transparent] before:border-l-contrast-dark"
              , is_indented )
            ; ("my-5 block", event.level != 0) ]
        ; id event_id ]
        [ div [class' "flex flex-row items-stretch"] [left; message_card; right]
        ; replies_view ] ]

let input_area model room_id =
  let open Tea.Html in
  let new_message_value _model _room_id = model.new_message in
  div []
    [ textarea
        [ class'
            "mx-4 mt-4 h-10 w-10/12 rounded-2xl border dark:bg-dominant-dark"
        ; value (new_message_value model room_id)
        ; Html.on_ctrl_enter_value sendMessage
        ; onInput ~key:room_id saveMessage ]
        [text ""]
    ; button
        [ class'
            "w-1/16 float-right mr-24 mt-4 h-10 cursor-pointer rounded-2xl \
             border px-4 py-0"
        ; type' "submit"
        ; onClick (sendMessage (new_message_value model room_id)) ]
        [text "Send"] ]

let view model room =
  let open Tea.Html in
  let message_list =
    model.events
    |. Belt.Array.map (fun event ->
           (* message_view event |> Vdom.map (eventMsg event.Event.event) ) *)
           message_view model room event None false (div [] []) (div [] []) )
    |> Belt.List.fromArray
  in
  [ ( if room##maySendMessage () then
        div ~unique:room##roomId
          [id "input-area"; class' "shrink-0"]
          [input_area model room##roomId]
      else noNode )
  ; div ~unique:room##roomId
      [ id "message-list"
      ; class' "grow overflow-y-scroll pl-4"
      ; Scroll.on_scroll scrolled ]
      [div [class' ""] message_list] ]
