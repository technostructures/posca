type route =
  | Index
  | Login
  | Signup
  | Logout
  | CreateRoom of Matrix.room_id option
  | Room of Matrix.room_address

module StringCmp = Belt.Id.MakeComparable (struct
  type t = string

  let cmp a b = String.compare a b
end)

type route_params = (StringCmp.t, string, StringCmp.identity) Belt.Map.t

(* we use Belt.Map until Belt.Map.String is fixed *)

let route_of_location location =
  (* let as_list = Belt.Array.toList input in *)
  let rec list_to_map output = function
    | key :: value :: rest ->
        list_to_map (Belt.Map.set output key value) rest
    | _ ->
        output
  in
  let parse_params params =
    params
    |> Js.String.sliceToEnd ~from:1
    |> Js.String.split "&" |> Array.to_list
    |. Belt.List.map (fun kv -> Js.String.split "=" kv |> Array.to_list)
    |> Belt.List.flatten
    |> list_to_map (Belt.Map.make ~id:(module StringCmp))
  in
  (* Js.log location; *)
  (* Js.log (parse_params location.Web.Location.search); *)
  let route =
    Js.String.split "/"
      (location.Web.Location.pathname ^ location.Web.Location.hash)
  in
  (* let () = Js.log (Js.String.split "/" location.Web.Location.pathname) in *)
  match route with
  | [|""; "login"|] ->
      Login
  | [|""; "signup"|] ->
      Signup
  | [|""; "logout"|] ->
      Logout
  | [|""; "room"; "new"|] ->
      let group =
        parse_params location.Web.Location.search |. Belt.Map.get "group"
      in
      CreateRoom group
  | [|""; "room"; room_address|] -> (
    match Js.String.charAt 0 (Js.Global.decodeURIComponent room_address) with
    | "!" ->
        Room (Id room_address)
    | "#" ->
        Room (Alias room_address)
    | _ ->
        Index )
  | _ ->
      Index

type dom

external dom : dom = "document" [@@bs.val]

external set_dom_title : dom -> string -> unit = "title" [@@bs.set]

let set_title title = set_dom_title dom title

let set_title_for_route = function
  | Index ->
      set_title (T.router_title {page= "index"})
  | Login ->
      set_title (T.router_title {page= "login"})
  | Signup ->
      set_title (T.router_title {page= "signup"})
  | Logout ->
      set_title (T.router_title {page= "logout"})
  | CreateRoom None ->
      set_title (T.router_title {page= "create-chat"})
  | CreateRoom (Some group_id) ->
      set_title (T.router_title {page= "create-chat"})
  | Room (Id room_id) ->
      set_title (T.router_title {page= "room"})
  | Room (Alias room_alias) ->
      set_title (T.router_title {page= "room"})

let location_of_route = function
  | Index ->
      "/"
  | Login ->
      "/login"
  | Signup ->
      "/signup"
  | Logout ->
      "/logout"
  | CreateRoom None ->
      "/chat/new"
  | CreateRoom (Some group_id) ->
      "/chat/new?group=" ^ group_id
  | Room (Id room_id) ->
      Printf.sprintf "/room/%s" room_id
  | Room (Alias room_alias) ->
      Printf.sprintf "/room/%s" room_alias

let link_props msg route =
  [ Tea.Html.href (location_of_route route)
  ; Tea.Html2.Events.preventDefaultOn "click"
      (Tea_json.Decoder.succeed (msg route)) ]

let link ?(key = "") ?(unique = "") ?(props = []) msg route content =
  Tea.Html.a ~key ~unique
    (Belt.List.concat props (link_props msg route))
    content
