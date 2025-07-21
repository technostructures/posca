open Timeline

let id_color_hash id =
  let char_code_sum =
    Js.String.split ~sep:"" id
    |. Belt.Array.reduce 0 (fun acc char ->
           acc + int_of_float (Js.String.charCodeAt ~index:0 char) )
  in
  (char_code_sum mod 8) + 1

(* Tailwind includes classes based on if it finds them in our code
   so we have to explicitly write full classes names here *)
let username_color user_id =
  match id_color_hash user_id with
  | 1 ->
      "text-username-1"
  | 2 ->
      "text-username-2"
  | 3 ->
      "text-username-3"
  | 4 ->
      "text-username-4"
  | 5 ->
      "text-username-5"
  | 6 ->
      "text-username-6"
  | 7 ->
      "text-username-7"
  | 8 ->
      "text-username-8"
  | _ ->
      ""

let reply_border_color user_id =
  match id_color_hash user_id with
  | 1 ->
      "border-username-1"
  | 2 ->
      "border-username-2"
  | 3 ->
      "border-username-3"
  | 4 ->
      "border-username-4"
  | 5 ->
      "border-username-5"
  | 6 ->
      "border-username-6"
  | 7 ->
      "border-username-7"
  | 8 ->
      "border-username-8"
  | _ ->
      ""

