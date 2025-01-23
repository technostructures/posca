let logged_in_index_view _model =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  div
    [ id "welcome-page"
    ; class' "h-full text-lg m-4 md:mx-auto md:p-16 max-w-3xl overflow-y-scroll"
    ]
    [ h1 [class' "text-3xl font-semibold py-4"] [text (T.content_welcome ())]
    ; section
        [class' "pb-4"]
        [ p
            [ class'
                "py-4 px-2 border-t-2 border-dominant-soft-light \
                 dark:border-dominant-soft-dark" ]
            [ text
                "Posca is a social network which offers a new communication \
                 approach. The central node of Posca is the communities which \
                 can decide themselves of the shape of their space. Chat? \
                 Forum? Microblogging? Image sharing? All of them? The \
                 community decides. They're also autonomous in the choice of \
                 the moderation rules and apply them." ]
        ; p
            [class' "px-2"]
            [text "On the top of all, Posca is decentralized and encrypted!"] ]
    ; div
        [class' "md:flex justify-between"]
        [Help.filters_section (); Help.room_type_section ()] ]

let logged_out_index_view _model =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  div
    [class' "mx-auto mt-16 max-w-prose"]
    [h3 [class' "text-center text-3xl"] [text (T.content_welcome ())]]

let view model =
  if Auth.is_logged_in () then logged_in_index_view model
  else logged_out_index_view model
