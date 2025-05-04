open Room

let display_to_icon = function
  | Matrix.Space ->
      "folder-open"
  | Chat ->
      "message" (* "mail" *)
  | Forum ->
      "edit"
  | Microblogging ->
      "heart"
  (* "twitter" *)
  (* "microphone" *)
  | Media ->
      "video"
(* "upload" *)

let display_modal model room =
  let current_display = model.display in
  let default_display = Matrix.room_default_type room in
  let other_displays =
    Belt.List.keep [Matrix.Chat; Forum; Microblogging; Media] (fun display ->
        display != current_display )
  in
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let other_buttons =
    Belt.List.map other_displays (fun display ->
        let classes =
          "block cursor-pointer overflow-hidden hover:bg-dominant-light \
           active:bg-deco-blue/50 dark:hover:bg-dominant-dark \
           dark:active:bg-deco-blue "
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
        "overflow-hidden rounded-xl border-2 bg-dominant-soft-light \
         text-contrast-light dark:bg-dominant-soft-dark \
         dark:text-contrast-dark" ]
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

let confirm_modal ~id' ~title' ~body' ~cancel_msg ~confirm_msg ~confirm_text ()
    =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  Vdom.fullnode "" "dialog" "" ""
    [ id id'
    ; class'
        "overflow-hidden rounded-xl border-2 bg-dominant-soft-light \
         border-contrast-light dark:border-contrast-dark text-contrast-light \
         dark:bg-dominant-soft-dark dark:text-contrast-dark" ]
    [ div
        [class' "flex justify-between"]
        [ h3 [class' "m-4 text-center text-xl font-bold"] [text title']
        ; button
            [ class' "float-right m-4 cursor-pointer"
            ; Icons.aria_label "Close"
            ; title "Close"
            ; Tea.Html.Events.onClick cancel_msg ]
            [Icons.icon "close"] ]
    ; p [class' "m-4"] [text body']
    ; div
        [class' "flex justify-around mb-4 gap-4"]
        [ Components.button_link ~msg:cancel_msg
            ~classes:
              "cursor-pointer rounded-lg border-2 bg-dominant-light font-bold \
               shadow hover:bg-dominant-soft-light hover:shadow-md \
               dark:bg-dominant-soft-dark dark:hover:bg-dominant-dark px-4 \
               py-2"
            "Cancel"
        ; Components.button_link ~msg:confirm_msg
            ~classes:
              "cursor-pointer rounded-lg border-2 font-bold shadow \
               bg-contrast-light text-dominant-soft-light \
               hover:bg-dominant-light hover:text-contrast-light \
               hover:shadow-md dark:bg-contrast-dark \
               dark:text-dominant-soft-dark dark:hover:bg-dominant-dark \
               dark:hover:text-contrast-dark px-4 py-2"
            confirm_text ] ]

let leave_room_modal room =
  confirm_modal ~id':"leave_room_modal" ~title':"Leave room"
    ~body':("Are you sure you want to leave " ^ room##name ^ " ?")
    ~cancel_msg:hideLeaveRoomModal ~confirm_msg:leaveRoom ~confirm_text:"Leave"
    ()

let delete_message_modal timeline =
  let msg =
    timeline.Timeline.current_event_delete_prompt
    |. Belt.Option.map Timeline.redactMessage
    |. Belt.Option.getUnsafe
  in
  confirm_modal ~id':"delete_message_modal" ~title':"Delete message"
    ~body':"Are you sure you want to delete this message ?"
    ~cancel_msg:Timeline.hideDeleteMessageModal ~confirm_msg:msg
    ~confirm_text:"Delete" ()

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
            ; Tea.Html.Events.onClick Timeline.hideComingSoonModal ]
            [Icons.icon "close"] ]
    ; p
        [class' "m-4"]
        [text "This feature is not implemented yet, try again later!"] ]

let dispatch_display_index (model : Room.model) timeline room =
  let events =
    timeline.Timeline.timeline_window##getEvents ()
    |> Timeline.filter_displayable
  in
  match model.display with
  | Matrix.Chat ->
      Chat_index_view.view timeline room events
  | Media ->
      Media_index_view.view room events
  | Microblogging ->
      Microblogging_index_view.view timeline room events
  | Forum ->
      Forum_index_view.view timeline room events
  | Space ->
      (* TODO *)
      []

