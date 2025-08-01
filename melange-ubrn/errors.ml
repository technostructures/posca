[@@@uncurried ]
[@@@warning "-27-32-33-44"]

open Ts2ocaml
module UniffiThrownObject =
  struct
    type nonrec 'T t = [ `UniffiThrownObject of 'T ] intf
    type nonrec 'T tags = [ `UniffiThrownObject of 'T ]
    type nonrec ('tags, 'T) this =
      'tags intf constraint 'tags = [> `UniffiThrownObject of 'T ]
    external inner : ('tags, 'T) this -> 'T = "inner"[@@get ]
    external get___baseTypeName : any = "__baseTypeName"[@@scope
                                                          "UniffiThrownObject"]
    [@@val ]
    external __baseTypeName : ('tags, 'T) this -> any = "__baseTypeName"
    [@@get ]
    external make :
      typeName:((string)[@ns.namedArgLoc ]) ->
        inner:(('T)[@ns.namedArgLoc ]) ->
          ?message:((string)[@ns.namedArgLoc ]) -> 'T t =
        "UniffiThrownObject"[@@new ]
    external instanceOf : any -> bool = "instanceOf"[@@scope
                                                      "UniffiThrownObject"]
    [@@val ]
    external castFrom : ('tags, 'T) this -> 'T t = "%identity"
    external asError : 'T t -> Js.Exn.t = "%identity"
  end
module UniffiInternalError =
  struct
    module AnonymousInterface19 =
      struct
        module AnonymousInterface1 =
          struct
            type nonrec t
            external get_name : t -> string = "name"[@@get ]
            external set_name : t -> string -> unit = "name"[@@set ]
            external get_message : t -> string = "message"[@@get ]
            external set_message : t -> string -> unit = "message"[@@set ]
            external get_stack : t -> string option = "stack"[@@get ]
            [@@return nullable]
            external set_stack : t -> string option -> unit = "stack"
            [@@set ]
            external make :
              name:((string)[@ns.namedArgLoc ]) ->
                message:((string)[@ns.namedArgLoc ]) ->
                  ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
          end
        type nonrec t
        let (make :
          t ->
            rustVersion:((any)[@ns.namedArgLoc ]) ->
              bindingsVersion:((any)[@ns.namedArgLoc ]) ->
                AnonymousInterface1.t)
          =
          fun t ->
            fun ~rustVersion:((rustVersion)[@ns.namedArgLoc ]) ->
              fun ~bindingsVersion:((bindingsVersion)[@ns.namedArgLoc ]) ->
                [%raw {js|new t(rustVersion, bindingsVersion)|js}]
        external captureStackTrace :
          t ->
            targetObject:((object')[@ns.namedArgLoc ]) ->
              ?constructorOpt:((Js.Types.function_val)[@ns.namedArgLoc ]) -> unit =
            "captureStackTrace"[@@send ]
        external prepareStackTrace :
          t ->
            err:((Js.Exn.t)[@ns.namedArgLoc ]) ->
              stackTraces:((string array)[@ns.namedArgLoc ]) ->
                any = "prepareStackTrace"[@@send ]
        external get_stackTraceLimit : t -> float = "stackTraceLimit"
        [@@get ]
        external set_stackTraceLimit : t -> float -> unit = "stackTraceLimit"
        [@@set ]
      end
    module AnonymousInterface17 =
      struct
        module AnonymousInterface1 =
          struct
            type nonrec t
            external get_name : t -> string = "name"[@@get ]
            external set_name : t -> string -> unit = "name"[@@set ]
            external get_message : t -> string = "message"[@@get ]
            external set_message : t -> string -> unit = "message"[@@set ]
            external get_stack : t -> string option = "stack"[@@get ]
            [@@return nullable]
            external set_stack : t -> string option -> unit = "stack"
            [@@set ]
            external make :
              name:((string)[@ns.namedArgLoc ]) ->
                message:((string)[@ns.namedArgLoc ]) ->
                  ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
          end
        type nonrec t
        let (make :
          t -> message:((string)[@ns.namedArgLoc ]) -> AnonymousInterface1.t)
          =
          fun t ->
            fun ~message:((message)[@ns.namedArgLoc ]) ->
              [%raw {js|new t(message)|js}]
        external captureStackTrace :
          t ->
            targetObject:((object')[@ns.namedArgLoc ]) ->
              ?constructorOpt:((Js.Types.function_val)[@ns.namedArgLoc ]) -> unit =
            "captureStackTrace"[@@send ]
        external prepareStackTrace :
          t ->
            err:((Js.Exn.t)[@ns.namedArgLoc ]) ->
              stackTraces:((string array)[@ns.namedArgLoc ]) ->
                any = "prepareStackTrace"[@@send ]
        external get_stackTraceLimit : t -> float = "stackTraceLimit"
        [@@get ]
        external set_stackTraceLimit : t -> float -> unit = "stackTraceLimit"
        [@@set ]
      end
    module AnonymousInterface14 =
      struct
        module AnonymousInterface1 =
          struct
            type nonrec t
            external get_name : t -> string = "name"[@@get ]
            external set_name : t -> string -> unit = "name"[@@set ]
            external get_message : t -> string = "message"[@@get ]
            external set_message : t -> string -> unit = "message"[@@set ]
            external get_stack : t -> string option = "stack"[@@get ]
            [@@return nullable]
            external set_stack : t -> string option -> unit = "stack"
            [@@set ]
            external make :
              name:((string)[@ns.namedArgLoc ]) ->
                message:((string)[@ns.namedArgLoc ]) ->
                  ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
          end
        type nonrec t
        let (make :
          t -> func:((string)[@ns.namedArgLoc ]) -> AnonymousInterface1.t) =
          fun t ->
            fun ~func:((func)[@ns.namedArgLoc ]) ->
              [%raw {js|new t(func)|js}]
        external captureStackTrace :
          t ->
            targetObject:((object')[@ns.namedArgLoc ]) ->
              ?constructorOpt:((Js.Types.function_val)[@ns.namedArgLoc ]) -> unit =
            "captureStackTrace"[@@send ]
        external prepareStackTrace :
          t ->
            err:((Js.Exn.t)[@ns.namedArgLoc ]) ->
              stackTraces:((string array)[@ns.namedArgLoc ]) ->
                any = "prepareStackTrace"[@@send ]
        external get_stackTraceLimit : t -> float = "stackTraceLimit"
        [@@get ]
        external set_stackTraceLimit : t -> float -> unit = "stackTraceLimit"
        [@@set ]
      end
    module AnonymousInterface12 =
      struct
        module AnonymousInterface1 =
          struct
            type nonrec t
            external get_name : t -> string = "name"[@@get ]
            external set_name : t -> string -> unit = "name"[@@set ]
            external get_message : t -> string = "message"[@@get ]
            external set_message : t -> string -> unit = "message"[@@set ]
            external get_stack : t -> string option = "stack"[@@get ]
            [@@return nullable]
            external set_stack : t -> string option -> unit = "stack"
            [@@set ]
            external make :
              name:((string)[@ns.namedArgLoc ]) ->
                message:((string)[@ns.namedArgLoc ]) ->
                  ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
          end
        type nonrec t
        let (make : t -> AnonymousInterface1.t) =
          fun t -> [%raw {js|new t()|js}]
        external captureStackTrace :
          t ->
            targetObject:((object')[@ns.namedArgLoc ]) ->
              ?constructorOpt:((Js.Types.function_val)[@ns.namedArgLoc ]) -> unit =
            "captureStackTrace"[@@send ]
        external prepareStackTrace :
          t ->
            err:((Js.Exn.t)[@ns.namedArgLoc ]) ->
              stackTraces:((string array)[@ns.namedArgLoc ]) ->
                any = "prepareStackTrace"[@@send ]
        external get_stackTraceLimit : t -> float = "stackTraceLimit"
        [@@get ]
        external set_stackTraceLimit : t -> float -> unit = "stackTraceLimit"
        [@@set ]
      end
    module AnonymousInterface1 =
      struct
        type nonrec t
        external get_name : t -> string = "name"[@@get ]
        external set_name : t -> string -> unit = "name"[@@set ]
        external get_message : t -> string = "message"[@@get ]
        external set_message : t -> string -> unit = "message"[@@set ]
        external get_stack : t -> string option = "stack"[@@get ][@@return
                                                                   nullable]
        external set_stack : t -> string option -> unit = "stack"[@@set ]
        external make :
          name:((string)[@ns.namedArgLoc ]) ->
            message:((string)[@ns.namedArgLoc ]) ->
              ?stack:((string)[@ns.namedArgLoc ]) -> t = ""[@@obj ]
      end
    external apiChecksumMismatch :
      AnonymousInterface14.t = "ApiChecksumMismatch"[@@scope
                                                      "UniffiInternalError"]
    [@@val ]
    external numberOverflow : AnonymousInterface12.t = "NumberOverflow"
    [@@scope "UniffiInternalError"][@@val ]
    external dateTimeOverflow : AnonymousInterface12.t = "DateTimeOverflow"
    [@@scope "UniffiInternalError"][@@val ]
    external bufferOverflow : AnonymousInterface12.t = "BufferOverflow"
    [@@scope "UniffiInternalError"][@@val ]
    external contractVersionMismatch :
      AnonymousInterface19.t = "ContractVersionMismatch"[@@scope
                                                          "UniffiInternalError"]
    [@@val ]
    external incompleteData : AnonymousInterface12.t = "IncompleteData"
    [@@scope "UniffiInternalError"][@@val ]
    external abortError : AnonymousInterface12.t = "AbortError"[@@scope
                                                                 "UniffiInternalError"]
    [@@val ]
    external unexpectedEnumCase :
      AnonymousInterface12.t = "UnexpectedEnumCase"[@@scope
                                                     "UniffiInternalError"]
    [@@val ]
    external unexpectedNullPointer :
      AnonymousInterface12.t = "UnexpectedNullPointer"[@@scope
                                                        "UniffiInternalError"]
    [@@val ]
    external unexpectedRustCallStatusCode :
      AnonymousInterface12.t = "UnexpectedRustCallStatusCode"[@@scope
                                                               "UniffiInternalError"]
    [@@val ]
    external unexpectedRustCallError :
      AnonymousInterface12.t = "UnexpectedRustCallError"[@@scope
                                                          "UniffiInternalError"]
    [@@val ]
    external unexpectedStaleHandle :
      AnonymousInterface12.t = "UnexpectedStaleHandle"[@@scope
                                                        "UniffiInternalError"]
    [@@val ]
    external rustPanic : AnonymousInterface17.t = "RustPanic"[@@scope
                                                               "UniffiInternalError"]
    [@@val ]
    external unimplemented : AnonymousInterface17.t = "Unimplemented"
    [@@scope "UniffiInternalError"][@@val ]
  end
module UniffiError =
  struct
    type nonrec t = [ `UniffiError ] intf
    type nonrec tags = [ `UniffiError ]
    type nonrec 'tags this = 'tags intf constraint 'tags = [> `UniffiError ]
    external make :
      enumTypeName:((string)[@ns.namedArgLoc ]) ->
        variantName:((string)[@ns.namedArgLoc ]) ->
          ?message:((string)[@ns.namedArgLoc ]) -> t = "UniffiError"[@@new ]
    external instanceOf : any -> bool = "instanceOf"[@@scope "UniffiError"]
    [@@val ]
    external castFrom : 'tags this -> t = "%identity"
    external asError : t -> Js.Exn.t = "%identity"
  end