let reply_sender_view event =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  match event##sender |> Js.Nullable.toOption with
  | None ->
      Tea.Html.noNode
  | Some sender ->
      let avatar_view =
        Components.Avatar.circle ~classes:"mr-2" ~size:Small (RoomMember sender)
      in
      let username_view =
        span
          [class' @@ "mr-2 font-bold " ^ username_color sender##userId]
          [text sender##name]
      in
      div [class' "flex flex-row items-center"] [avatar_view; username_view]

let reply_view event =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let user_id =
    event##sender |> Js.Nullable.toOption
    |. Belt.Option.map (fun sender -> sender##userId)
    |. Belt.Option.getWithDefault ""
  in
  div
    [class' @@ "mb-2 border-l-4 pl-4 opacity-60 " ^ reply_border_color user_id]
    [reply_sender_view event; div [] [Common_view.message_body event]]

let message_content room event =
  let open Tea.Html in
  (* Js.log event ; *)
  let own_body = Common_view.message_body event in
  if own_body = noNode then noNode
  else
    let reply =
      match event##replyEventId |> Js.Undefined.toOption with
      | None ->
          noNode
      | Some event_id -> (
        match room##findEventById event_id |> Js.Undefined.toOption with
        | None ->
            div [] [text (T.reply_not_found ())]
        | Some event ->
            reply_view event )
    in
    div [] [reply; own_body]

let state_event_view room event =
  (*TODO: PLACEHOLDER VIEW*)
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let content = message_content room event in
  if content = noNode then noNode
  else
    let content_view =
      div
        [class' "inline text-sm ml-1 break-words overflow-wrap-anywhere"]
        [content]
    in
    div
      ~unique:(event##getId ())
      [ class'
          "px-2 py-1 text-dim group hover:bg-dominant-soft-light/40 \
           dark:hover:bg-dominant-soft-dark/40"
      ; id (event##getId ()) ]
      [ span
          [class' "inline-flex flex-row items-baseline"]
          [div [class' " md:mr-4 md:w-10"] []; content_view] ]

let message_view room event ~timeline =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  if Matrix_event.is_state_event event then state_event_view room event
  else
    let avatar_view =
      let homeserver_url = Matrix.Client.client##getHomeserverUrl () in
      let image_tag =
        match
          event##sender |> Js.Nullable.toOption
          |. Belt.Option.flatMap (fun sender ->
                 sender##getAvatarUrl homeserver_url 100 100 "scale"
                 |> Js.Nullable.toOption )
        with
        | Some url ->
            img
              [ class'
                  "inline-block min-h-full rounded-full border-[0.1em] \
                   border-dominant-soft-light object-cover text-right \
                   select-none md:mr-2 dark:border-dominant-soft-dark"
              ; src url ]
              []
        | None ->
            noNode
      in
      div [class' "mt-2 h-9 w-9 shrink-0 md:mr-4 md:h-10 md:w-10"] [image_tag]
    in
    let username_view =
      match event##sender |> Js.Nullable.toOption with
      | None ->
          Tea.Html.noNode
      | Some sender ->
          span
            [class' @@ "mx-2 font-bold md:ml-0 " ^ username_color sender##userId]
            [text sender##rawDisplayName]
    in
    (* div [class' "mr-[3%] w-[14%] p-1 text-right"] [avatar_view; username_view] *)
    let state = Event.get_state event in
    let is_focused =
      match state.show_children with All -> true | _ -> false
    in
    let content_view =
      div
        [ classList
            [ ("bg-dominant-soft-light dark:bg-dominant-soft-dark", is_focused)
            ; ( "overflow-wrap-anywhere w-full rounded-b-lg rounded-tl-lg px-2 \
                 break-words hyphens-auto md:py-2 \
                 md:group-hover:bg-dominant-soft-light \
                 md:dark:group-hover:bg-dominant-soft-dark"
              , true ) ] ]
        [message_content room event]
    in
    let time_view =
      Common_view.time_view room event
        "float-right ml-auto text-right md:text-left"
        "p-1 font-light italic group-hover:visible max-md:text-xs md:invisible"
    in
    let message_action_bar =
      let rich_reply_btn =
        button
          [Tea.Html.Events.onClick (setInReplyTo (Some event))]
          [Icons.icon ~class':"h-5 w-5 cursor-pointer" "reply2"]
      in
      let thread_reply_btn ?msg event =
        let msg =
          match msg with Some msg -> msg | None -> eventMsg event ShowReplyBox
        in
        button
          [Tea.Html.Events.onClick msg]
          [Icons.icon ~class':"h-7 w-7 cursor-pointer" "thread-reply"]
      in
      div
        [ class'
            "md:opacity-0 flex flex-row w-fit gap-2 px-2 float-right \
             rounded-t-lg md:bg-dominant-soft-light \
             md:dark:bg-dominant-soft-dark items-center opacity-50 \
             md:group-hover:opacity-100" ]
        [ rich_reply_btn
        ; thread_reply_btn ~msg:(ReplyBoxUpdate event) event
        ; Common_view.message_actions_dropdown room event
            "[&>*]:p-0 [&>*]:h-5 [&>*]:w-5" ]
    in
    let thread_reply_box =
      let event_id = event##getId () in
      let close_thread_reply_box ?msg event =
        let msg =
          match msg with Some msg -> msg | None -> eventMsg event HideReplyBox
        in
        button
          [ class' "m-4 cursor-pointer float-left"
          ; Icons.aria_label "Close"
          ; title "Close"
          ; Tea.Html.Events.onClick msg ]
          [Icons.icon "close"]
      in
      if room##maySendMessage () && timeline.current_reply_box = Some event_id
      then
        div []
          [ close_thread_reply_box ~msg:(ReplyBoxUpdate event) event
          ; Editor.view state.Event.reply_editor ~close_button:false
            |> Vdom.map (fun msg -> eventMsg event (Event.editorMsg msg)) ]
      else noNode
    in
    div
      ~unique:(event##getId ())
      []
      [ div
          [ class'
              "group mr-2 block flex flex-row gap-1 border-t-2 \
               border-dominant-soft-light pt-2 md:mt-2 md:mr-4 md:border-0 \
               dark:border-dominant-soft-dark/50"
          ; id (event##getId ()) ]
          [ avatar_view
          ; div
              [class' "w-full min-w-0"]
              [ div
                  [class' "flex items-center justify-between"]
                  [username_view; message_action_bar]
              ; div [class' "relative flex w-full flex-row"] [content_view]
              ; time_view ] ]
      ; thread_reply_box ]

let reply_context_view target_event =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  (* Js.log target_event; *)
  let user_id =
    target_event##sender |> Js.Nullable.toOption
    |. Belt.Option.map (fun sender -> sender##userId)
    |. Belt.Option.getWithDefault ""
  in
  div
    [ class'
      @@ "mx-4 mr-10 border-l-4 pl-4 opacity-60 bg-dominant-soft-light \
          dark:bg-dominant-soft-dark p-2 " ^ reply_border_color user_id ]
    [ button
        [ class' "float-right m-4 cursor-pointer"
        ; Icons.aria_label "Close"
        ; title "Close"
        ; Tea.Html.Events.onClick (setInReplyTo None) ]
        [Icons.icon "close"]
    ; reply_sender_view target_event
    ; div [] [Common_view.message_body ~truncate:true target_event] ]

let input_area timeline room =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  if room##maySendMessage () then
    div
      [class' "gradient-fade-to-t mx-2"]
      [ ( match timeline.in_reply_to with
        | Some target ->
            reply_context_view target
        | None ->
            noNode )
      ; Editor.view ~close_button:false ~send_on_enter:true ~thin:true
          timeline.send_editor
        |> Vdom.map editorMsg ]
  else noNode

let view timeline room events =
  Event.sort_reverse events ;
  let message_list =
    Belt.Array.map events (message_view ~timeline room) |> Belt.List.fromArray
  in
  let open Tea.Html in
  let open Tea.Html.Attributes in
  [ div
      [class' "relative h-full"]
      [ Common_view.go_to_live_button room##roomId timeline.scroll `Down
          goToLive "right-8 bottom-8"
      ; div
          ~unique:(room##roomId ^ "chat")
          ( class'
              "gradient-fade-to-b absolute h-full w-full grow \
               overflow-x-hidden overflow-y-scroll pb-2 pl-4"
          :: Scroll.scrolled_element_props room##roomId timeline.scroll scrolled
          )
          ( [Common_view.start_timeline_spinner timeline]
          @ message_list
          @ [Common_view.end_timeline_spinner timeline] ) ]
  ; input_area timeline room ]
