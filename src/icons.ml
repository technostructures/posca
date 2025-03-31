(* [%raw {|require.context('../../../node_modules/bytesize-icons/dist/icons', false, /\.svg$/)|}] *)

external register_icons : string = "virtual:svg-icons-register" [@@mel.module]

let ri = register_icons

let aria_label label = Vdom.attribute "" "aria-label" label

let icon ?(path = "") ?(prefix = "") ?(class' = "") name =
  let href = Printf.sprintf "%s#%sicon-%s" path prefix name in
  let open Vdom in
  fullnode "http://www.w3.org/2000/svg" "svg" "" ""
    [ attribute "" "class"
        ( "h-5 w-5 fill-neutral-soft-dark dark:fill-neutral-soft-light \
           select-none " ^ class' )
    ; attribute "" "aria-hidden" "true"
    ; attribute "" "focusable" "false" ]
    [ fullnode "http://www.w3.org/2000/svg" "use" "" ""
        [attribute "" "href" href]
        [] ]
