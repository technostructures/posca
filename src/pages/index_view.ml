open Tea.Html
open Tea.Html.Attributes

let title_view () =
  h1 [class' "py-4 text-3xl font-semibold"] [text (T.index_title ())]

let description_view () =
  section []
    [ p
        [ class'
            "border-t-2 border-dominant-soft-light px-2 py-4 \
             dark:border-dominant-soft-dark" ]
        [text (T.index_description_posca ())]
    ; p [class' "px-2 pb-4"] [text (T.index_description_communities ())]
    ; p [class' "px-2 pb-4"] [text (T.index_description_autonomous ())]
    ; p
        [class' "px-2"]
        [ text (T.index_built_on_prefix () ^ " ")
        ; a [href "https://matrix.org"; class' "underline"] [text "Matrix"]
        ; text (T.index_built_on_suffix ()) ] ]

let links_view () =
  section
    [ class'
        "mt-4 flex flex-col items-center justify-between gap-4 border-t-2 \
         border-dominant-soft-light pt-4 pb-4 md:flex-row \
         dark:border-dominant-soft-dark" ]
    [ p
        [ class'
            "group flex flex-col items-center gap-4 mix-blend-luminosity \
             hover:mix-blend-normal md:flex-row" ]
        [ a
            [href "https://technostructures.org"; target "_blank"]
            [ Icons.icon ~class':"inline-block h-15! w-15!"
                "technostructures-cube" ]
        ; a
            [ href "https://technostructures.org"
            ; class' "underline opacity-70 group-hover:opacity-100" ]
            [text (T.index_ts_project ())] ]
    ; p
        [class' "text-center"]
        [ a
            [ href "https://technostructures.org/en/projects/posca/"
            ; target "_blank"
            ; class' "underline opacity-70 hover:opacity-100" ]
            [text (T.index_presentation ())]
        ; text {js| · |js}
        ; a
            [ href "https://gitlab.com/technostructures/posca/posca/"
            ; target "_blank"
            ; class' "underline opacity-70 hover:opacity-100" ]
            [text (T.index_code ())]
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
