[@@@uncurried ]
[@@@warning "-27-32-33-44"]
open Ts2ocaml
module UniffiByteArray = Ffi_types.UniffiByteArray
module UniffiForeignFutureFree = struct type nonrec t = Js.bigint -> unit end
module UniffiForeignFuture =
  struct
    module AnonymousInterface0 =
      struct
        type nonrec t
        external get_handle : t -> Js.bigint = "handle"[@@get ]
        external set_handle : t -> Js.bigint -> unit = "handle"[@@set ]
        external get_free : t -> UniffiForeignFutureFree.t = "free"[@@get ]
        external set_free : t -> UniffiForeignFutureFree.t -> unit = "free"
        [@@set ]
        external make :
          handle:((Js.bigint)[@ns.namedArgLoc ]) ->
            free:((UniffiForeignFutureFree.t)[@ns.namedArgLoc ]) -> t = ""
        [@@obj ]
      end
    type nonrec t = AnonymousInterface0.t
  end
external uniffiTraitInterfaceCallAsync :
  makeCall:((int -> 'T Js.Promise.t)[@ns.namedArgLoc ]) ->
    handleSuccess:(('T -> unit)[@ns.namedArgLoc ]) ->
      handleError:((callStatus:((float)[@ns.namedArgLoc ]) ->
                      errorBuffer:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
                        unit)[@ns.namedArgLoc ])
        ->
        lowerString:((string -> UniffiByteArray.t)[@ns.namedArgLoc ]) ->
          UniffiForeignFuture.t = "uniffiTraitInterfaceCallAsync"[@@val ]
external uniffiTraitInterfaceCallAsyncWithError :
  makeCall:((int -> 'T Js.Promise.t)[@ns.namedArgLoc ]) ->
    handleSuccess:(('T -> unit)[@ns.namedArgLoc ]) ->
      handleError:((callStatus:((float)[@ns.namedArgLoc ]) ->
                      errorBuffer:((UniffiByteArray.t)[@ns.namedArgLoc ]) ->
                        unit)[@ns.namedArgLoc ])
        ->
        isErrorType:((any -> bool)[@ns.namedArgLoc ]) ->
          lowerError:(('E -> UniffiByteArray.t)[@ns.namedArgLoc ]) ->
            lowerString:((string -> UniffiByteArray.t)[@ns.namedArgLoc ]) ->
              UniffiForeignFuture.t =
    "uniffiTraitInterfaceCallAsyncWithError"[@@val ]
external uniffiForeignFutureHandleCount :
  unit -> float = "uniffiForeignFutureHandleCount"[@@val ]
