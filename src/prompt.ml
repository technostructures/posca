let view question buttons =
  let open Tea.Html in
  div
    [class' "dark:bg-dominant-dark dark:text-cardboard-gray top-8 left-8"]
    [ div
        [class' "mx-auto w-fit"]
        [ p []
            [ text question
            ; buttons
              (* ; Components.rpill_button  *)
              (* ; button [] [text "Cancel"] *) ] ] ]
