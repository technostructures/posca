open Tea.Html
open Tea.Html.Attributes

let title_view () =
  h1
    [class' "text-3xl font-semibold py-4"]
    [text "A social network for communities"]

let description_view () =
  section []
    [ p
        [ class'
            "py-4 px-2 border-t-2 border-dominant-soft-light \
             dark:border-dominant-soft-dark" ]
        [ text
            "Posca is a social network that offers a new communication \
             approach." ]
    ; p
        [class' "pb-4 px-2"]
        [ text
            "Communities can decide themselves of the shape of their space. \
             Chat? Forum? Microblogging? Media sharing? All of them? The \
             community decides." ]
    ; p
        [class' "pb-4 px-2"]
        [text "They are also autonomous in moderation decisions."]
    ; p
        [class' "px-2"]
        [ text "Built on top of "
        ; a [href "https://matrix.org"; class' "underline"] [text "Matrix"]
        ; text ", it is decentralized and (soon) encrypted." ] ]

let view _model =
  div
    [ id "welcome-page"
    ; class' "h-full overflow-y-scroll flex items-center justify-center" ]
    [ div
        [class' "text-lg max-w-3xl p-4 max-h-full"]
        [ title_view ()
        ; description_view ()
        ; ( if Auth.is_logged_in () then
              div
                [class' "mt-4 md:flex justify-between"]
                [Help.filters_section (); Help.room_type_section ()]
            else noNode ) ] ]
