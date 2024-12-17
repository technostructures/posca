open Subroom

let thread_preview room event =
  let matrix_event = event.Event.event in
  let open Tea.Html in
  let open Tea.Html.Attributes in
  match Matrix.parse_message matrix_event with
  | Text (Body body) ->
      noNode
  | Text (FormattedBody formatted_body) ->
      noNode
  | Image image_params ->
      let event_id = matrix_event##getId () in
      let img_tag =
        Router.link ~key:event_id goTo
          (Room (Id room##roomId, Some event_id))
          [ Matrix.image_to_html
              ~classes:"max-h-full min-w-full object-cover align-bottom"
              image_params ]
      in
      let sender_before =
        Common_view.message_card_sender ~additional_classes:"flex p-4 md:hidden"
          room event
      in
      let sender_over =
        Common_view.message_card_sender
          ~additional_classes:
            "message-sender absolute left-0 top-0 hidden w-full flex-wrap \
             bg-dominant-dark/50 p-2 opacity-0 transition-opacity duration-300 \
             group-hover:opacity-100 md:flex"
          ~large:false room event
      in
      let pills_over =
        div
          [ class'
              "absolute bottom-2 hidden w-full justify-around opacity-0 \
               transition-opacity duration-300 group-hover:opacity-100 md:flex"
          ]
          [ Common_view.replies_count_view room event
          ; Common_view.likes_count_view room event ]
      in
      let pills_after =
        div
          [class' "flex justify-around p-2 md:hidden"]
          [ Common_view.replies_count_view ~invert_colors:true room event
          ; Common_view.likes_count_view ~invert_colors:true room event ]
      in
      div
        ~unique:(matrix_event##getId ())
        [class' "flex grow flex-col"]
        [ sender_before
        ; div
            [ class' "group relative grow md:m-2 md:h-[30vh]"
            ; id (matrix_event##getId ()) ]
            [img_tag; sender_over; pills_over]
        ; pills_after ]
  | Video video_params ->
      let event_id = matrix_event##getId () in
      let video_tag =
        Router.link ~key:event_id goTo
          (Room (Id room##roomId, Some event_id))
          [ Matrix.video_to_html
              ~classes:"max-h-full min-w-full object-cover align-bottom"
              video_params ]
      in
      (* let from_tag =
           span
             [ class'
                 "message-sender absolute right-2 top-2 opacity-0 \
                  transition-opacity duration-300 group-hover:opacity-100" ]
             [ text "from "
             ; span [class' "font-bold"] [text matrix_event##sender##rawDisplayName]
             ]
         in *)
      div
        ~unique:(matrix_event##getId ())
        [class' "grow flex flex-col"]
        [ div
            [ class' "group relative md:m-2 md:h-[30vh] grow"
            ; id (matrix_event##getId ()) ]
            [video_tag]
          (* what do we do with the pill? [video_tag; pills_over]
             ; pills_under ] *) ]

let new_reply_area event key current_input =
  let open Tea.Html in
  div []
    [ textarea
        [ class'
            "mt-4 h-10 w-10/12 rounded-2xl border bg-cardboard-gray \
             dark:bg-dominant-dark dark:text-cardboard-gray"
        ; value current_input
        ; Html.on_ctrl_enter @@ eventMsg event (Event.sendReply true)
        ; onInput ~key (fun text -> eventMsg event (Event.saveReply text)) ]
        [text ""]
    ; button ~key
        [ class'
            "w-1/16 float-right mt-4 h-10 cursor-pointer rounded-2xl border \
             px-4 py-0"
        ; type' "submit"
        ; onClick @@ eventMsg event (Event.sendReply true) ]
        [text "Send"] ]

let rec comment_view model room event parent is_indented left right =
  let open Tea.Html in
  let matrix_event = event.Event.event in
  let event_id = matrix_event##getId () in
  (* Js.log @@ Matrix.likes room event_id ; *)
  (* let () = Js.log matrix_event in *)
  (* Js.log @@ message_body matrix_event ; *)
  (* Js.log @@ matrix_event##getRelation () ; *)
  (* let message_display = *)
  (*   Printf.sprintf *)
  (*     "<%s> %s" *)
  (*     matrix_event##sender##rawDisplayName *)
  (*     matrix_event##event##content##body *)
  (* in *)
  let is_focused = match event.show_children with All -> true | _ -> false in
  let shows_children =
    match event.show_children with None -> false | _ -> true
  in
  let message_card =
    let message_body_view =
      div []
        [ a ~key:event_id
            [class' "cursor-pointer"; onClick @@ focus event_id parent]
            [Common_view.message_body matrix_event] ]
    in
    let reply_box =
      if event.show_reply_box && room##maySendMessage () then
        new_reply_area event.event event_id event.new_reply
      else noNode
    in
    div
      [ classList
          [ ("grow p-5", true)
          ; ("cut-corners bg-dominant-soft-dark", not is_focused)
          ; ( "cut-corners-borders border-contrast-dark bg-dominant-dark"
            , is_focused )
          ; ("ml-5", (not is_indented) && left = noNode)
          ; ("mr-5", (not is_indented) && right = noNode) ] ]
      (* [class' "min-w-full rounded-2xl bg-dominant-soft-dark"] *)
      [ div
          [class' "flex flex-col grow"]
          [ Common_view.message_card_sender room event
          ; message_body_view
          ; div
              [class' "my-auto flex justify-around"]
              [ Common_view.replies_count_view room event
              ; Common_view.likes_count_view room event ] ]
      ; reply_box ]
  in
  let replies_view =
    let maybe_sibling_button icon index =
      match Belt.Array.get event.children index with
      | Some e ->
          div
            [class' "flex w-5 flex-row items-center"]
            [ a ~key:event_id
                [ class' "cursor-pointer"
                ; onClick @@ eventMsg event.event (Event.showChild index) ]
                [Icons.icon ~class':"h-5 w-5" icon] ]
      | None ->
          noNode
    in
    match event.show_children with
    | None ->
        noNode
    | One index -> (
      match Belt.Array.get event.children index with
      | Some e ->
          div []
            [ comment_view model room e (Some event_id) false
                (maybe_sibling_button "chevron-left" (index - 1))
                (maybe_sibling_button "chevron-right" (index + 1)) ]
      | None ->
          noNode )
    | All ->
        div
          [class' "ml-14 mr-5"]
          ( Belt.Array.map event.children (fun child ->
                (* comment_view child |> Vdom.map (eventMsg child.event) ) *)
                comment_view model room child (Some event_id) true noNode noNode )
          |> Belt.List.fromArray )
  in
  div []
    [ div
        (* ~key:(matrix_event##getId ()) *)
        [ classList
            [ ("mx-auto max-w-screen-md", true)
            ; ("relative my-20 block", event.level = 0)
            ; ( "before:absolute before:bottom-0 before:left-6 before:top-5 \
                 before:border-l-2"
              , event.level = 0 && shows_children
                && Belt.Array.length event.children != 0 )
            ; ( "before:absolute before:left-[25px] before:mt-8 before:h-0 \
                 before:w-0 before:border-y-[8px] before:border-l-[8px] \
                 before:border-y-[transparent] before:border-l-contrast-dark"
              , is_indented )
            ; ("my-5 block", event.level != 0) ]
        ; id event_id ]
        [ div [class' "flex flex-row items-stretch"] [left; message_card; right]
        ; replies_view ] ]

let thread_view (model : Room.model) room events current_event =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  let root_event = events.(0) in
  let matrix_event = root_event.Event.event in
  Js.log "parsing event" ;
  match Matrix.parse_message matrix_event with
  | Text (Body body) ->
      div []
        [ text
            "Thread is not an image thread, use another display mode to see it."
        ]
  | Text (FormattedBody formatted_body) ->
      div []
        [ text
            "Thread is not an image thread, use another display mode to see it."
        ]
  | Image image_params ->
      let event_id = matrix_event##getId () in
      let img_tag =
        Matrix.image_to_html ~classes:"max-h-full max-w-full" ~width:None
          ~height:None ~resize_method:None image_params
      in
      (* let from_tag = *)
      (*   span *)
      (*     [ class' *)
      (* "message-sender \ *) (* absolute right-2 top-2
         opacity-0          transition-opacity duration-300 group-hover:opacity-100" ] *)
      (*     [ text "from " *)
      (*     ; span [class' "font-bold"] [text matrix_event##sender##rawDisplayName] *)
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
          root_event.children
          |. Belt.Array.map (fun event ->
                 (* comment_view event |> Vdom.map (eventMsg event.Event.event) ) *)
                 Common_view.tree_of_cards ~large:false model room event None
                   false noNode noNode )
          |> Belt.List.fromArray
        in
        div [class' ""] message_list
      in
      let sender_before =
        Common_view.message_card_sender ~additional_classes:"flex p-4 md:hidden"
          room root_event
      in
      div
        ~unique:(matrix_event##getId ())
        [class' "flex grow flex-col overflow-auto md:flex-row"]
        [ sender_before
        ; div
            [ class' "mb-4 flex grow items-center justify-center"
            ; id (matrix_event##getId ()) ]
            [img_tag]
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
                    model room root_event
                ; comments_part ] ] ]
  | Video video_params ->
      let event_id = matrix_event##getId () in
      let video_tag =
        Matrix.video_to_html ~classes:"max-h-full max-w-full" ~width:None
          ~height:None ~resize_method:None video_params
      in
      let event_id = matrix_event##getId () in
      (* let from_tag = *)
      (*   span *)
      (*     [ class' *)
      (* "message-sender absolute right-2 top-2 opacity-0 \ *)
         (*          transition-opacity duration-300 group-hover:opacity-100" ] *)
      (*     [ text "from " *)
      (*     ; span [class' "font-bold"] [text matrix_event##sender##rawDisplayName] *)
      (*     ] *)
      (* in *)
      let pills_under =
        div
          [class' "hidden justify-around md:flex"]
          [ Common_view.replies_count_view ~invert_colors:true room root_event
          ; Common_view.likes_count_view ~invert_colors:true room root_event ]
      in
      let comments_part =
        let message_list =
          root_event.children
          |. Belt.Array.map (fun event ->
                 (* comment_view event |> Vdom.map (eventMsg event.Event.event) ) *)
                 comment_view model room event None false noNode noNode )
          |> Belt.List.fromArray
        in
        div [class' ""] message_list
      in
      div
        ~unique:(matrix_event##getId ())
        [class' "grow flex overflow-hidden"]
        [ div
            [ class' "grow flex items-center justify-center"
            ; id (matrix_event##getId ()) ]
            [video_tag]
          (* bg-dominant-soft-dark *)
        ; div
            [class' ""]
            [ div
                [class' "overflow-y-auto max-h-full"]
                [ Common_view.message_card_sender room root_event
                ; pills_under
                ; Common_view.thread_buttons
                    ~additional_classes:
                      "!float-none !top-0 !left-8 justify-center \
                       bg-dominant-dark z-50 py-2"
                    model room root_event
                ; comments_part ] ] ]

let view (model : Room.model) subroom room events =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  match model.current_event with
  | None ->
      Js.log "loading msg list" ;
      let message_list =
        events |. Belt.Array.map (thread_preview room) |> Belt.List.fromArray
      in
      [ div
          ~unique:(room##roomId ^ "media")
          [ id "message-grid"
          ; class' "flex flex-wrap overflow-y-scroll"
          ; Scroll.on_scroll scrolled ]
          (message_list @ [div [class' "grow-[10]"] []]) ]
  | Some event ->
      [thread_view model room events event]
