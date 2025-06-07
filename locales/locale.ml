external browser_language : string = "language" [@@mel.scope "navigator"]

let available = Js.Dict.fromArray [|("en", "English"); ("fr", {js|Français|js})|]

let get_browser_locale () =
  match Js.String.split ~sep:"-" browser_language with
  | [||] ->
      "en"
  | arr ->
      Array.get arr 0

let set_html_lang locale =
  let open Webapi.Dom in
  let document = Webapi.Dom.document in
  let html = Document.documentElement document in
  Element.setAttribute "lang" locale html

let lc =
  let browser_locale = get_browser_locale () in
  let default_locale =
    match Js.Dict.get available browser_locale with
    | Some _ ->
        browser_locale
    | None ->
        "en"
  in
  let () = set_html_lang default_locale in
  ref default_locale

let get = lc

let set new_lc =
  let () = set_html_lang new_lc in
  lc := new_lc
