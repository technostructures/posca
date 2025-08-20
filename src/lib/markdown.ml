type markdownit = < render: string -> string [@mel.meth] > Js.t

external new_markdown_renderer : unit -> markdownit = "default"
[@@mel.module "markdown-it"] [@@mel.new]

let render_to_html string =
  let renderer = new_markdown_renderer () in
  renderer##render string
