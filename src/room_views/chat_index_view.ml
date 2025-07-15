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

let reply_view event =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let user_id =
    event##sender |> Js.Nullable.toOption
    |. Belt.Option.map (fun sender -> sender##userId)
    |. Belt.Option.getWithDefault ""
  in
  let sender_view =
    match event##sender |> Js.Nullable.toOption with
    | None ->
        Tea.Html.noNode
    | Some sender ->
        let avatar_view =
          let homeserver_url = Matrix.Client.client##getHomeserverUrl () in
          match
            sender##getAvatarUrl homeserver_url 100 100 "scale"
            |> Js.Nullable.toOption
          with
          | Some url ->
              img
                [ class'
                    "mr-2 inline-block h-6 min-h-full w-6 rounded-full \
                     border-[0.1em] border-dominant-soft-light object-cover \
                     text-right select-none dark:border-dominant-soft-dark"
                ; src url ]
                []
          | None ->
              noNode
        in
        let username_view =
          span
            [class' @@ "mr-2 font-bold " ^ username_color sender##userId]
            [text sender##rawDisplayName]
        in
        div [class' ""] [avatar_view; username_view]
  in
  div
    [class' @@ "mb-2 border-l-4 pl-4 opacity-60 " ^ reply_border_color user_id]
    [sender_view; div [] [Common_view.message_body event]]

let reply_message_view room event =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let username_view =
    match event##sender |> Js.Nullable.toOption with
    | None ->
        Tea.Html.noNode
    | Some sender ->
        span
          [class' @@ "mx-2 font-bold md:ml-0 " ^ username_color sender##userId]
          [text sender##rawDisplayName]
  in
  let dropdown_view =
    div
      [class' "shrink-0"]
      [ Common_view.message_actions_dropdown room event
          "group-hover/replies:visible md:invisible" ]
  in
  let user_time_view =
    div
      [class' "flex items-center justify-between"]
      [ username_view
      ; Common_view.time_view room event
          "pointer-events-none ml-auto text-right md:text-left"
          "px-1 font-light italic group-hover/replies:visible max-md:text-xs \
           md:invisible"
      ; dropdown_view ]
  in
  let content_view =
    div
      [ class'
          "overflow-wrap-anywhere w-full rounded-lg break-words hyphens-auto \
           md:py-1" ]
      [Common_view.message_body event]
  in
  div
    ~unique:(event##getId ())
    [ class'
        "group/replies rounded-md p-2 block flex flex-row border-t-2 \
         border-dominant-soft-light md:mr-4 md:border-0 \
         dark:border-dominant-soft-dark/50 hover:bg-dominant-light \
         dark:hover:bg-dominant-dark"
    ; id (event##getId ()) ]
    [ div
        [class' "w-full min-w-0"]
        [user_time_view; div [class' " flex w-full flex-row"] [content_view]] ]

let reply_tree event ~room ~timeline =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  match event##getThread () |> Js.Undefined.toOption with
  | None ->
      Tea.Html.noNode
  | Some thread ->
      let state = Event.get_state event in
      let reply_count = string_of_int thread##length in
      let reply_text =
        if thread##length == 1 then T.reply () else T.replies ()
      in
      let get_replies =
        Event.get_children_sorted ~reverse:true state room
          timeline.timeline_window
      in
      let sender_list =
        let sender_name =
          Belt.Array.map get_replies (fun reply_event ->
              match reply_event##sender |> Js.Nullable.toOption with
              | None ->
                  (T.unknown_user (), "")
              | Some sender ->
                  (sender##rawDisplayName, sender##userId) )
        in
        let deduplicate_senders =
          Belt.Array.reduce sender_name [||] (fun acc (name, userId) ->
              if
                Belt.Array.some acc (fun (existing_name, _) ->
                    existing_name = name )
              then acc
              else Belt.Array.concat acc [|(name, userId)|] )
        in
        let sender_view =
          Belt.Array.map deduplicate_senders (fun (name, userId) ->
              let i =
                Belt.Array.getIndexBy deduplicate_senders (fun (n, _) ->
                    n = name )
                |. Belt.Option.getWithDefault 0
              in
              let prefix =
                if i = 0 then ""
                else if i = Belt.Array.length deduplicate_senders - 1 then
                  " " ^ T.et () ^ " "
                else ", "
              in
              span []
                [ text prefix
                ; span
                    [class' @@ "font-bold " ^ username_color userId]
                    [text name] ] )
        in
        span [] (Belt.List.fromArray sender_view)
      in
      let replies_view =
        div
          [class' "mt-2 space-y-1"]
          ( Belt.Array.map get_replies (fun reply_event ->
                reply_message_view room reply_event )
          |> Belt.List.fromArray )
      in
      div
        [ class'
            "max-h-[60vh] md:max-h-[50vh] grid grid-cols-[auto_1fr] \
             grid-rows-[auto_1fr] gap-2 pt-2 md:px-2 text-contrast-light/70 \
             dark:text-contrast-dark/70" ]
        [ p
            [class' "row-start-1 w-auto "]
            [ span
                [class' "max-h-7 rounded-sm border px-2 mr-2"]
                [text reply_count]
            ; span [] [text (reply_text ^ " " ^ T.from () ^ " ")]
            ; sender_list ]
        ; input'
            [ type' "checkbox"
            ; class'
                "peer right-0 row-start-1 mt-2 h-3 w-3 -rotate-45 \
                 cursor-pointer appearance-none border-r-2 border-b-2 \
                 transition duration-150 ease-in checked:rotate-45" ]
            []
        ; div
            [class' "col-span-2 overflow-y-scroll hidden peer-checked:block "]
            [replies_view] ]

let message_content room event =
  let open Tea.Html in
  (* Js.log event ; *)
  let own_body = Common_view.message_body event in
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

let message_view room event ~timeline =
  let open Tea.Html in
  let open Tea.Html.Attributes in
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
  let is_focused = match state.show_children with All -> true | _ -> false in
  let content_view =
    div
      [ classList
          [ ("bg-dominant-soft-light dark:bg-dominant-soft-dark", is_focused)
          ; ( "overflow-wrap-anywhere w-full rounded-lg px-2 break-words \
               hyphens-auto md:py-2 md:group-hover:bg-dominant-soft-light \
               md:dark:group-hover:bg-dominant-soft-dark md:w-9/10"
            , true ) ] ]
      [message_content room event; reply_tree event ~room ~timeline]
  in
  let user_time_view =
    div
      [class' "flex items-center justify-between"]
      [ username_view
      ; Common_view.time_view room event "ml-auto text-right md:text-left"
          "p-1 font-light italic group-hover:visible max-md:text-xs \
           md:invisible" ]
  in
  let dropdown_view =
    div
      [class' "shrink-0 absolute right-0 -top-2"]
      [ Common_view.message_actions_dropdown room event
          "mt-2 group-hover:visible md:invisible" ]
  in
  div
    ~unique:(event##getId ())
    [ class'
        "group mr-2 block flex flex-row gap-1 border-t-2 \
         border-dominant-soft-light py-2 md:mt-2 md:mr-4 md:border-0 \
         dark:border-dominant-soft-dark/50"
    ; id (event##getId ()) ]
    [ avatar_view
    ; div
        [class' "w-full min-w-0"]
        [ user_time_view
        ; div
            [class' "relative flex w-full flex-row"]
            [content_view; dropdown_view] ] ]

let input_area timeline room =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  if room##maySendMessage () then
    div
      [class' "gradient-fade-to-t mx-2"]
      [ Editor.view ~close_button:false ~send_on_enter:true ~thin:true
          timeline.send_editor
        |> Vdom.map editorMsg ]
  else noNode

let view timeline room events =
  Event.sort_reverse events ;
  let message_list =
    Belt.Array.map events (message_view room ~timeline) |> Belt.List.fromArray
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
