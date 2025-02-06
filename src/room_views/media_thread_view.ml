let thread_view (model : Room.model) room timeline root_event current_event =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  match Matrix.parse_message root_event with
  | Text {body; formatted_body= None} ->
      div []
        [ text
            "Thread is not an image thread, use another display mode to see it."
        ]
  | Text {body; formatted_body= Some formatted_body} ->
      div []
        [ text
            "Thread is not an image thread, use another display mode to see it."
        ]
  | Image image_params ->
      let state = Event.get_state root_event in
      let event_id = root_event##getId () in
      let img_tag =
        Matrix.image_to_html ~classes:"max-h-full max-w-full shadow-lg"
          ~width:None ~height:None ~resize_method:None image_params
      in
      (* let from_tag = *)
      (*   span *)
      (*     [ class' *)
      (* "message-sender \ *) (* absolute right-2 top-2
         opacity-0          transition-opacity duration-300 group-hover:opacity-100" ] *)
      (*     [ text "from " *)
      (*     ; span [class' "font-bold"] [text root_event##sender##rawDisplayName] *)
      (*     ] *)
      (* in *)
      let pills_after =
        div
          [class' "hidden justify-around md:flex"]
          [ Common_view.replies_count_view ~invert_colors:true room root_event
          ; Common_view.likes_count_view ~invert_colors:true room root_event ]
      in
      let comments_part =
        let message_list =
          Belt.Set.String.toArray (Event.get_state root_event).children
          |. Belt.Array.keepMap (fun child_id ->
                 room##findEventById child_id |> Js.Undefined.toOption )
          |> Event.sort
          |. Belt.Array.map (fun event ->
                 (* comment_view event |> Vdom.map (eventMsg event.Event.event) ) *)
                 Common_view.tree_of_cards ~large:false ~timeline ~model ~room
                   ~event
                   ~on_click:(fun room event ->
                     Timeline.eventMsg event Event.focus )
                   () )
          |> Belt.List.fromArray
        in
        div [class' ""] message_list
      in
      let sender_before =
        Common_view.message_card_sender ~additional_classes:"flex p-4 md:hidden"
          room root_event
      in
      let reply_box =
        if room##maySendMessage () && state.reply_editor.state != Closed then
          Common_view.message_card_reply_box root_event state event_id
            state.new_reply
        else noNode
      in
      div
        ~unique:(root_event##getId ())
        [class' "flex grow flex-col overflow-auto md:flex-row"]
        [ sender_before
        ; div
            [ class' "mb-4 flex grow items-center justify-center"
            ; id (root_event##getId ()) ]
            [img_tag]
          (* bg-dominant-soft-light dark:bg-dominant-soft-dark *)
        ; div
            [class' ""]
            [ div
                [class' "max-h-full overflow-y-auto md:w-[500px]"]
                [ Common_view.message_card_sender
                    ~additional_classes:
                      "m-4 hidden md:block md:flex md:justify-between" room
                    root_event
                ; pills_after
                ; reply_box
                ; Common_view.thread_buttons
                    ~additional_classes:
                      "bg-transparent !left-8 !top-0 z-50 !float-none \
                       justify-center py-2 "
                    model room root_event current_event
                ; comments_part ] ] ]
  | Video video_params ->
      let state = Event.get_state root_event in
      let event_id = root_event##getId () in
      let video_tag =
        Matrix.video_to_html ~classes:"max-h-full max-w-full"
          ~autoplay_enabled:true ~controls_enabled:true ~resize_method:None
          video_params
      in
      let pills_after =
        div
          [class' "hidden justify-around md:flex"]
          [ Common_view.replies_count_view ~invert_colors:true room root_event
          ; Common_view.likes_count_view ~invert_colors:true room root_event ]
      in
      let comments_part =
        let message_list =
          Belt.Set.String.toArray (Event.get_state root_event).children
          |. Belt.Array.keepMap (fun child_id ->
                 room##findEventById child_id |> Js.Undefined.toOption )
          |> Event.sort
          |. Belt.Array.map (fun event ->
                 Common_view.tree_of_cards ~large:false ~timeline ~model ~room
                   ~event
                   ~on_click:(fun room event ->
                     Timeline.eventMsg event Event.focus )
                   () )
          |> Belt.List.fromArray
        in
        div [class' ""] message_list
      in
      let sender_before =
        Common_view.message_card_sender ~additional_classes:"flex p-4 md:hidden"
          room root_event
      in
      div
        ~unique:(root_event##getId ())
        [class' "flex grow flex-col overflow-auto md:flex-row"]
        [ sender_before
        ; div
            [ class' "mb-4 flex grow items-center justify-center"
            ; id (root_event##getId ()) ]
            [video_tag]
          (* bg-dominant-soft-dark *)
        ; div
            [class' ""]
            [ div
                [class' "max-h-full overflow-y-auto md:w-[500px]"]
                [ Common_view.message_card_sender
                    ~additional_classes:
                      "m-4 hidden md:block md:flex md:justify-between" room
                    root_event
                ; pills_after
                ; Common_view.thread_buttons
                    ~additional_classes:
                      "bg-transparent !left-8 !top-0 z-50 !float-none \
                       justify-center py-2 "
                    model room root_event current_event
                ; comments_part ] ] ]

let view (model : Room.model) timeline room root_event current_event =
  [thread_view model room timeline root_event current_event]
