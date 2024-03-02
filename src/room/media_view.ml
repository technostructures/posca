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
      div
        ~unique:(matrix_event##getId ())
        [class' "grow flex overflow-hidden"]
        [ div
            [ class' "grow flex items-center justify-center"
            ; id (matrix_event##getId ()) ]
            [img_tag]
          (* bg-dominant-soft-dark *)
        ; div [class' ""] [sender_part; pills_under] ]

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
