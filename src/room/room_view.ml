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

let modal ~room_modal ~title' content' =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  Vdom.fullnode "" "dialog" "" ""
    [ id (Room_modals.modal_to_id room_modal)
    ; class'
        "overflow-hidden rounded-xl border-2 border-contrast-light \
         bg-dominant-soft-light text-contrast-light dark:border-contrast-dark \
         dark:bg-dominant-soft-dark dark:text-contrast-dark" ]
    ( div
        [class' "flex justify-between"]
        [ h3 [class' "m-4 text-center text-xl font-bold"] [text title']
        ; button
            [ class' "float-right m-4 cursor-pointer"
            ; Icons.aria_label "Close"
            ; title "Close"
            ; Tea.Html.Events.onClick (closeModal room_modal) ]
            [Icons.icon "close"] ]
    :: content' )

let confirm_modal ~room_modal ~title' ~body' ?confirm_msg ~confirm_text () =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let content' =
    [ p [class' "m-4"] [text body']
    ; div
        [class' "mb-4 flex justify-around gap-4"]
        [ Components.button_link ~msg:(closeModal room_modal)
            ~classes:
              "cursor-pointer rounded-lg border-2 bg-dominant-light px-4 py-2 \
               font-bold shadow hover:bg-dominant-soft-light hover:shadow-md \
               dark:bg-dominant-soft-dark dark:hover:bg-dominant-dark"
            "Cancel"
        ; Components.button_link ?msg:confirm_msg
            ~classes:
              "cursor-pointer rounded-lg border-2 bg-contrast-light px-4 py-2 \
               font-bold text-dominant-soft-light shadow \
               hover:bg-dominant-light hover:text-contrast-light \
               hover:shadow-md dark:bg-contrast-dark \
               dark:text-dominant-soft-dark dark:hover:bg-dominant-dark \
               dark:hover:text-contrast-dark"
            confirm_text ] ]
  in
  modal ~room_modal ~title' content'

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
  let content' = [ul [class' ""] other_buttons] in
  modal ~room_modal:SelectNewDisplay ~title':"Change display" content'

let coming_soon_modal =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let content' =
    [ p
        [class' "m-4"]
        [text "This feature is not implemented yet, try again later!"] ]
  in
  modal ~room_modal:ComingSoon ~title':"Coming soon" content'

let leave_room_modal room =
  confirm_modal ~room_modal:ConfirmLeaveRoom ~title':"Leave room"
    ~body':("Are you sure you want to leave " ^ room##name ^ " ?")
    ~confirm_msg:leaveRoom ~confirm_text:"Leave" ()

let delete_message_modal confirm_delete_message =
  let msg =
    match confirm_delete_message with
    | None ->
        None
    | Some event ->
        Some (redactMessage event)
  in
  confirm_modal ~room_modal:ConfirmDeleteMessage ~title':"Delete message"
    ~body':"Are you sure you want to delete this message ?" ?confirm_msg:msg
    ~confirm_text:"Delete" ()

let room_settings_modal (_model : Room.model) (room : Matrix.room) =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let topic_element =
    let live_timeline = room##getLiveTimeline () in
    let live_state = live_timeline##getState "f" in
    match live_state |> Js.Undefined.toOption with
    | None ->
        span [class' "ml-1 italic"] [text "No topic set."]
    | Some state -> (
        let topic_events = state##getStateEvents "m.room.topic" in
        match Belt.Array.get topic_events 0 with
        | None ->
            span [class' "ml-1 italic"] [text "No topic set."]
        | Some topic_event -> (
            let topic_content = topic_event##getContent () in
            let parsed_content =
              Matrix_sdk.Content_helpers.parse_topic_content topic_content
            in
            match parsed_content##html |> Js.Undefined.toOption with
            | None ->
                span [class' "ml-1"] [text parsed_content##text]
            | Some s ->
                span [class' "ml-1"; Vdom.prop "innerHTML" s] [] ) )
  in
  let content' =
    [ div
        [class' "m-4 flex flex-col space-y-2"]
        [ div
            [class' "mb-2"]
            [ strong [class' "font-semibold"] [text "Room Name: "]
            ; span [class' "ml-1"] [text room##name] ]
        ; div
            [class' "mb-2"]
            [ strong [class' "font-semibold"] [text "Room ID: "]
            ; span [class' "ml-1"] [text room##roomId] ]
        ; div
            [class' "mb-2"]
            [strong [class' "font-semibold"] [text "Topic: "]; topic_element]
          (* ; div
            [class' "mb-2"]
            [ strong [class' "font-semibold"] [text "Members: "]
            ; span
                [class' "ml-1"]
                [text (string_of_int room##joinedMembersCount)] ] *)
        ]
    ; hr [class' "my-4"] []
    ; h4 [class' "text-lg font-semibold mb-2"] [text "Settings"]
    ; p
        [class' "text-sm text-contrast-light/70 dark:text-contrast-dark/70"]
        [text "More settings coming soon."] ]
  in
  modal ~room_modal:RoomSettingsModal ~title':"Room Info & Settings" content'

let events_for_index room timeline_window =
  match timeline_window##getEvents () with
  | [||] ->
      (room##getLiveTimeline ())##getEvents ()
  | e ->
      e

let dispatch_display_index (model : Room.model) timeline room =
  let events =
    events_for_index room timeline.Timeline.timeline_window
    |> Timeline.filter_displayable
  in
  (* Js.log @@ Belt.Array.map events (fun e -> e##getContent ()); *)
  match model.display with
  | Matrix.Chat ->
      Chat_index_view.view timeline room events
  | Media ->
      Media_index_view.view timeline room events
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
              ( "mr-2 inline-block rounded-full border-2 \
                 border-dominant-soft-light object-cover \
                 dark:border-dominant-soft-dark " ^ classes )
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
              "text-contrast-light/50 italic dark:text-contrast-dark/50"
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
        [ Components.button_link
            ~msg:(showModal RoomSettingsModal)
            ~icon:"info" "Room Info & Settings"
        ; Components.button_link
            ~msg:(showModal SelectNewDisplay)
            ~icon:"eye" "Change display"
        ; Components.button_link
            ~msg:(showModal ConfirmLeaveRoom)
            ~icon:"sign-out" "Leave room" ]
      ~button_icon:"room-menu" ~button_label:"More"
  in
  let spinner_view =
    div
      [class' "flex h-full place-content-center items-center"]
      [ span
          [ id "room-loading-spinner"
          ; class'
              "h-32 w-32 animate-spin rounded-full border-8 \
               border-contrast-light border-b-beware-orange! \
               dark:border-contrast-dark" ]
          [] ]
  in
  (* Js.log model.current_event; *)
  (* Js.log model.timelines; *)
  let maybe_timeline = get_current_timeline model in
  let display_if_loaded display_callback =
    (* Js.log maybe_timeline; *)
    match maybe_timeline with
    (* | Some ({status= Loaded; id; _} as timeline) -> *)
    | Some ({id; timeline_window; _} as timeline)
      when events_for_index room timeline_window |> Belt.Array.length != 0 ->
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
             pt-4 pb-2 dark:border-dominant-soft-dark" ]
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
            "mx-4 flex items-center justify-between border-dominant-soft-light \
             bg-linear-to-b from-inherit to-transparent pt-4 pb-2 \
             dark:border-dominant-soft-dark" ]
        [ div
            [class' "w-full"]
            [ div
                [ class'
                    "mb-2 flex flex-row justify-between text-contrast-light \
                     dark:text-contrast-dark" ]
                [ div
                    [class' "inline-block text-4xl font-bold "]
                    [avatar_view "h-10 w-10"; text room##name]
                ; room_dropdown ]
            ; label
                [class' "relative"]
                [ input' [type' "checkbox"; class' "peer hidden"] []
                ; div
                    [ class'
                        "max-h-6 cursor-pointer truncate overflow-hidden \
                         transition-all duration-500 ease-in-out \
                         peer-checked:max-h-96 peer-checked:whitespace-normal"
                    ]
                    [topic_view] ] ] ]
  in
  (* Js.log events ; *)
  (* Js.log model.timelines; *)
  div ~unique:room##roomId
    [class' "relative flex h-full flex-col"]
    ( [ display_modal model room
      ; leave_room_modal room
      ; delete_message_modal model.confirm_delete_message
      ; coming_soon_modal
      ; room_settings_modal model room
      ; room_header ]
    @ display_if_loaded (fun timeline -> dispatch_display model timeline room)
    )
