open Room

let message_body room event =
  let matrix_event = event.Event.event in
  let open Tea.Html in
  let pills_under =
    div
      [class' "flex justify-around md:hidden"]
      [ Common_view.replies_count_view ~invert_colors:true room event
      ; Common_view.likes_count_view ~invert_colors:true room event ]
  in
  let pills_over =
    div
      [ class'
          "md:flex justify-around hidden absolute bottom-2 opacity-0 \
           transition-opacity duration-300 group-hover:opacity-100 w-full" ]
      [ Common_view.replies_count_view room event
      ; Common_view.likes_count_view room event ]
  in
  match Matrix.parse_message matrix_event with
  | Text (Body body) ->
      noNode
  | Text (FormattedBody formatted_body) ->
      noNode
  | Image image_params ->
      let event_id = matrix_event##getId () in
      let img_tag =
        Router.link ~key:event_id goTo
          (Room (Id room##roomId, Some event_id))
          [ Matrix.image_to_html
              ~classes:"max-h-full min-w-full object-cover align-bottom"
              image_params ]
      in
      let from_tag =
        span
          [ class'
              "message-sender absolute right-2 top-2 opacity-0 \
               transition-opacity duration-300 group-hover:opacity-100" ]
          [ text "from "
          ; span [class' "font-bold"] [text matrix_event##sender##rawDisplayName]
          ]
      in
      div
        ~unique:(matrix_event##getId ())
        [class' "grow flex flex-col"]
        [ div
            [ class' "group relative md:m-2 md:h-[30vh] grow"
            ; id (matrix_event##getId ()) ]
            [img_tag; from_tag; pills_over]
        ; pills_under ]

let new_reply_area event key current_input =
  let open Tea.Html in
  div []
    [ textarea
        [ class'
            "mt-4 h-10 w-10/12 rounded-2xl border bg-cardboard-gray \
             dark:bg-dominant-dark dark:text-cardboard-gray"
        ; value current_input
        ; Html.on_ctrl_enter @@ eventMsg event (Event.sendReply true)
        ; onInput ~key (fun text -> eventMsg event (Event.saveReply text)) ]
        [text ""]
    ; button ~key
        [ class'
            "w-1/16 float-right mt-4 h-10 cursor-pointer rounded-2xl border \
             px-4 py-0"
        ; type' "submit"
        ; onClick @@ eventMsg event (Event.sendReply true) ]
        [text "Send"] ]

let rec comment_view model room event parent is_indented left right =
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
    let sender_part =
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
        div [class' "mr-2 h-10 w-10 shrink-0"] [img]
      in
      let user_name_view =
        div
          [class' "mr-2 flex-auto text-xl font-bold"]
          [text matrix_event##sender##rawDisplayName]
      in
      let user_id_view =
        div
          [class' "mr-2 flex-auto text-base italic text-cardboard-gray/50"]
          [text matrix_event##sender##userId]
      in
      let time_view =
        let date = matrix_event##getDate () in
        let iso_date = Js.Date.toISOString date in
        Router.link ~key:event_id goTo
          ~props:[class' "ml-auto"]
          (Room (Id room##roomId, Some event_id))
          [ time
              [ class' "mr-2 text-sm italic text-alternate-gray"
              ; Vdom.prop "datetime" iso_date ]
              [text (T.chat_message_date {date})] ]
      in
      div
        [class' "flex p-2 items-center min-w-[430px]"]
        [avatar_view; div [] [user_name_view; user_id_view]; time_view]
    in
    let message_body_view =
      div []
        [ a ~key:event_id
            [class' "cursor-pointer"; onClick @@ focus event_id parent]
            [Common_view.message_body matrix_event] ]
    in
    let reply_box =
      if event.show_reply_box && room##maySendMessage () then
        new_reply_area event.event event_id event.new_reply
      else noNode
    in
    div
      [ classList
          [ ("grow p-5", true)
          ; ("cut-corners bg-dominant-soft-dark", not is_focused)
          ; ( "cut-corners-borders border-contrast-dark bg-dominant-dark"
            , is_focused )
          ; ("ml-5", (not is_indented) && left = noNode)
          ; ("mr-5", (not is_indented) && right = noNode) ] ]
      (* [class' "min-w-full rounded-2xl bg-dominant-soft-dark"] *)
      [ div
          [class' "flex flex-col grow"]
          [ sender_part
          ; message_body_view
          ; div
              [class' "my-auto flex justify-around"]
              [ Common_view.replies_count_view room event
              ; Common_view.likes_count_view room event ] ]
      ; reply_box ]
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
          noNode
    in
    match event.show_children with
    | None ->
        noNode
    | One index -> (
      match Belt.Array.get event.children index with
      | Some e ->
          div []
            [ comment_view model room e (Some event_id) false
                (maybe_sibling_button "chevron-left" (index - 1))
                (maybe_sibling_button "chevron-right" (index + 1)) ]
      | None ->
          noNode )
    | All ->
        div
          [class' "ml-14 mr-5"]
          ( Belt.Array.map event.children (fun child ->
                (* comment_view child |> Vdom.map (eventMsg child.event) ) *)
                comment_view model room child (Some event_id) true noNode noNode )
          |> Belt.List.fromArray )
  in
  div []
    [ div
        (* ~key:(matrix_event##getId ()) *)
        [ classList
            [ ("mx-auto max-w-screen-md", true)
            ; ("relative my-20 block", event.level = 0)
            ; ( "before:absolute before:bottom-0 before:left-6 before:top-5 \
                 before:border-l-2"
              , event.level = 0 && shows_children
                && Belt.Array.length event.children != 0 )
            ; ( "before:absolute before:left-[25px] before:mt-8 before:h-0 \
                 before:w-0 before:border-y-[8px] before:border-l-[8px] \
                 before:border-y-[transparent] before:border-l-contrast-dark"
              , is_indented )
            ; ("my-5 block", event.level != 0) ]
        ; id event_id ]
        [ div [class' "flex flex-row items-stretch"] [left; message_card; right]
        ; replies_view ] ]

(* let rec comment_view model room event parent is_indented left right = *)
let sticky_buttons model room event =
  let open Tea.Html in
  let shows_children =
    match event.Event.show_children with None -> false | _ -> true
  in
  let collapse_thread_button =
    match model.current_event with
    | None when shows_children && Belt.Array.length event.children != 0 ->
        Components.rpill_button ~icon_only:true
          (eventMsg event.event HideChildren)
          "chevron-left" "Collapse thread"
    | _ ->
        noNode
  in
  let back_to_room_button =
    Components.rpill_button ~icon_only:true
      (goTo (Room (Id room##roomId, None)))
      "arrow-left" "Back to room"
  in
  let collapse_one_button =
    match event.traversal with
    | Breadth
      when shows_children
           && Belt.Array.some event.children (fun e ->
                  match e.show_children with None -> false | _ -> true ) ->
        Components.rpill_button ~icon_only:true
          (eventMsg event.event CollapseOne)
          "chevron-top" "Collapse one level"
    | _ ->
        noNode
  in
  let change_order_button =
    if shows_children && Belt.Array.length event.children != 0 then
      Components.rpill_button ~icon_only:true
        (eventMsg event.event (ChangeTraversal Depth))
        "heart" "Sort by likes (NOT IMPLEMENTED)"
    else noNode
  in
  let change_traversal_button =
    match event.traversal with
    | Breadth when shows_children && Belt.Array.length event.children != 0 ->
        Components.rpill_button (* ~key:("depth-" ^ matrix_event##getId ()) *)
          ~icon_only:true
          (eventMsg event.event (ChangeTraversal Depth))
          "arrow-bottom" "Linear mode"
    (* | Depth when shows_children && Belt.Array.length event.children != 0 -> *)
    (*     Components.rpill_button *)
    (*     (* ~key:("breadth-" ^ matrix_event##getId ()) *) *)
    (*       ~icon_only:true *)
    (*       (eventMsg event.event (ChangeTraversal Breadth)) *)
    (*       "room-menu" "traverse breadth-first" *)
    | _ ->
        noNode
  in
  div
    [ class'
        "sticky left-8 top-0 py-2 flex flex-row z-50 justify-center \
         bg-dominant-dark" ]
    [ collapse_thread_button
    ; back_to_room_button
    ; collapse_one_button
    ; change_order_button
    ; change_traversal_button ]

let thread_view model room current_event =
  let open Tea.Html in
  let root_event = model.events.(0) in
  let matrix_event = root_event.Event.event in
  match Matrix.parse_message matrix_event with
  | Text (Body body) ->
      div []
        [ text
            "Thread is not an image thread, use another display mode to see it."
        ]
  | Text (FormattedBody formatted_body) ->
      div []
        [ text
            "Thread is not an image thread, use another display mode to see it."
        ]
  | Image image_params ->
      let event_id = matrix_event##getId () in
      let img_tag =
        Matrix.image_to_html ~classes:"max-h-full max-w-full" ~width:None
          ~height:None ~resize_method:None image_params
      in
      (* let from_tag = *)
      (*   span *)
      (*     [ class' *)
      (* "message-sender absolute right-2 top-2 opacity-0 \ *)
         (*          transition-opacity duration-300 group-hover:opacity-100" ] *)
      (*     [ text "from " *)
      (*     ; span [class' "font-bold"] [text matrix_event##sender##rawDisplayName] *)
      (*     ] *)
      (* in *)
      let sender_part =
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
          div [class' "mr-2 h-10 w-10 shrink-0"] [img]
        in
        let user_name_view =
          div
            [class' "mr-2 flex-auto text-xl font-bold"]
            [text matrix_event##sender##rawDisplayName]
        in
        let user_id_view =
          div
            [class' "mr-2 flex-auto text-base italic text-cardboard-gray/50"]
            [text matrix_event##sender##userId]
        in
        let time_view =
          let date = matrix_event##getDate () in
          let iso_date = Js.Date.toISOString date in
          Router.link ~key:event_id goTo
            ~props:[class' "ml-auto"]
            (Room (Id room##roomId, Some event_id))
            [ time
                [ class' "mr-2 text-sm italic text-alternate-gray"
                ; Vdom.prop "datetime" iso_date ]
                [text (T.chat_message_date {date})] ]
        in
        div
          [class' "flex p-2 items-center min-w-[430px]"]
          [avatar_view; div [] [user_name_view; user_id_view]; time_view]
      in
      let pills_under =
        div
          [class' "hidden justify-around md:flex"]
          [ Common_view.replies_count_view ~invert_colors:true room root_event
          ; Common_view.likes_count_view ~invert_colors:true room root_event ]
      in
      let comments_part =
        let message_list =
          root_event.children
          |. Belt.Array.map (fun event ->
                 (* comment_view event |> Vdom.map (eventMsg event.Event.event) ) *)
                 comment_view model room event None false noNode noNode )
          |> Belt.List.fromArray
        in
        div [class' ""] message_list
      in
      div
        ~unique:(matrix_event##getId ())
        [class' "grow flex overflow-hidden"]
        [ div
            [ class' "grow flex items-center justify-center"
            ; id (matrix_event##getId ()) ]
            [img_tag]
          (* bg-dominant-soft-dark *)
        ; div
            [class' ""]
            [ div
                [class' "overflow-y-auto max-h-full"]
                [ sender_part
                ; pills_under
                ; sticky_buttons model room root_event
                ; comments_part ] ] ]

let input_area model room_id =
  let open Tea.Html in
  let new_message_value _model _room_id = model.new_message in
  div []
    [ textarea
        [ class'
            "ml-4 mt-4 w-10/12 border bg-cardboard-gray dark:bg-dominant-dark \
             dark:text-cardboard-gray"
        ; value (new_message_value model room_id)
        ; Html.on_ctrl_enter sendMessage
        ; onInput ~key:room_id saveMessage ]
        [text ""]
    ; button
        [ class' "float-right mr-8 mt-4 w-1/12 border p-4"
        ; type' "submit"
        ; onClick sendMessage ]
        [text "Send"] ]

let view model room =
  let open Tea.Html in
  match model.current_event with
  | None ->
      let message_list =
        model.events
        |. Belt.Array.map (message_body room)
        |> Belt.List.fromArray
      in
      [ div
          ~unique:(room##roomId ^ "media")
          [ id "message-grid"
          ; class' "flex flex-wrap overflow-y-scroll"
          ; Scroll.on_scroll scrolled ]
          (message_list @ [div [class' "grow-[10]"] []]) ]
  | Some event ->
      [thread_view model room event]
