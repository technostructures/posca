external sanitize : string -> string = "sanitize"
[@@mel.module "dompurify"] [@@mel.scope "default"]

open Timeline

type transition_event =
  | Join of string
  | Left of string
  | InviteReject of string
  | InviteWithdrawal of string * string
  | Unban of string * string
  | Kick of string * string
  | Ban of string * string
  | Knock of string
  | Invite of string * string
  | ProfileUpdate of string
  | AvatarUpdate of string
  | UsernameUpdate of
      string * string * string (*global name, previous username, new username*)
  | NoUpdate

let get_user_id_local_part name =
  let regexp = [%re "/@(.*):[^:]*/"] in
  match Js.String.match_ ~regexp name with
  | Some [|_; Some username|] ->
      username
  | _ ->
      name

let get_transition (member_event : Matrix_event.member_event) =
  let current_membership = member_event.content.membership in
  let prev_membership =
    match member_event.prev_content with
    | Some prev ->
        prev.membership
    | None ->
        ""
  in
  let sender_name = get_user_id_local_part member_event.sender in
  let receiver_name = get_user_id_local_part member_event.state_key in
  match current_membership with
  | "invite" -> (
    match prev_membership with
    | "leave" | "knock" | "" ->
        Invite (sender_name, receiver_name)
    | _ ->
        NoUpdate )
  | "join" -> (
    match prev_membership with
    | "invite" | "leave" ->
        Join receiver_name
    | "join" ->
        let username = member_event.content.displayname in
        let prev_username =
          let prev_content = Option.get member_event.prev_content in
          prev_content.displayname
        in
        if
          username <> prev_username && username <> None && prev_username <> None
        then
          UsernameUpdate
            (receiver_name, Option.get prev_username, Option.get username)
        else
          let avatar =
            let temp_avatar =
              Option.value member_event.content.avatar_url ~default:"null"
            in
            if Js.eqNull temp_avatar Js.null then "null" else temp_avatar
          in
          let prev_avatar =
            let prev_content = Option.get member_event.prev_content in
            let temp_avatar =
              Option.value prev_content.avatar_url ~default:"null"
            in
            if Js.eqNull temp_avatar Js.null then "null" else temp_avatar
          in
          if avatar <> prev_avatar then AvatarUpdate receiver_name else NoUpdate
    | _ ->
        NoUpdate )
  | "leave" -> (
    match prev_membership with
    | "invite" ->
        if member_event.state_key = member_event.sender then
          InviteReject receiver_name
        else InviteWithdrawal (sender_name, receiver_name)
    | "join" ->
        if member_event.state_key = member_event.sender then Left receiver_name
        else Kick (sender_name, receiver_name)
    | "ban" ->
        Unban (sender_name, receiver_name)
    | "knock" ->
        NoUpdate
    | _ ->
        NoUpdate )
  | "ban" -> (
    match prev_membership with
    | "invite" | "join" | "leave" | "knock" ->
        Ban
          ( sender_name
          , Option.value member_event.content.displayname
              ~default:member_event.state_key )
    | _ ->
        NoUpdate )
  | "knock" -> (
    match prev_membership with
    | "invite" | "leave" ->
        (*leaving full username here since it's potentially someone that was never in the room from a diferent homeserver*)
        Knock member_event.state_key
    | _ ->
        NoUpdate )
  | _ ->
      NoUpdate

let message_body ?(should_remove_title = false) event =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let text_color =
    if event##isSending () then
      "text-contrast-light/50 dark:text-contrast-dark/50"
    else "text-contrast-light dark:text-contrast-dark"
  in
  let prose_classes =
    class'
      ( "disable-check prose-codeblock:text-contrast-light \
         dark:prose-codeblock:text-contrast-dark prose max-w-(--breakpoint-lg) \
         prose-headings:text-contrast-light \
         dark:prose-headings:text-contrast-dark prose-a:text-contrast-light \
         dark:prose-a:text-contrast-dark \
         prose-blockquote:border-contrast-light/50 \
         prose-blockquote:text-contrast-light \
         dark:prose-blockquote:border-contrast-dark/20 \
         dark:prose-blockquote:text-contrast-dark \
         prose-strong:text-contrast-light dark:prose-strong:text-contrast-dark \
         prose-code:text-contrast-light dark:prose-code:text-contrast-dark \
         prose-pre:bg-contrast-light/20 dark:prose-pre:bg-contrast-dark/10 \
         prose-li:marker:text-contrast-light/50 \
         dark:prose-li:marker:text-contrast-dark/50 prose-hr:mb-4 \
         prose-hr:border prose-hr:border-contrast-light/50 \
         dark:prose-hr:border-contrast-dark/20 \
         dark:prose-hr:hover:border-dominant-dark " ^ text_color )
  in
  match Matrix_event.parse_message event with
  | Redacted ->
      div
        [ class'
            "flex flex-row items-center text-contrast-light/50 \
             dark:text-contrast-dark/50" ]
        [Icons.icon "trash"; span [class' "ml-2"] [text (T.message_deleted ())]]
  | Text {body; formatted_body} -> (
    match Js.Undefined.toOption formatted_body with
    | None ->
        let body =
          if should_remove_title then Matrix.remove_title body else body
        in
        div [prose_classes] [p [class' "whitespace-pre-wrap"] [text body]]
    | Some formatted_body ->
        let formatted_body =
          if should_remove_title then
            Matrix.remove_title_formatted formatted_body
          else formatted_body
        in
        div [prose_classes; Vdom.prop "innerHTML" @@ sanitize formatted_body] []
    )
  | Image image_content ->
      Media_components.image_to_html image_content
        ~classes:"m-2 justify-self-center shadow-md"
  | Video video_content ->
      Media_components.video_to_html
        ~classes:
          "max-h-[calc(100vh-18rem)] max-w-full justify-self-center \
           overflow-hidden shadow-md"
        ~media_classes:"max-w-full overflow-hidden " ~fit:"scale-down"
        video_content
  | Audio audio_content ->
      Media_components.audio_to_html ~classes:"max-w-full" audio_content
  | Member member_event -> (
      let username_view name = span [class' @@ " font-bold "] [text name] in
      let classes = " italic " in
      match get_transition member_event with
      | Invite (s1, s2) ->
          div
            [class' classes]
            [username_view s1; text " invited "; username_view s2]
      | Ban (s1, s2) ->
          div
            [class' classes]
            [ username_view s1
            ; text " banned "
            ; username_view s2
            ; text " from the room" ]
      | Kick (s1, s2) ->
          div
            [class' classes]
            [ username_view s1
            ; text " kicked "
            ; username_view s2
            ; text " from the room" ]
      | Unban (s1, s2) ->
          div
            [class' classes]
            [username_view s1; text " unbanned "; username_view s2]
      | InviteReject s ->
          div
            [class' classes]
            [username_view s; text " rejected the invitation to the room"]
      | InviteWithdrawal (s1, s2) ->
          div
            [class' classes]
            [ username_view s1
            ; text " withdrew the invitation of "
            ; username_view s2 ]
      | Join s ->
          div [class' classes] [username_view s; text " joined the room"]
      | Left s ->
          div [class' classes] [username_view s; text " left the room"]
      | Knock s ->
          div
            [class' classes]
            [username_view s; text " knocked to join the room"]
      | NoUpdate ->
          noNode
      | ProfileUpdate s ->
          div [class' classes] [username_view s; text " updated their profile"]
      | UsernameUpdate (s, previous_username, new_username) ->
          div
            [class' classes]
            [ username_view s
            ; text " updated their username from "
            ; username_view previous_username
            ; text " to "
            ; username_view new_username ]
      | AvatarUpdate s ->
          div [class' classes] [username_view s; text " updated their avatar"] )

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

let all_replies_count_view_thread ?(invert_colors = false) room event =
  let event_id = event##getId () in
  let maybe_thread = event##getThread () |> Js.Undefined.toOption in
  let reply_count =
    maybe_thread
    |. Belt.Option.map (fun thread -> thread##length)
    |. Belt.Option.getWithDefault 0
  in
  let msg = Some (goTo (Room (Id room##roomId, Some event_id))) in
  Components.message_pill ~invert_colors ("replies" ^ event_id) "reply2"
    reply_count false msg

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
    ~props:[class' link_classes; title (T.message_date {date})]
    (Room (Id room##roomId, Some event_id))
    [ time
        [class' time_classes; Vdom.prop "datetime" iso_date]
        [text (Time_ago.format date)] ]

let message_actions_dropdown_content room event classes =
  let open Tea.Html in
  match event##sender |> Js.Nullable.toOption with
  | None ->
      noNode
  | Some sender ->
      let is_self = Auth.is_logged_in () && sender##userId = Auth.user_id () in
      let may_redact =
        Auth.is_logged_in ()
        && room##currentState##maySendRedactionForEvent event (Auth.user_id ())
      in
      Components.ClickDropdown.element ("font-light " ^ classes)
        ~items:
          [ ( if is_self then
                Components.button_link ~icon:"edit" (T.edit ())
                  ~msg:(ShowModal ComingSoon)
              else noNode )
          ; Components.button_link ~icon:"share" (T.share ())
              ~msg:(ShowModal ComingSoon)
          ; ( if may_redact then
                Components.button_link ~icon:"delete" (T.delete ())
                  ~msg:(selectForRedaction event)
              else noNode )
          ; ( if not is_self then
                Components.button_link ~icon:"report" (T.report ())
                  ~msg:(ShowModal ComingSoon)
              else noNode ) ]
        ~button_icon:"room-menu" ~button_label:(T.more ())

let message_actions_dropdown room event classes =
  match Matrix_event.parse_message event with
  | Redacted | Member _ ->
      Tea.Html.noNode
  | Text _ | Image _ | Video _ | Audio _ ->
      message_actions_dropdown_content room event classes

let avatar_view member =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let homeserver_url = Matrix.Client.client##getHomeserverUrl () in
  let img =
    match
      member##getAvatarUrl homeserver_url 100 100 "scale"
      |> Js.Nullable.toOption
    with
    | Some url ->
        img
          [ class'
              "h-10 min-h-full w-10 rounded-full border-2 \
               border-contrast-light object-cover select-none \
               dark:border-contrast-dark"
          ; src url ]
          []
    | None ->
        noNode
  in
  div [class' "mr-2 h-10 w-10 shrink-0"] [img]

let message_card_sender ?(large = true) ?(additional_classes = "") ~layout room
    event =
  match event##sender |> Js.Nullable.toOption with
  | None ->
      Tea.Html.noNode
  | Some sender ->
      let open Tea.Html in
      let open Tea.Html.Attributes in
      let avatar_view = avatar_view sender in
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
                  "mr-2 flex-auto text-base text-contrast-light/50 italic \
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
    "text-sm whitespace-nowrap text-contrast-light/70 italic \
     md:@max-[350px]:hidden dark:text-contrast-dark/70"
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
        [ time_view room event "" time_class
        ; message_actions_dropdown room event "" ] ]

let sender_default_layout room event ~avatar_view ~user_name_view ~user_id_view
    ~large ~additional_classes =
  card_sender_layout
    ~container_class:
      "@container flex w-full justify-between gap-4 md:items-start"
    ~right_container_class:
      "default flex w-1/3 flex-wrap justify-end md:items-center \
       md:justify-between @min-[350px]:gap-2"
    room event ~avatar_view ~user_name_view ~user_id_view ~large
    ~additional_classes

let sender_media_layout room event ~avatar_view ~user_name_view ~user_id_view
    ~large ~additional_classes =
  card_sender_layout
    ~container_class:
      "@container z-50 flex w-full justify-between gap-2 md:items-start \
       md:gap-4"
    ~right_container_class:
      "flex w-1/3 flex-wrap justify-end min-[350px]:gap-2 md:items-center \
       md:justify-between"
    room event ~avatar_view ~user_name_view ~user_id_view ~large
    ~additional_classes

let message_card_reply_box event state =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  div
    [class' "ml-5 p-2"]
    [ Editor.view
        ~container_classes:
          "border-t-2 border-dominant-soft-light dark:border-dominant-soft-dark"
        ~textarea_classes:"h-24 bg-dominant-light! dark:bg-dominant-dark!"
        ~close_button:false state.Event.reply_editor
      |> Vdom.map (fun msg -> eventMsg event (Event.editorMsg msg)) ]

let message_card ?(large = true) ~timeline ~room ~event ?(is_indented = false)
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
    div
      [class' "w-full"]
      [ a ~key:event_id
          [ class' "grid cursor-pointer"
          ; Tea.Html.Events.onClick @@ on_click room event ]
          [message_body event] ]
  in
  let reply_box =
    if room##maySendMessage () && timeline.current_reply_box = Some event_id
    then message_card_reply_box event state
    else noNode
  in
  div
    [class' "relative w-full grow"]
    [ div
        [ classList
            [ ("grow overflow-hidden p-5", true)
            ; ( "bg-dominant-soft-light cut-corners dark:bg-dominant-soft-dark"
              , not is_focused )
            ; ( "cut-corners-borders bg-dominant-light dark:bg-dominant-dark \
                 dark:cut-corners-borders-dark"
              , is_focused )
            ; ("ml-7", (not is_indented) && left = noNode)
            ; ("mr-7", (not is_indented) && right = noNode)
              (* ; ("md:ml-7", (not is_indented) && left = noNode && large) *)
              (* ; ("md:mr-7", (not is_indented) && right = noNode && large) *)
            ] ]
        (* [class' "min-w-full rounded-2xl bg-dominant-soft-dark"] *)
        [ div
            [classList [("flex grow flex-col pb-2 ", true); ("", large)]]
            [message_card_sender ~large room event ~layout:sender_default_layout]
        ; div
            [classList [("flex flex-col justify-end gap-8", true); ("", large)]]
            [ div
                [classList [("grow", true); ("", large)]]
                [ div
                    [class' "my-2 flex w-full px-2 md:mr-10"]
                    [message_body_view] ]
            ; div
                [ classList
                    [("flex flex-row justify-end gap-8", true); ("", large)] ]
                [ replies_count_view ~msg:(ReplyBoxUpdate event) room event
                ; likes_count_view room event ] ] ]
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
          "chevron-top" (T.collapse_one_level ())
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
            [class' "mr-2 flex w-5 flex-row items-center"]
            [ a ~key:event_id
                [ class' "cursor-pointer"
                ; Tea.Html.Events.onClick @@ goTo
                  @@ Room (Id room##roomId, Some (e##getId ())) ]
                [Icons.icon ~class':"h-8 w-8" icon] ]
      | None ->
          noNode
    in
    match state.show_children with
    | None ->
        noNode
    | One child_id ->
        (* Js.log "one" ; *)
        let events =
          Event.get_children_sorted state room timeline.timeline_window
        in
        let previous_child, next_child = Event.get_siblings events child_id in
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
        let events =
          Event.get_children_sorted state room timeline.timeline_window
        in
        let l =
          Belt.Array.map events (fun child ->
              (* comment_view child |> Vdom.map (eventMsg child) ) *)
              tree_of_cards ~model ~timeline ~room ~event:child
                ~is_indented:true ~on_click ~level:(level + 1) () )
          |> Belt.List.fromArray
        in
        div [classList [("mr-7 ml-10 md:ml-7", true); ("md:ml-14", large)]] l
  in
  let thread_connector_classes =
    classList
      [ ("mx-auto max-w-(--breakpoint-md)", true)
      ; ("relative mb-8 block", level = 0)
      ; ( "thread-line before:absolute before:top-5 before:bottom-5 \
           before:left-[30px] before:border-l-2"
        , level = 0 && shows_children
          && Belt.Set.String.size state.children != 0 )
      ; ( "thread-arrows before:absolute before:left-[31px] before:mt-8 \
           before:h-0 before:w-0 before:border-y-8 before:border-l-8 \
           before:border-y-transparent before:border-l-contrast-light \
           dark:before:border-l-contrast-dark"
        , is_indented )
      ; ("my-5 block", level != 0) ]
  in
  div []
    [ div
        ~unique:(event##getId ())
        [thread_connector_classes; id event_id]
        [ div
            [class' "flex flex-row items-stretch"]
            [ left
            ; message_card ~timeline ~large ~room ~event ~is_indented ~left
                ~right ~on_click ()
            ; right ]
        ; replies_view ] ]

let go_to_live_button unique scroll direction msg classes =
  let open Tea.Html in
  (* let open Tea.Html.Attributes in *)
  let button ~icon () =
    Components.button_link ~unique:(unique ^ "go-to-live") ~icon ~icon_only:true
      ~msg
      ~classes:
        ( "absolute z-20 h-8! w-8! justify-center rounded-full border \
           border-dominant-dark bg-dominant-light p-0! \
           dark:border-dominant-light dark:bg-dominant-dark " ^ classes )
      "Go to live"
  in
  match (direction, scroll) with
  | `Up, Scroll.Top ->
      noNode
  | `Up, _ ->
      button ~icon:"arrow-top" ()
  | `Down, Bottom ->
      noNode
  | `Down, _ ->
      button ~icon:"arrow-bottom" ()

let spinner ?(classes = "") () =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  div
    [class' ("flex w-full place-content-center items-center py-2 " ^ classes)]
    [ span
        [ id "room-loading-spinner"
        ; class'
            "h-8 w-8 animate-spin rounded-full border-4 border-contrast-light \
             border-b-beware-orange! dark:border-contrast-dark" ]
        [] ]

let start_timeline_spinner ?(classes = "") timeline =
  let open Tea.Html in
  (* let open Tea.Html.Attributes in *)
  match timeline.paginating with
  | Backwards ->
      spinner ~classes ()
  | _ ->
      noNode
(* spinner ~classes () *)

let end_timeline_spinner ?(classes = "") timeline =
  let open Tea.Html in
  (* let open Tea.Html.Attributes in *)
  match (timeline.status, timeline.paginating) with
  | Loading, _ ->
      spinner ~classes ()
  | _, Forwards ->
      spinner ~classes ()
  | _ ->
      noNode
(* spinner ~classes () *)
