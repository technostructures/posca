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
            T.display_as_default {display_type= display_to_string display}
          else T.display_as {display_type= display_to_string display}
        in
        li
          [class' classes]
          [ Components.button_link ~classes:"justify-center" ~msg
              ~icon:(display_to_icon display) text ] )
  in
  let content' = [ul [class' ""] other_buttons] in
  modal ~room_modal:SelectNewDisplay ~title':(T.change_display ()) content'

let coming_soon_modal =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let content' = [p [class' "m-4"] [text (T.coming_soon_message ())]] in
  modal ~room_modal:ComingSoon ~title':(T.coming_soon ()) content'

let leave_room_modal room =
  confirm_modal ~room_modal:ConfirmLeaveRoom ~title':(T.leave_room ())
    ~body':(T.leave_room_confirm {room= room##name})
    ~confirm_msg:leaveRoom ~confirm_text:(T.leave ()) ()

let delete_message_modal confirm_delete_message =
  let msg =
    match confirm_delete_message with
    | None ->
        None
    | Some event ->
        Some (redactMessage event)
  in
  confirm_modal ~room_modal:ConfirmDeleteMessage ~title':(T.delete_message ())
    ~body':(T.delete_message_confirm ())
    ?confirm_msg:msg ~confirm_text:(T.delete ()) ()

let invite_user_modal model =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let open Tea.Html.Events in
  let valid_user_id =
    User_directory.validate_user_id model.user_directory.invite_user_id
  in
  let btn_classes =
    "rounded-lg border-2 cursor-pointer bg-dominant-light px-4 py-2 font-bold \
     shadow "
  in
  modal ~room_modal:Room_modals.InviteUser ~title':(T.invite_user ())
    [ User_directory.view model.user_directory |> Vdom.map userDirectoryMsg
    ; div
        [class' "mb-4 flex justify-around"]
        [ button
            [ class'
                ( btn_classes
                ^ "bg-dominant-light hover:bg-dominant-soft-light \
                   dark:bg-dominant-soft-dark dark:hover:bg-dominant-dark " )
            ; onClick (closeModal Room_modals.InviteUser) ]
            [text (T.cancel ())]
        ; button
            [ class'
                ( btn_classes
                ^ "bg-contrast-light enabled:hover:bg-dominant-soft-light \
                   enabled:hover:text-contrast-light \
                   disabled:cursor-not-allowed disabled:opacity-50 \
                   dark:bg-contrast-dark dark:text-dominant-soft-dark \
                   dark:enabled:hover:bg-dominant-dark \
                   dark:enabled:hover:text-contrast-dark" )
            ; disabled (not valid_user_id)
            ; onClick sendInvite ]
            [text (T.invite ())] ] ]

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

let invited_view room =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let btn_classes =
    "cursor-pointer rounded-lg border-2 bg-contrast-light px-4 py-2 font-bold \
     text-dominant-soft-light shadow hover:bg-dominant-light \
     hover:text-contrast-light hover:shadow-md dark:bg-contrast-dark \
     dark:text-dominant-soft-dark dark:hover:bg-dominant-dark \
     dark:hover:text-contrast-dark"
  in
  let invite_sender =
    room##getMember room##myUserId
    |> Js.Nullable.toOption
    |. Belt.Option.flatMap (fun room_member ->
           Js.Undefined.toOption room_member##events##member )
    |. Belt.Option.map (fun member_event -> member_event##getSender ())
    |. Belt.Option.flatMap (fun sender_id ->
           room##getMember sender_id |> Js.Nullable.toOption )
  in
  let inviter_section =
    match invite_sender with
    | None ->
        noNode
    | Some member ->
        div []
          [ p
              [class' "text-center"]
              [text (T.invited_by () ^ " "); span [class' "font-bold"] []]
          ; div
              [class' "flex flex-row items-center"]
              [ Components.Avatar.circle ~classes:"mr-2" ~size:Medium
                  (RoomMember member)
              ; div []
                  [ div [class' "text-xl font-bold"] [text member##name]
                  ; div
                      [ class'
                          "text-base text-contrast-light/50 italic \
                           dark:text-contrast-dark/50" ]
                      [text member##userId] ] ] ]
  in
  div
    [class' "flex h-full items-center justify-center py-16"]
    [ div
        [ class'
            "mx-4 flex max-w-md flex-col gap-8 overflow-hidden rounded-xl \
             border-2 border-contrast-light bg-dominant-soft-light p-4 \
             dark:border-contrast-dark dark:bg-dominant-soft-dark" ]
        [ h3
            [class' "text-center text-xl font-bold"]
            [text (T.room_invitation ())]
        ; inviter_section
        ; div
            [class' "flex justify-around"]
            [ Components.button_link ~msg:JoinRoom ~classes:btn_classes
                (T.join_room ())
            ; Components.button_link ~msg:LeaveRoom ~classes:btn_classes
                (T.decline ()) ] ] ]

let view model room =
  (* let () = Js.log model.events in *)
  let open Tea.Html in
  let open Tea.Html.Attributes in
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
              "overflow-hidden text-ellipsis text-contrast-light/50 italic \
               dark:text-contrast-dark/50"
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
            ~msg:(showModal SelectNewDisplay)
            ~icon:"eye" (T.change_display ())
        ; Components.button_link ~msg:(showModal InviteUser) ~icon:"plus"
            (T.invite_user ())
        ; Components.button_link
            ~msg:(showModal ConfirmLeaveRoom)
            ~icon:"sign-out" (T.leave_room ()) ]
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
            "arrow-left" (T.back_to_room ())
        ; Components.Avatar.circle ~classes:"mr-2" ~size:Medium (Room room)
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
                    [class' "flex flex-row text-4xl font-bold "]
                    [ Components.Avatar.circle ~classes:"mr-2" ~size:Large
                        (Room room)
                    ; text room##name ]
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
  let content =
    if Matrix.get_my_membership room = Invite then [invited_view room]
    else
      display_if_loaded (fun timeline -> dispatch_display model timeline room)
  in
  div ~unique:room##roomId
    [class' "relative flex h-full flex-col"]
    ( [ display_modal model room
      ; leave_room_modal room
      ; delete_message_modal model.confirm_delete_message
      ; coming_soon_modal
      ; invite_user_modal model
      ; room_header ]
    @ content )
