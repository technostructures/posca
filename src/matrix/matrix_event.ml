type event_id = Matrix_sdk.Common.event_id

(* https://spec.matrix.org/latest/client-server-api/#mroommessage-msgtypes *)
(* TODO: this all assumes no encryption *)

type text_params = {body: string; formatted_body: string option}

type image_params = {body: string; formatted_body: string option; url: string}

type thumbnail_info = {h: int; mimetype: string; size: int; w: int}

type video_info =
  { duration: int
  ; h: int
  ; mimetype: string
  ; size: int
  ; thumbnail_info: thumbnail_info
  ; thumbnail_url: string
  ; w: int }

type video_params =
  {body: string; formatted_body: string option; url: string; info: video_info}

(* TODO: uncomment and implement all message types *)
type parsed_message =
  | Text of text_params
  | Image of image_params
  | Video of video_params
(* | Emote of body *)
(* | Notice of body *)
(* | File of ... *)
(* | Audio of ... *)
(* | Location of ... *)

let parse_message event =
  let content = event##getContent () in
  match Js.Dict.get content "msgtype" with
  | None ->
      Text
        { body= Js.Dict.unsafeGet content "body"
        ; formatted_body= Js.Dict.get content "formatted_body" }
  | Some "m.text" ->
      Text
        { body= Js.Dict.unsafeGet content "body"
        ; formatted_body= Js.Dict.get content "formatted_body" }
  | Some "m.image" ->
      Image
        { body= Js.Dict.unsafeGet content "body"
        ; formatted_body= Js.Dict.get content "formatted_body"
        ; url= Js.Dict.unsafeGet content "url" }
  | Some "m.video" ->
      Video
        { body= Js.Dict.unsafeGet content "body"
        ; formatted_body= Js.Dict.get content "formatted_body"
        ; url= Js.Dict.unsafeGet content "url"
        ; info= Js.Dict.unsafeGet content "info" |> Obj.magic }
  (* | Some "m.emote" -> *)
  (* | Some "m.notice" -> *)
  (* | Some "m.file" -> *)
  (* | Some "m.audio" -> *)
  (* | Some "m.location" -> *)
  | Some _ ->
      Text
        { body= Js.Dict.unsafeGet content "body"
        ; formatted_body= Js.Dict.get content "formatted_body" }

module TypeState = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = < _type: string > Js.t
end)

module IdState = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = < id: Matrix_sdk.Common.room_id > Js.t
end)

module SpaceParentState = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = < canonical: bool ; via: string array > Js.t
end)

module SpaceChildState = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = < suggested: bool ; via: string array > Js.t
end)

module SpaceRelationState = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = < via: string array > Js.t
end)

module MemberEvent = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = < membership: string > Js.t
end)

(* https://github.com/matrix-org/matrix-spec-proposals/blob/kegan/msc/threading/proposals/2836-threading.md *)

type thread_message_relationship = {rel_type: string; event_id: string}

type thread_message_in_reply_to = {event_id: string}

type thread_message_relates_to =
  { event_id: Matrix_sdk.Common.event_id
  ; is_falling_back: bool (* ; key: string Js.Undefined.t *)
  ; in_reply_to: thread_message_in_reply_to [@mel.as "m.in_reply_to"]
  ; rel_type: string }

type thread_message_content =
  { body: string
  ; msgtype: string
  ; format: string option [@mel.optional]
  ; formatted_body: string option [@mel.optional]
  ; relates_to: thread_message_relates_to option
        [@mel.as "m.relates_to"] [@mel.optional] }
[@@deriving jsProperties]

module ThreadMessage = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = thread_message_content
end)

type reaction_relates_to = {event_id: event_id; rel_type: string; key: string}

type reaction_content =
  {relates_to: reaction_relates_to [@mel.as "m.relates_to"]}

module ReactionMessage = Matrix_sdk.Client.MakeEventAccessors (struct
  type t = reaction_content
end)
