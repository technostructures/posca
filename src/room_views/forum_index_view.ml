open Timeline

let parse_post_content content =
  let regexp = [%re "/^#+ (.*?)\\n\\n(.*)/s"] in
  match Js.String.match_ ~regexp content with
  | Some [|_; Some title; Some body|] ->
      Some (title, body)
  | _ ->
      None

let filter_post event =
  let content = event##getContent () in
  match Js.Dict.get content "body" with
  | None ->
      None
  | Some body -> (
    match parse_post_content body with
    | Some (title, _body) ->
        Some (event, title)
    | None ->
        None )

let filter_posts events = Belt.Array.keepMap events filter_post

let send_box timeline room =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let open Tea.Html.Events in
  (* Js.log model.new_message; *)
  (* let (thread_title, thread_body) = match parse_post_content model.new_message with *)
  (* | None -> Js.log "NOT"; ("", "") *)
  (* | Some (t, b) -> (t, b) *)
  (* in *)
  if room##maySendMessage () && timeline.send_editor.state != Closed then
    div ~unique:room##roomId
      [ id "input-area"
      ; class' "m-t-2 relative bottom-0 flex max-h-3/4 shrink-0 p-4" ]
      [ button
          [ class' "absolute top-3 right-3"
          ; Icons.aria_label "Close"
          ; title "Close"
          ; onClick hideSendBox ]
          [Icons.icon "close"]
      ; div
          [ class'
              "flex flex-1 grow flex-col overflow-auto rounded-[18px] \
               text-contrast-light shadow-none outline-hidden \
               hover:border-contrast-light/50 focus:border-contrast-light/50 \
               focus-visible:border-contrast-light/50 dark:text-contrast-dark \
               dark:hover:border-contrast-dark/50 \
               dark:focus:border-contrast-dark/50 \
               dark:focus-visible:border-contrast-dark/50" ]
          [ textarea
              [ class'
                  "mb-2 h-12 min-h-12 w-full resize-none rounded-[18px] \
                   bg-dominant-soft-light px-4 py-2 text-xl font-semibold \
                   text-contrast-light shadow-none outline-hidden \
                   dark:bg-dominant-soft-dark dark:text-contrast-dark "
              ; value timeline.new_post_title
              ; Html.on_ctrl_enter (editorMsg Send)
              ; onInput ~key:room##roomId savePostTitle ]
              [text ""]
          ; Editor.view_inner ~border:true timeline.send_editor
            |> Vdom.map editorMsg ]
      ; button
          [class' "ml-4"; type' "submit"; onClick (editorMsg Send)]
          [Icons.icon ~class':"h-5 w-5" "send2"] ]
  else noNode

let get_latest_reply thread_root =
  thread_root##getThread ()
  |> Js.Undefined.toOption
  |. Belt.Option.flatMap (fun thread ->
         thread##replyToEvent |> Js.Undefined.toOption
         |. Belt.Option.flatMap Js.Nullable.toOption )
  |. Belt.Option.getWithDefault thread_root

let sort_threads_by_latest_reply threads =
  let () =
    Belt.SortArray.stableSortInPlaceBy threads (fun t1 t2 ->
        let e1 = t1 |> fst |> get_latest_reply in
        let e2 = t2 |> fst |> get_latest_reply in
        let _ = e1 = e2 in
        (* let e1_time = e1.event##getDate () |> Js.Date.getTime in *)
        (* let e2_time = e2.event##getDate () |> Js.Date.getTime in *)
        (* e1_time < e2_time *)
        (* let e1_time = e1.event##getDate () in *)
        (* let e2_time = e2.event##getDate () in *)
        [%raw {|e2.getDate() - e1.getDate()|}] )
  in
  threads

let thread_preview room ((event : Matrix.matrix_event), post_title) =
  let event_id = event##getId () in
  let open Tea.Html in
  let open Tea.Html.Attributes in
  (* Js.log event; *)
  tr
    [ class'
        "group border-b-4 border-dominant-light last:border-b-0 \
         dark:border-dominant-soft-dark" ]
    [ td
        [class' "w-full max-w-0 truncate py-4 text-2xl font-bold"]
        [ Router.link ~key:event_id goTo
            ~props:[title post_title]
            (Room (Id room##roomId, Some event_id))
            [text post_title] ]
    ; td
        [ class'
            "flex justify-center px-4 pt-4 whitespace-nowrap md:table-cell \
             md:pt-0" ]
        [Common_view.likes_count_view ~invert_colors:true room event]
    ; td
        [ class'
            "flex justify-center px-4 py-2 whitespace-nowrap md:table-cell \
             md:py-0" ]
        [Common_view.all_replies_count_view_thread ~invert_colors:true event]
    ; td
        [ class'
            "flex justify-center px-4 pb-4 text-center whitespace-nowrap \
             text-contrast-light/50 md:table-cell md:pb-0 \
             dark:text-contrast-dark/50" ]
        [Common_view.time_view room (get_latest_reply event) "" "italic"]
    ; td
        [class' ""]
        [ Common_view.message_actions_dropdown room event
            "group-hover:visible md:invisible md:mr-auto" ] ]

let view timeline room (events : Matrix.matrix_event array) =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  (* Js.log events; *)
  (* Js.log @@ (events |> filter_posts); *)
  let thread_list =
    events |> filter_posts |> sort_threads_by_latest_reply
    |. Belt.Array.map (thread_preview room)
    |> Belt.List.fromArray
  in
  [ div
      [class' "relative h-full"]
      [ Common_view.go_to_live_button room##roomId timeline.scroll `Up goToLive
          "top-8 right-8"
      ; div
          ~unique:(room##roomId ^ "forum")
          ( class'
              "absolute flex h-full w-full grow flex-wrap overflow-x-hidden \
               overflow-y-scroll"
          :: Scroll.scrolled_element_props room##roomId timeline.scroll scrolled
          )
          [ table
              [class' "mx-8 h-max w-full"]
              [ thead
                  [class' "sticky top-0 left-0"]
                  [ tr []
                      [ th
                          [class' "w-full"]
                          [ Components.button_link ~msg:ShowSendBox
                              ~classes:
                                "mt-8 mb-4 w-fit cursor-pointer rounded-lg \
                                 border border-2 border-contrast-light \
                                 bg-dominant-light px-8 py-2 \
                                 text-contrast-light shadow \
                                 hover:bg-dominant-soft-light hover:shadow-md \
                                 dark:border-contrast-dark \
                                 dark:bg-dominant-dark dark:text-contrast-dark \
                                 dark:hover:bg-dominant-soft-dark"
                              "New thread" ]
                      ; th [class' "whitespace-nowrap"] []
                      ; th [class' "whitespace-nowrap"] []
                      ; th [class' "whitespace-nowrap"] []
                      ; th [class' "whitespace-nowrap"] [] ] ]
              ; tbody [] thread_list ] ] ]
  ; send_box timeline room ]
