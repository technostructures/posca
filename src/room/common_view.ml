external sanitize : string -> string = "sanitize"
[@@mel.module "dompurify"] [@@mel.scope "default"]

open Timeline

let message_body ?(should_remove_title = false) event =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let text_color =
    if event##isSending () then
      "text-contrast-light/50 dark:text-contrast-dark/50"
    else "text-contrast-light dark:text-contrast-dark"
  in
  match Matrix_event.parse_message event with
  | Redacted ->
      div
        [ class'
            "flex flex-row items-center text-contrast-light/50 \
             dark:text-contrast-dark/50" ]
        [Icons.icon "trash"; span [class' "ml-2"] [text "Message deleted"]]
  | Text {body; formatted_body} -> (
    match Js.Undefined.toOption formatted_body with
    | None ->
        let body =
          if should_remove_title then Matrix.remove_title body else body
        in
        div
          [ class'
              ("prose max-w-(--breakpoint-lg) dark:prose-invert " ^ text_color)
          ]
          [p [class' "whitespace-pre-wrap"] [text body]]
    | Some formatted_body ->
        let formatted_body =
          if should_remove_title then
            Matrix.remove_title_formatted formatted_body
          else formatted_body
        in
        div
          [ class'
              ("prose max-w-(--breakpoint-lg) dark:prose-invert " ^ text_color)
          ; Vdom.prop "innerHTML" @@ sanitize formatted_body ]
          [] )
  | Image image_content ->
      Media_components.image_to_html image_content
  | Video video_content ->
      Media_components.video_to_html
        ~classes:"max-w-full overflow-hidden max-h-[calc(100vh-18rem)]"
        ~media_classes:"max-w-full overflow-hidden " ~fit:"scale-down"
        video_content
  | Audio audio_content ->
      Media_components.audio_to_html ~classes:"max-w-full" audio_content

let replies_count_view ?(invert_colors = false) ?msg room event =
  let event_id = event##getId () in
  let state = Event.get_state event in
  let count =
    match event##getThread () |> Js.Undefined.toOption with
    | None ->
        Belt.Set.String.size state.children
    | Some thread ->
        if thread##id = event_id then thread##length
        else Belt.Set.String.size state.children
  in
  let key_prefix, msg =
    match msg with
    | Some msg ->
        ("msg", msg)
    | None ->
        if state.reply_editor.state != Closed then
          ("hide", eventMsg event HideReplyBox)
        else ("close", eventMsg event ShowReplyBox)
  in
  Components.message_pill ~invert_colors (key_prefix ^ event_id) "reply2" count
    false
    (if room##maySendMessage () then Some msg else None)

let all_replies_count_view ?(invert_colors = false) room event =
  let event_id = event##getId () in
  let rec reply_count e =
    Belt.Set.String.reduce (Event.get_state e).Event.children 0
      (fun acc child_id ->
        room##findEventById child_id
        |> Js.Undefined.toOption
        |. Belt.Option.map (fun child -> acc + 1 + reply_count child)
        |. Belt.Option.getWithDefault acc )
  in
  Components.message_pill ~invert_colors ("replies" ^ event_id) "reply2"
    (reply_count event) false None

let all_replies_count_view_thread ?(invert_colors = false) event =
  let event_id = event##getId () in
  let maybe_thread = event##getThread () |> Js.Undefined.toOption in
  let reply_count =
    maybe_thread
    |. Belt.Option.map (fun thread -> thread##length)
    |. Belt.Option.getWithDefault 0
  in
  Components.message_pill ~invert_colors ("replies" ^ event_id) "reply2"
    reply_count false None

let likes_count_view ?(invert_colors = false) room event =
  let event_id = event##getId () in
  let personal_like = Matrix.personal_like room event_id in
  let key_prefix, msg =
    match personal_like with
    | Some reaction ->
        ("unlike", redactReaction reaction)
    | None ->
        ("like", eventMsg event Like)
  in
  Components.message_pill ~invert_colors (key_prefix ^ event_id) "heart"
    (Matrix.like_count room event_id)
    (Belt.Option.isSome personal_like)
    (if room##maySendMessage () then Some msg else None)

let time_view room event link_classes time_classes =
  let event_id = event##getId () in
  let date = event##getDate () in
  let iso_date = Js.Date.toISOString date in
  let open Tea.Html in
  let open Tea.Html.Attributes in
  Router.link ~key:event_id goTo
    ~props:[class' link_classes; title (T.chat_message_date {date})]
    (Room (Id room##roomId, Some event_id))
    [ time
        [class' time_classes; Vdom.prop "datetime" iso_date]
        [text (Time_ago.format date)] ]

let delete_message_modal timeline =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let msg =
    match timeline.current_event_delete_prompt with
    | None ->
        None
    | Some event ->
        Some (redactMessage event)
  in
  Vdom.fullnode "" "dialog" "" ""
    [ id "delete_message_modal"
    ; class'
        "overflow-hidden rounded-xl border-2 border-contrast-light \
         text-contrast-light bg-dominant-soft-light dark:bg-dominant-soft-dark \
         dark:text-contrast-dark dark:border-contrast-dark" ]
    [ div
        [class' "flex justify-between"]
        [ h3 [class' "m-4 text-center text-xl font-bold"] [text "Delete message"]
        ; button
            [ class' "float-right m-4 cursor-pointer"
            ; Icons.aria_label "Close"
            ; title "Close"
            ; Tea.Html.Events.onClick hideDeleteMessageModal ]
            [Icons.icon "close"] ]
    ; p [class' "m-4"] [text "Are you sure you want to delete this message ?"]
    ; div
        [class' "flex justify-around mb-4 gap-4"]
        [ Components.button_link ~msg:hideDeleteMessageModal
            ~classes:
              "cursor-pointer rounded-lg border-2 bg-dominant-light font-bold \
               shadow hover:bg-dominant-soft-light hover:shadow-md \
               dark:bg-dominant-soft-dark dark:hover:bg-dominant-dark px-4 \
               py-2"
            "Cancel"
        ; Components.button_link ?msg
            ~classes:
              "cursor-pointer rounded-lg border-2 font-bold shadow \
               bg-contrast-light text-dominant-light \
               hover:bg-dominant-soft-light hover:text-contrast-light \
               hover:shadow-md dark:bg-contrast-dark \
               dark:text-dominant-soft-dark dark:hover:bg-dominant-dark \
               dark:hover:text-contrast-dark px-4 py-2"
            "Delete" ] ]

let coming_soon_modal =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  Vdom.fullnode "" "dialog" "" ""
    [ id "coming_soon_modal"
    ; class'
        "overflow-hidden rounded-xl border-2 border-contrast-light \
         text-contrast-light bg-dominant-soft-light dark:bg-dominant-soft-dark \
         dark:text-contrast-dark dark:border-contrast-dark" ]
    [ div
        [class' "flex justify-between"]
        [ h3 [class' "m-4 text-center text-xl font-bold"] [text "Coming soon"]
        ; button
            [ class' "float-right m-4 cursor-pointer"
            ; Icons.aria_label "Close"
            ; title "Close"
            ; Tea.Html.Events.onClick hideComingSoonModal ]
            [Icons.icon "close"] ]
    ; p
        [class' "m-4"]
        [text "This feature is not implemented yet, try again later !"] ]

let message_dropdown_content dropdown_classes event =
  match event##sender |> Js.Nullable.toOption with
  | None ->
      Tea.Html.noNode
  | Some sender ->
      let is_self = Auth.is_logged_in () && sender##userId = Auth.user_id () in
      if is_self then
        Components.ClickDropdown.element
          ("font-light " ^ dropdown_classes)
          ~items:
            [ Components.button_link ~icon:"edit" "Edit" ~msg:showComingSoonModal
            ; Components.button_link ~icon:"delete" "Delete"
                ~msg:(showDeleteMessageModal event) ]
          ~button_icon:"room-menu" ~button_label:"More"
      else
        Components.ClickDropdown.element
          ("font-light " ^ dropdown_classes)
          ~items:
            [ Components.button_link ~icon:"report" "Report"
                ~msg:showComingSoonModal
            ; Components.button_link ~icon:"share" "Share"
                ~msg:showComingSoonModal ]
          ~button_icon:"room-menu" ~button_label:"More"

let show_message_dropdown dropdown_classes event =
  match Matrix_event.parse_message event with
  | Redacted ->
      Tea.Html.noNode
  | Text _ | Image _ | Video _ | Audio _ ->
      message_dropdown_content dropdown_classes event

let message_card_sender ?(large = true) ?(additional_classes = "") ~layout room
    event =
  match event##sender |> Js.Nullable.toOption with
  | None ->
      Tea.Html.noNode
  | Some sender ->
      let open Tea.Html in
      let open Tea.Html.Attributes in
      let avatar_view =
        let homeserver_url = Matrix.Client.client##getHomeserverUrl () in
        let img =
          match
            sender##getAvatarUrl homeserver_url 100 100 "scale"
            |> Js.Nullable.toOption
          with
          | Some url ->
              img
                [ class'
                    "h-10 w-10 rounded-full border-2 select-none \
                     border-contrast-light dark:border-contrast-dark"
                ; src url ]
                []
          | None ->
              noNode
        in
        div [class' "mr-2 h-10 w-10 shrink-0"] [img]
      in
      let user_name_view =
        div [class' "flex-auto text-xl font-bold"] [text sender##rawDisplayName]
      in
      let user_id_view =
        div
          [ class'
              "flex w-full flex-wrap items-center justify-between \
               md:@max-[250px]:hidden" ]
          [ div
              [ class'
                  "mr-2 flex-auto text-base italic text-contrast-light/50 \
                   dark:text-contrast-dark/50" ]
              [text sender##userId] ]
      in
      layout room event ~avatar_view ~user_name_view ~user_id_view ~large
        ~additional_classes

let card_sender_layout ~container_class ~right_container_class room event
    ~avatar_view ~user_name_view ~user_id_view ~large ~additional_classes =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let time_class =
    "md:@max-[350px]:hidden whitespace-nowrap text-sm italic \
     text-contrast-light/70 dark:text-contrast-dark/70"
  in
  div
    [ classList
        [ (container_class ^ " " ^ additional_classes, true)
        ; ("md:min-w-[400px]", large) ] ]
    [ div
        [class' "flex max-w-2/3 items-center"]
        [avatar_view; div [] [user_name_view; user_id_view]]
    ; div
        [class' right_container_class]
        [time_view room event "" time_class; show_message_dropdown "" event] ]

let sender_default_layout room event ~avatar_view ~user_name_view ~user_id_view
    ~large ~additional_classes =
  card_sender_layout
    ~container_class:
      "@container flex w-full md:items-start justify-between gap-4"
    ~right_container_class:
      "default flex flex-wrap w-1/3 md:justify-between justify-end \
       md:items-center @min-[350px]:gap-2"
    room event ~avatar_view ~user_name_view ~user_id_view ~large
    ~additional_classes

let sender_media_layout room event ~avatar_view ~user_name_view ~user_id_view
    ~large ~additional_classes =
  card_sender_layout
    ~container_class:
      "@container z-50 flex w-full md:items-start justify-between gap-2 \
       md:gap-4"
    ~right_container_class:
      "flex flex-wrap w-1/3 justify-end md:justify-between md:items-center \
       @min-[350px]:gap-2"
    room event ~avatar_view ~user_name_view ~user_id_view ~large
    ~additional_classes

let message_card_reply_box event state =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  div
    [class' "p-2"]
    [ Editor.view
        ~container_classes:
          "border-t-2 border-dominant-soft-light  \
           dark:border-dominant-soft-dark"
        ~textarea_classes:"h-24 bg-dominant-light! dark:bg-dominant-dark!"
        ~close_button:false state.Event.reply_editor
      |> Vdom.map (fun msg -> eventMsg event (Event.editorMsg msg)) ]

let message_card ?(large = true) ~room ~event ?(is_indented = false)
    ?(left = Tea.Html.noNode) ?(right = Tea.Html.noNode) ~on_click () =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let event_id = event##getId () in
  let state = Event.get_state event in
  (* Js.log @@ event##getContent () ; *)
  (* Js.log state ; *)
  let is_focused = match state.show_children with All -> true | _ -> false in
  (* Js.log is_focused ; *)
  let message_body_view =
    div []
      [ a ~key:event_id
          [ class' "cursor-pointer"
          ; Tea.Html.Events.onClick @@ on_click room event ]
          [message_body event] ]
  in
  let reply_box =
    if room##maySendMessage () && state.reply_editor.state != Closed then
      message_card_reply_box event state
    else noNode
  in
  div
    [class' "relative grow w-full"]
    [ div
        [ classList
            [ ("grow overflow-hidden p-5", true)
            ; ( "cut-corners bg-dominant-soft-light dark:bg-dominant-soft-dark"
              , not is_focused )
            ; ( "cut-corners-borders dark:cut-corners-borders-dark \
                 bg-dominant-light dark:bg-dominant-dark"
              , is_focused )
            ; ("ml-4", (not is_indented) && left = noNode)
            ; ("md:ml-5", (not is_indented) && left = noNode && large)
            ; ("mr-4", (not is_indented) && right = noNode)
            ; ("md:mr-5", (not is_indented) && right = noNode && large) ] ]
        (* [class' "min-w-full rounded-2xl bg-dominant-soft-dark"] *)
        [ div
            [classList [("flex grow flex-col pb-2 ", true); ("", large)]]
            [message_card_sender ~large room event ~layout:sender_default_layout]
        ; div
            [classList [("flex flex-col gap-2", true); ("md:flex-row", large)]]
            [ div
                [classList [("grow", true); ("", large)]]
                [div [class' "flex md:mr-10"] [message_body_view]]
            ; div
                [ classList
                    [ ("flex flex-row justify-end gap-8", true)
                    ; ("md:gap-2 md:flex-col md:justify-start", large) ] ]
                [replies_count_view room event; likes_count_view room event] ]
        ]
    ; reply_box ]

let thread_buttons ?(additional_classes = "") room current_event =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  (* let state = Event.get_state event in *)
  (* let shows_children = *)
  (*   match state.show_children with None -> false | _ -> true *)
  (* in *)
  let collapse_one_button =
    (* match state.traversal with *)
    (* | Breadth *)
    (*   when shows_children *)
    (*        && Belt.Set.String.some state.children (fun e -> *)
    (*               match state.show_children with None -> false | _ -> true ) -> *)
    (*     Components.rpill_button ~icon_only:true *)
    (*       (eventMsg event CollapseOne) *)
    (*       "chevron-top" "Collapse one level" *)
    (* | _ -> *)
    (*     noNode *)
    match Event.get_parent current_event with
    | Some parent_id ->
        Components.rpill_button ~icon_only:true
          (goTo @@ Room (Id room##roomId, Some parent_id))
          "chevron-top" "Collapse one level"
    | None ->
        noNode
  in
  (* let change_order_button = *)
  (*   if shows_children && Belt.Set.String.size state.children != 0 then *)
  (*     Components.rpill_button ~icon_only:true *)
  (*       (eventMsg event (ChangeTraversal Depth)) *)
  (*       "heart" "Sort by likes (NOT IMPLEMENTED)" *)
  (*   else noNode *)
  (* in *)
  (* let change_traversal_button = *)
  (*   match (Event.get_state root_event).traversal with *)
  (*   | Breadth -> *)
  (*       Components.rpill_button (* ~key:("depth-" ^ event##getId ()) *) *)
  (*         ~icon_only:true *)
  (*         (eventMsg root_event (ChangeTraversal Depth)) *)
  (*         "arrow-bottom" "Linear mode" *)
  (*   | Depth -> *)
  (*       Components.rpill_button (* ~key:("breadth-" ^ event##getId ()) *) *)
  (*         ~icon_only:true *)
  (*         (eventMsg root_event (ChangeTraversal Breadth)) *)
  (*         "room-menu" "Classic mode" *)
  (*   (* | _ -> *) *)
  (*   (*     noNode *) *)
  (* in *)
  div
    [ class' @@ "m-4 flex flex-row items-center justify-evenly "
      ^ additional_classes ]
    [collapse_one_button]
(* TODO: reimplement linear mode - change traversal button *)

let rec tree_of_cards ?(large = true) ~(model : Room.model) ~timeline ~room
    ~event ?(is_indented = false) ?(left = Tea.Html.noNode)
    ?(right = Tea.Html.noNode) ?(level = 0) ~on_click () =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let event_id = event##getId () in
  let state = Event.get_state event in
  (* Js.log @@ Matrix.likes room event_id ; *)
  (* let () = Js.log event in *)
  (* Js.log @@ message_body event ; *)
  (* Js.log @@ event##getRelation () ; *)
  (* let message_display = *)
  (*   Printf.sprintf *)
  (*     "<%s> %s" *)
  (*     event##sender##rawDisplayName *)
  (*     event##event##content##body *)
  (* in *)
  let shows_children =
    match state.show_children with None -> false | _ -> true
  in
  let replies_view =
    let maybe_sibling_button icon = function
      | Some e ->
          div
            [class' "flex w-5 flex-row items-center"]
            [ a ~key:event_id
                [ class' "cursor-pointer"
                ; Tea.Html.Events.onClick @@ goTo
                  @@ Room (Id room##roomId, Some (e##getId ())) ]
                [Icons.icon ~class':"h-10 w-10" icon] ]
      | None ->
          noNode
    in
    match state.show_children with
    | None ->
        noNode
    | One child_id ->
        (* Js.log "one" ; *)
        let children =
          Belt.Set.String.toArray state.children
          |. Belt.Array.keepMap
               (Event.find_or_fetch_event room timeline.timeline_window)
          |> Event.sort
        in
        let previous_child, next_child = Event.get_siblings children child_id in
        room##findEventById child_id
        |> Js.Undefined.toOption
        |. Belt.Option.map (fun e ->
               (* Js.log "found selected child" ; *)
               div [noProp]
                 [ tree_of_cards ~model ~timeline ~room ~event:e
                     ~is_indented:false
                     ~left:(maybe_sibling_button "chevron-left" previous_child)
                     ~right:(maybe_sibling_button "chevron-right" next_child)
                     ~on_click ~level:(level + 1) () ] )
        |. Belt.Option.getWithDefault noNode
    | All ->
        (* Js.log "all" ; *)
        div
          [classList [("ml-10 mr-5", true); ("md:ml-14", large)]]
          ( Belt.Set.String.toArray state.children
          |. Belt.Array.keepMap
               (Event.find_or_fetch_event room timeline.timeline_window)
          |> Event.sort
          |. Belt.Array.map (fun child ->
                 (* comment_view child |> Vdom.map (eventMsg child) ) *)
                 tree_of_cards ~model ~timeline ~room ~event:child
                   ~is_indented:true ~on_click ~level:(level + 1) () )
          |> Belt.List.fromArray )
  in
  div []
    [ div
        ~unique:(event##getId ())
        [ classList
            [ ("mx-auto max-w-(--breakpoint-md)", true)
            ; ("relative mb-8 block", level = 0)
            ; ( "before:absolute before:bottom-0 before:left-6 before:top-5 \
                 before:border-l-2"
              , level = 0 && shows_children
                && Belt.Set.String.size state.children != 0 )
            ; ( "before:absolute before:left-[25px] before:mt-8 before:h-0 \
                 before:w-0 before:border-y-[8px] before:border-l-[8px] \
                 before:border-y-[transparent] before:border-l-contrast-light \
                 dark:before:border-l-contrast-dark"
              , is_indented )
            ; ("my-5 block", level != 0) ]
        ; id event_id ]
        [ div
            [class' "flex flex-row items-stretch"]
            [ left
            ; message_card ~large ~room ~event ~is_indented ~left ~right
                ~on_click ()
            ; right ]
        ; replies_view
        ; coming_soon_modal ] ]
