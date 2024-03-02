open Room

let new_reply_area event key current_input =
  Components.send_box ~additional_classes:"h-24 !bg-dominant-dark" key
    current_input Html.on_ctrl_enter
    (eventMsg event (Event.sendReply true))
    (fun text -> eventMsg event (Event.saveReply text))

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
          ; ("ml-4 md:ml-5", (not is_indented) && left = noNode)
          ; ("mr-4 md:mr-5", (not is_indented) && right = noNode) ] ]
      (* [class' "min-w-full rounded-2xl bg-dominant-soft-dark"] *)
      [ div
          [class' "flex grow flex-col md:flex-row"]
          [ div
              [class' "md:mr-10 grow"]
              [Common_view.message_card_sender room event; message_body_view]
          ; div
              [class' "flex flex-row md:flex-col justify-around"]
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
            [ message_view model room e (Some event_id) false
                (maybe_sibling_button "chevron-left" (index - 1))
                (maybe_sibling_button "chevron-right" (index + 1)) ]
      | None ->
          noNode )
    | All ->
        div
          [class' "ml-10 md:ml-14 mr-5"]
          ( Belt.Array.map event.children (fun child ->
                (* comment_view child |> Vdom.map (eventMsg child.event) ) *)
                message_view model room child (Some event_id) true noNode noNode )
          |> Belt.List.fromArray )
  in
  div []
    [ Common_view.thread_buttons ~additional_classes:"!hidden md:!flex" model
        room event
    ; div
        ~unique:(matrix_event##getId ())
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
        ; Common_view.thread_buttons
            ~additional_classes:
              "md:!hidden !float-none !top-0 justify-center bg-dominant-dark \
               z-50 ml-10 mt-4 -mb-2"
            model room event
        ; replies_view ] ]

let input_area model room =
  let open Tea.Html in
  if room##maySendMessage () then
    Components.send_box ~additional_classes:"h-24" room##roomId
      model.new_message Html.on_ctrl_enter sendMessage saveMessage
  else noNode

let view model room =
  let open Tea.Html in
  let message_list =
    model.events
    |. Belt.Array.map (fun event ->
           (* message_view event |> Vdom.map (eventMsg event.Event.event) ) *)
           message_view model room event None false noNode noNode )
    |> Belt.List.fromArray
  in
  [ input_area model room
  ; div
      ~unique:(room##roomId ^ "statuses")
      [ id "message-list"
      ; class' "grow overflow-y-scroll"
      ; Scroll.on_scroll scrolled ]
      [div [class' ""] message_list] ]
