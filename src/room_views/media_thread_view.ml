open Timeline
open Tea.Html
open Tea.Html.Attributes

let pills_after_view room root_event =
  div
    [class' "md:mt-4 hidden justify-end gap-8 px-5 md:flex"]
    [ Common_view.replies_count_view ~invert_colors:true room root_event
    ; Common_view.likes_count_view ~invert_colors:true room root_event ]

let comments_part_view model room timeline root_event =
  let message_list =
    Belt.Set.String.toArray (Event.get_state root_event).children
    |. Belt.Array.keepMap (fun child_id ->
           room##findEventById child_id |> Js.Undefined.toOption )
    |> Event.sort
    |. Belt.Array.map (fun event ->
           Common_view.tree_of_cards ~large:false ~timeline ~model ~room ~event
             ~on_click:(fun room event ->
               goTo @@ Room (Id room##roomId, Some (event##getId ())) )
             () )
    |> Belt.List.fromArray
  in
  div
    ( class' ""
    :: Scroll.scrolled_element_props
         (room##roomId ^ root_event##getId ())
         timeline.scroll scrolled )
    message_list

let sender_before_view room root_event =
  let sender_before_custom_layout room event ~avatar_view ~user_name_view
      ~user_id_view ~large ~additional_classes =
    Common_view.card_sender_layout
      ~container_class:
        "@container z-40 flex w-full md:items-start justify-between md:gap-4"
      ~right_container_class:
        "flex flex-wrap w-1/3 justify-end @min-[350px]:gap-2" room event
      ~avatar_view ~user_name_view ~user_id_view ~large ~additional_classes
  in
  div
    [class' "flex p-4 w-full lg:hidden "]
    [ Common_view.message_card_sender room root_event
        ~layout:sender_before_custom_layout ]

let media_thread_view model room timeline root_event current_event media_tag =
  let state = Event.get_state root_event in
  let reply_box =
    if room##maySendMessage () && state.reply_editor.state != Closed then
      Common_view.message_card_reply_box root_event state
    else noNode
  in
  div
    ~unique:(root_event##getId ())
    [class' "flex grow flex-col overflow-x-hidden overflow-y-auto lg:flex-row"]
    [ sender_before_view room root_event
    ; div
        [ class'
            "min-w-2/5 md:m-4 md:max-h-full flex grow items-center \
             justify-center relative"
        ; id (root_event##getId ()) ]
        [media_tag]
    ; div
        [class' ""]
        [ div
            [class' "max-h-full overflow-y-auto overflow-x-hidden xl:w-[500px]"]
            [ div
                [class' "flex"]
                [ Common_view.message_card_sender
                    ~layout:Common_view.sender_media_layout
                    ~additional_classes:
                      "m-4 hidden lg:block lg:flex lg:justify-between" room
                    root_event
                  (* ; Common_view.message_dropdown "mt-6 hidden md:block" *) ]
            ; pills_after_view room root_event
            ; reply_box
            ; Common_view.thread_buttons
                ~additional_classes:
                  "bg-transparent !left-8 !top-0 z-50 !float-none \
                   justify-center py-2 "
                room current_event
            ; comments_part_view model room timeline root_event ] ] ]

let thread_view (model : Room.model) room timeline root_event current_event =
  let media_tag =
    match Matrix_event.parse_message root_event with
    | Redacted ->
        div
          [ class'
              "flex flex-row items-center text-contrast-light/50 \
               dark:text-contrast-dark/50" ]
          [Icons.icon "trash"; span [class' "ml-2"] [text "Message deleted"]]
    | Text _ ->
        div []
          [ text
              "Thread is not an image thread, use another display mode to see \
               it." ]
    | Image image_params ->
        Media_components.image_to_html
          ~classes:"max-h-full max-w-full shadow-md" ~width:None ~height:None
          ~resize_method:None image_params
    | Video video_params ->
        Media_components.video_to_html
          ~classes:"md:absolute top-0 left-0 w-full h-full max-h-[80vh]"
          ~autoplay_enabled:true ~controls_enabled:true video_params
    | Audio audio_params ->
        Media_components.audio_to_html ~classes:"w-full " ~autoplay_enabled:true
          audio_params
  in
  media_thread_view model room timeline root_event current_event media_tag

let view (model : Room.model) timeline room root_event current_event =
  [thread_view model room timeline root_event current_event]
