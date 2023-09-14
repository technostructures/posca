external parse_topic_content :
  Models.event_content -> < text: string ; html: string Js.Undefined.t > Js.t
  = "parseTopicContent"
[@@bs.scope "ContentHelpers"] [@@bs.module "matrix-js-sdk"]
