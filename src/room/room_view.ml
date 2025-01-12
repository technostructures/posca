open Room

let display_to_icon = function
  | Matrix.Space ->
      "folder-open"
  | Chat ->
      "message" (* "mail" *)
  | Forum ->
      "edit"
  | Statuses ->
      "heart"
      (* "twitter" *)
      (* "microphone" *)
  | Media ->
      "video"
(* "upload" *)

let display_modal model room =
  let room_id = room##roomId in
  (*  let open Tea.Html in let open Tea.Html.Attributes in *)
  let current_display = model.display in
  let is_current_display display =
    current_display = string_to_display display
  in
  let default_display = Matrix.room_default_type room in
  let other_displays =
    Belt.List.keep [Matrix.Chat; Forum; Statuses; Media] (fun display ->
        display != current_display )
  in
  let button_text =
    if current_display = default_display then display_to_string current_display
    else
      display_to_string current_display
      ^ " (default: "
      ^ display_to_string default_display
      ^ ")"
  in
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let other_buttons =
    Belt.List.map other_displays (fun display ->
        let classes =
          "block cursor-pointer overflow-hidden hover:bg-dominant-dark \
           active:bg-deco-blue "
          ^ if default_display = display then "font-bold" else ""
        in
        let msg = ChangeDisplay (display_to_identifier_string display) in
        let text =
          if default_display = display then
            "display as " ^ display_to_string display ^ " (default)"
          else "display as " ^ display_to_string display
        in
        li
          [class' classes]
          [ Components.button_link ~classes:"justify-center" ~msg
              ~icon:(display_to_icon display) text ] )
  in
  Vdom.fullnode "" "dialog" "" ""
    [ id "display_modal"
    ; class'
        "overflow-hidden rounded-xl border-2 bg-dominant-soft-dark \
         text-cardboard-gray" ]
    [ div
        [class' "flex justify-between border-b-2"]
        [ h3 [class' "m-4 text-center text-xl font-bold"] [text "Change display"]
        ; button
            [ class' "float-right m-4"
            ; Icons.aria_label "Close"
            ; title "Close"
            ; Tea.Html.Events.onClick hideDisplayModal ]
            [Icons.icon "close"] ]
    ; ul [class' ""] other_buttons ]

let invite_modal model =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let open Tea.Html.Events in
  let room_id = model.room##roomId in
  let current_invite_user_id = model.invite_user_id in
  let on_change_user_id e =
    let new_user_id = e##target##value in
    setInviteUserId new_user_id
  in
  let button_text =
    if current_invite_user_id = "" then "Enter user ID to invite" else "Invite "
    (* ^ current_invite_user_id *)
  in
  Vdom.fullnode "" "dialog" "" ""
    [id "invite_modal"; class' "overflow-hidden border-2 bg-dominant-soft-dark"]
    [ div
        [class' "flex justify-between border-b-2"]
        [ h3
            [class' "m-4 text-center text-xl font-bold text-cardboard-gray"]
            [text "Invite User"]
        ; button
            [ class' "float-right m-4 text-cardboard-gray"
            ; Icons.aria_label "Close"
            ; title "Close"
            ; Tea.Html.Events.onClick hideInviteModal ]
            [Icons.icon "close"] ]
    ; div
        [class' "p-6"]
        [ input'
            [ type' "text"
            ; placeholder "Enter user ID"
            ; value current_invite_user_id
            ; onInput setInviteUserId
            ; class' "w-full p-2 border rounded mb-4" ]
            []
        ; span [class' "text-danger-red"] [text model.invite_error]
        ; div
            [class' "flex justify-end space-x-2"]
            [ button
                [ class' "bg-gray-200 px-4 py-2 rounded text-cardboard-gray"
                ; onClick hideInviteModal ]
                [text "Cancel"]
            ; button
                [ class'
                    "bg-blue-500 text-white px-4 py-2 rounded \
                     text-cardboard-gray"
                ; onClick (sendInvite model.room##roomId current_invite_user_id)
                ; disabled (current_invite_user_id = "") ]
                [text button_text] ] ] ]

let dispatch_display_index (model : Room.model) timeline room =
  let events =
    timeline.Timeline.timeline_window##getEvents ()
    |> Timeline.filter_displayable
  in
  match model.display with
  | Matrix.Chat ->
      Chat_index_view.view model timeline room events
  | Media ->
      Media_index_view.view model timeline room events
  | Statuses ->
      Statuses_index_view.view model timeline room events
  | Forum ->
      Forum_index_view.view model timeline room events
  | Space ->
      (* TODO *)
      []

let rec find_ancestor timeline event =
  Event.get_parent event
  |. Belt.Option.flatMap (fun parent_id ->
         timeline.Timeline.timeline_window##timelineSet##findEventById parent_id
         |> Js.Undefined.toOption )
  |. Belt.Option.map (fun parent -> find_ancestor timeline parent)
  |. Belt.Option.getWithDefault event
(* match Event.get_parent event with *)
(* | None -> *)
(*     event *)
(* | Some parent_id -> ( *)
(*   match *)
(*     timeline.Timeline.timeline_window##timelineSet##findEventById parent_id *)
(*     |> Js.Undefined.toOption *)
(*   with *)
(*   | None -> *)
(*       event *)
(*   | Some parent -> *)
(*       find_ancestor timeline parent ) *)

(* let dispatch_display_thread (model : Room.model) thread_id timeline room = *)
(*   Js.log "THREAD" ; *)
(*   Js.log timeline.Timeline.timeline_window##timelineSet ; *)
(*   match *)
(*     timeline.Timeline.timeline_window##timelineSet##findEventById thread_id *)
(*     |> Js.Undefined.toOption *)
(*   with *)
(*   | None -> *)
(*       [Tea.Html.text "Can't find thread"] *)
(*   | Some event -> ( *)
(*     match model.display with *)
(*     | Matrix.Chat -> *)
(*         Chat_thread_view.view model timeline room event *)
(*     | Media -> *)
(*         Media_thread_view.view model timeline room event *)
(*     | Statuses -> *)
(*         Statuses_thread_view.view model timeline room event *)
(*     | Forum -> *)
(*         Forum_thread_view.view model timeline room event *)
(*     | Space -> *)
(*         (* TODO *) *)
(*         [] ) *)

let dispatch_display_thread (model : Room.model) event timeline room =
  let ancestor = find_ancestor timeline event in
  (* Js.log @@ timeline.Timeline.timeline_window ; *)
  (* Js.log @@ timeline.Timeline.timeline_window##getEvents () ; *)
  match model.display with
  | Matrix.Chat ->
      Chat_thread_view.view model timeline room ancestor
  | Media ->
      Media_thread_view.view model timeline room ancestor
  | Statuses ->
      Statuses_thread_view.view model timeline room ancestor
  | Forum ->
      Forum_thread_view.view model timeline room ancestor
  | Space ->
      (* TODO *)
      []

(* let dispatch_display (model : Room.model) = *)
(*   Js.log model.current_thread ; *)
(*   match model.current_thread with *)
(*   | None -> *)
(*       dispatch_display_index model *)
(*   | Some thread_id -> *)
(*       dispatch_display_thread model thread_id *)

(* let dispatch_display (model : Room.model) = *)
(*   match model.current_event with *)
(*   | None -> *)
(*       dispatch_display_index model *)
(*   | Some event -> ( *)
(*     match event##getThread () |> Js.Undefined.toOption with *)
(*     | None -> *)
(*         dispatch_display_index model *)
(*     | Some thread -> *)
(*         dispatch_display_thread model thread##id ) *)

let is_thread_view model =
  match (model.display, model.current_event) with
  | _, None ->
      false
  | Matrix.Chat, _ ->
      false
  | _, Some _ ->
      true

let thread_option model =
  match (model.display, model.current_event) with
  | _, None ->
      None
  | Matrix.Chat, _ ->
      None
  | _, Some event ->
      Some event

(* let dispatch_display (model : Room.model) = *)
(*   if is_thread_view model then *)
(*         dispatch_display_thread model *)
(*   else *)
(*       dispatch_display_index model *)

let dispatch_display (model : Room.model) =
  match thread_option model with
  | Some event ->
      dispatch_display_thread model event
  | None ->
      dispatch_display_index model

let view model room =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let avatar_view classes =
    let homeserver_url = Matrix.client##getHomeserverUrl () in
    match
      room##getAvatarUrl homeserver_url 100 100 "scale" |> Js.Nullable.toOption
    with
    | Some url ->
        img
          [ class'
              ( "mr-2 inline-block rounded-full border-2 \
                 border-dominant-soft-dark " ^ classes )
          ; src url ]
          []
    | None ->
        noNode
  in
  let topic_view =
    let live_timeline = room##getLiveTimeline () in
    let live_state = live_timeline##getState "f" in
    match live_state |> Js.Undefined.toOption with
    | None ->
        noNode
    | Some state -> (
        let topic_events = state##getStateEvents "m.room.topic" in
        match Belt.Array.get topic_events 0 with
        | None ->
            noNode
        | Some topic_event -> (
            let topic_content = topic_event##getContent () in
            let parsed_content =
              Matrix_sdk.Content_helpers.parse_topic_content topic_content
            in
            let classes = "italic text-cardboard-gray/50" in
            match parsed_content##html |> Js.Undefined.toOption with
            | None ->
                div [class' classes] [text parsed_content##text]
            | Some s ->
                div [class' classes; Vdom.prop "innerHTML" s] [] ) )
  in
  let room_dropdown =
    Components.ClickDropdown.element "mr-2 font-light"
      ~items:
        [ Components.button_link ~msg:showDisplayModal ~icon:"eye"
            "Change display"
        ; Components.button_link ~msg:showInviteModal ~icon:"eye" "Invite user"
        ]
      ~button_icon:"room-menu" ~button_label:"More"
  in
  let spinner_view =
    div
      [class' "flex h-full place-content-center items-center"]
      [ span
          [ id "room-loading-spinner"
          ; class'
              "h-32 w-32 animate-spin rounded-full border-8 border-paper-white \
               border-b-beware-orange" ]
          [] ]
  in
  (* Js.log model.current_event; *)
  (* Js.log model.timelines; *)
  let maybe_timeline = get_current_timeline model in
  let display_if_loaded display_callback =
    (* Js.log maybe_timeline; *)
    match maybe_timeline with
    | Some ({status= Loaded; id; timeline_window; _} as timeline) ->
        display_callback timeline
        |> List.map (fun v -> Vdom.map (timelineMsg id) v)
    | _ ->
        [spinner_view]
  in
  let room_header =
    if is_thread_view model then
      div
        [ class'
            "mx-4 flex items-center justify-between border-dominant-soft-dark \
             pb-2 pt-4" ]
        [ Components.rpill_button ~icon_only:true
            (goTo (Room (Id room##roomId, None)))
            "arrow-left" "Back to room"
        ; avatar_view "h-7 w-7"
        ; div
            [class' "w-full"]
            [ h3
                [class' "mr-4 inline-block text-2xl font-bold"]
                [text room##name] ]
        ; room_dropdown ]
    else
      div
        [ class'
            "mx-4 flex items-center justify-between border-dominant-soft-dark \
             pb-2 pt-4" ]
        [ avatar_view "h-10 w-10"
        ; div
            [class' "w-full"]
            [ h3
                [class' "mr-4 inline-block text-4xl font-bold"]
                [text room##name]
            ; topic_view ]
        ; room_dropdown ]
  in
  (* Js.log events ; *)
  (* Js.log model.timelines; *)
  div ~unique:"chat"
    [class' "flex h-full flex-col"]
    ( [display_modal model room; room_header; invite_modal model]
    @ display_if_loaded (fun timeline -> dispatch_display model timeline room)
    )
