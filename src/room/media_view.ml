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
                 Common_view.tree_of_cards ~large:false model room event None
                   false noNode noNode )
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
                [class' "overflow-y-auto max-h-full md:w-[500px]"]
                [ Common_view.message_card_sender room root_event
                ; pills_under
                ; Common_view.thread_buttons
                    ~additional_classes:
                      "!float-none !top-0 !left-8 justify-center \
                       bg-dominant-dark z-50 py-2"
                    model room root_event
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
