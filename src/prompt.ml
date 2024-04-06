let view question buttons =
  let open Tea.Html in
  let open Tea.Html.Attributes in
  div
    [class' "left-8 top-8 dark:bg-dominant-dark dark:text-cardboard-gray"]
    [ div
        [class' "mx-auto w-fit"]
        [ p []
            [ text question
            ; buttons
              (* ; Components.rpill_button  *)
              (* ; button [] [text "Cancel"] *) ] ] ]
