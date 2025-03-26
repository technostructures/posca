open Tea.Html
open Tea.Html.Attributes

let title_view () =
  h1
    [class' "py-4 text-3xl font-semibold"]
    [text "A social network for communities"]

let description_view () =
  section []
    [ p
        [ class'
            "border-t-2 border-dominant-soft-light px-2 py-4 \
             dark:border-dominant-soft-dark" ]
        [ text
            "Posca is a social network that offers a new communication \
             approach." ]
    ; p
        [class' "px-2 pb-4"]
        [ text
            "Communities can decide themselves of the shape of their space. \
             Chat? Forum? Microblogging? Media sharing? All of them? The \
             community decides." ]
    ; p
        [class' "px-2 pb-4"]
        [text "They are also autonomous in moderation decisions."]
    ; p
        [class' "px-2"]
        [ text "Built on top of "
        ; a [href "https://matrix.org"; class' "underline"] [text "Matrix"]
        ; text ", it is decentralized and (soon) encrypted." ] ]

let links_view () =
  section
    [ class'
        "flex flex-col md:flex-row justify-between items-center mt-4 pb-4 \
         gap-4 border-t-2 pt-4 border-dominant-soft-light \
         dark:border-dominant-soft-dark" ]
    [ p
        [ class'
            "group flex flex-col md:flex-row items-center gap-4 \
             mix-blend-luminosity hover:mix-blend-normal" ]
        [ a
            [href "https://technostructures.org"; target "_blank"]
            [ Icons.icon ~class':"inline-block h-15! w-15!"
                "technostructures-cube" ]
        ; a
            [ href "https://technostructures.org"
            ; class' "underline opacity-70 group-hover:opacity-100" ]
            [text "A Technostructures project"] ]
    ; p
        [class' "text-center"]
        [ a
            [ href "https://technostructures.org/en/projects/posca/"
            ; target "_blank"
            ; class' "underline opacity-70 hover:opacity-100" ]
            [text "Presentation"]
        ; text {js| · |js}
        ; a
            [ href "https://gitlab.com/technostructures/posca/posca/"
            ; target "_blank"
            ; class' "underline opacity-70 hover:opacity-100" ]
            [text "Code"]
        ; text {js| · |js}
        ; a
            [ href "https://matrix.to/#/#posca:matrix.asso-fare.fr"
            ; target "_blank"
            ; class' "underline opacity-70 hover:opacity-100" ]
            [text "Matrix"] ] ]

let view _model =
  div
    [class' "flex h-full items-center justify-center overflow-y-scroll"]
    [ div
        [class' "max-h-full max-w-3xl p-4 text-lg"]
        [ title_view ()
        ; description_view ()
        ; ( if Auth.is_logged_in () then
              div
                [class' "mt-4 justify-between md:flex"]
                [Help.filters_section (); Help.room_type_section ()]
            else noNode )
        ; links_view () ] ]