let rec find_ancestor room timeline event =
  Event.get_parent event
  |. Belt.Option.flatMap (Event.find_or_fetch_event room timeline)
  |. Belt.Option.map (fun parent -> find_ancestor room timeline parent)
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
(*     | Microblogging -> *)
(*         Microblogging_thread_view.view model timeline room event *)
(*     | Forum -> *)
(*         Forum_thread_view.view model timeline room event *)
(*     | Space -> *)
(*         (* TODO *) *)
(*         [] ) *)

let dispatch_display_thread (model : Room.model) event timeline room =
  let ancestor = find_ancestor room timeline.Timeline.timeline_window event in
  (* we may want to always use thread root as ancestor? *)
  (* let thread = timeline.Timeline.timeline_window##timelineSet##thread |> Js.Undefined.getUnsafe in *)
  (* let ancestor = thread##rootEvent |> Js.Undefined.getUnsafe in *)
  (* Js.log @@ timeline.Timeline.timeline_window ; *)
  (* Js.log @@ timeline.Timeline.timeline_window##getEvents () ; *)
  match model.display with
  | Matrix.Chat ->
      Chat_thread_view.view ()
  | Media ->
      Media_thread_view.view model timeline room ancestor event
  | Microblogging ->
      Microblogging_thread_view.view model timeline room ancestor event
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
  (* let () = Js.log model.events in *)
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let avatar_view classes =
    let homeserver_url = Matrix.Client.client##getHomeserverUrl () in
    match
      room##getAvatarUrl homeserver_url 100 100 "scale" |> Js.Nullable.toOption
    with
    | Some url ->
        img
          [ class'
              ( "mr-2 inline-block rounded-full border-2  \
                 border-dominant-soft-light dark:border-dominant-soft-dark "
              ^ classes )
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
            let classes =
              "italic text-contrast-light/50 dark:text-contrast-dark/50"
            in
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
        ; Components.button_link ~msg:showLeaveRoomModal ~icon:"sign-out"
            "Leave room" ]
      ~button_icon:"room-menu" ~button_label:"More"
  in
  let spinner_view =
    div
      [class' "flex h-full place-content-center items-center"]
      [ span
          [ id "room-loading-spinner"
          ; class'
              "h-32 w-32 animate-spin rounded-full border-8 \
               border-neutral-dark border-b-beware-orange \
               dark:border-neutral-light" ]
          [] ]
  in
  (* Js.log model.current_event; *)
  (* Js.log model.timelines; *)
  let maybe_timeline = get_current_timeline model in
  let display_if_loaded display_callback =
    (* Js.log maybe_timeline; *)
    match maybe_timeline with
    | Some ({status= Loaded; id; _} as timeline) ->
        display_callback timeline
        |> List.map (fun v -> Vdom.map (timelineMsg id) v)
    | _ ->
        [spinner_view]
  in
  let room_header =
    if is_thread_view model then
      div
        [ class'
            "mx-4 flex items-center justify-between border-dominant-soft-light \
             pb-2 pt-4 dark:border-dominant-soft-dark" ]
        [ Components.rpill_button ~icon_only:true
            (goTo (Room (Id room##roomId, None)))
            "arrow-left" "Back to room"
        ; avatar_view "h-7 w-7"
        ; div
            [class' "w-full"]
            [ h3
                [ class'
                    "mr-4 inline-block text-2xl font-bold text-contrast-light \
                     dark:text-contrast-dark" ]
                [text room##name] ]
        ; room_dropdown ]
    else
      div
        [ class'
            "from-inherit to-transparent mx-4 flex items-center \
             justify-between border-dominant-soft-light bg-linear-to-b pb-2 \
             pt-4 dark:border-dominant-soft-dark" ]
        [ avatar_view "h-10 w-10"
        ; div
            [class' "w-full"]
            [ h3
                [ class'
                    "mr-4 inline-block text-4xl font-bold text-contrast-light \
                     dark:text-contrast-dark" ]
                [text room##name]
            ; topic_view ]
        ; room_dropdown ]
  in
  (* Js.log events ; *)
  (* Js.log model.timelines; *)
  div ~unique:"chat"
    [class' "flex h-full flex-col relative"]
    ( [display_modal model room; leave_room_modal room; room_header]
    @ display_if_loaded (fun timeline ->
          [delete_message_modal timeline; coming_soon_modal]
          @ dispatch_display model timeline room ) )
