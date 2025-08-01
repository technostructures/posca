[@@@uncurried ]
[@@@warning "-27-32-33-44"]

open Ts2ocaml
module UniffiByteArray = Ffi_types.UniffiByteArray
module UniffiErrorHandler =
  struct type nonrec t = UniffiByteArray.t -> Js.Exn.t end
module StringLifter = struct type nonrec t = UniffiByteArray.t -> string end
module UniffiRustCallStatus =
  struct
    module AnonymousInterface0 =
      struct
        type nonrec t
        external get_code : t -> float = "code"[@@get ]
        external set_code : t -> float -> unit = "code"[@@set ]
        external get_errorBuf : t -> UniffiByteArray.t option = "errorBuf"
        [@@get ][@@return nullable]
        external set_errorBuf :
          t -> UniffiByteArray.t option -> unit = "errorBuf"[@@set ]
        external make :
          code:((float)[@ns.namedArgLoc ]) ->
            ?errorBuf:((UniffiByteArray.t)[@ns.namedArgLoc ]) -> t = ""
        [@@obj ]
      end
    type nonrec t = AnonymousInterface0.t
  end
module RustCallFn =
  struct type nonrec 'T t = UniffiRustCallStatus.t -> 'T end
module UniffiRustCaller =
  struct
    type nonrec t = [ `UniffiRustCaller ] intf
    type nonrec tags = [ `UniffiRustCaller ]
    type nonrec 'tags this =
      'tags intf constraint 'tags = [> `UniffiRustCaller ]
    external get_statusConstructor : 'tags this -> any = "statusConstructor"
    [@@get ]
    external set_statusConstructor :
      'tags this -> any -> unit = "statusConstructor"[@@set ]
    external make :
      ?statusConstructor:((unit -> UniffiRustCallStatus.t)[@ns.namedArgLoc ])
        -> t = "UniffiRustCaller"[@@new ]
    external rustCall :
      'tags this ->
        caller:(('T RustCallFn.t)[@ns.namedArgLoc ]) ->
          ?liftString:((StringLifter.t)[@ns.namedArgLoc ]) -> 'T = "rustCall"
    [@@send ]
    external rustCallWithError :
      'tags this ->
        errorHandler:((UniffiErrorHandler.t)[@ns.namedArgLoc ]) ->
          caller:(('T RustCallFn.t)[@ns.namedArgLoc ]) ->
            ?liftString:((StringLifter.t)[@ns.namedArgLoc ]) -> 'T =
        "rustCallWithError"[@@send ]
    external createCallStatus :
      'tags this -> UniffiRustCallStatus.t = "createCallStatus"[@@send ]
    external createErrorStatus :
      'tags this ->
        code:((float)[@ns.namedArgLoc ]) ->
          errorBuf:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
            UniffiRustCallStatus.t = "createErrorStatus"[@@send ]
    external makeRustCall :
      'tags this ->
        caller:(('T RustCallFn.t)[@ns.namedArgLoc ]) ->
          liftString:((StringLifter.t)[@ns.namedArgLoc ]) ->
            ?errorHandler:((UniffiErrorHandler.t)[@ns.namedArgLoc ]) -> 'T =
        "makeRustCall"[@@send ]
    external castFrom : 'tags this -> t = "%identity"
  end
module UniffiRustArcPtr =
  struct
    module AnonymousInterface1 =
      struct
        type nonrec t
        external markDestroyed : t -> unit = "markDestroyed"[@@send ]
      end
    type nonrec t = AnonymousInterface1.t
  end
external call_success : float = "CALL_SUCCESS"[@@val ]
external call_error : float = "CALL_ERROR"[@@val ]
external call_unexpected_error : float = "CALL_UNEXPECTED_ERROR"[@@val ]
external call_cancelled : float = "CALL_CANCELLED"[@@val ]
