external browser_language : string = "language" [@@mel.scope "navigator"]

let available =
  [|("en", "English"); ("fr", {js|Français|js})|] |> Js.Dict.fromArray

let default_locale =
  match Js.String.split ~sep:"-" browser_language with
  | [||] ->
      "en"
  | arr -> (
      let lang = Array.get arr 0 in
      match Js.Dict.get available lang with Some _ -> lang | None -> "en" )

let lc = ref default_locale

let get = lc

(* TODO: html.setAttribute('lang', ...); *)
let set new_lc = lc := new_lc
