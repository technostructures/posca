[@@@uncurried ]
[@@@warning "-27-32-33-44"]
open Ts2ocaml
module UniffiByteArray = Ffi_types.UniffiByteArray
module UniffiHandle = Handle_map.UniffiHandle
module UniffiErrorHandler = Rust_call.UniffiErrorHandler
module UniffiRustCallStatus = Rust_call.UniffiRustCallStatus
module UniffiRustCaller = Rust_call.UniffiRustCaller
module UniffiRustFutureContinuationCallback =
  struct
    type nonrec t =
      handle:((UniffiHandle.t)[@ns.namedArgLoc ]) ->
        pollResult:((float)[@ns.namedArgLoc ]) -> unit
  end
module PollFunc =
  struct
    type nonrec t =
      rustFuture:((Js.bigint)[@ns.namedArgLoc ]) ->
        cb:((UniffiRustFutureContinuationCallback.t)[@ns.namedArgLoc ]) ->
          handle:((UniffiHandle.t)[@ns.namedArgLoc ]) -> unit
  end
module AnonymousInterface0 =
  struct
    type nonrec t
    external get_signal : t -> int = "signal"[@@get ]
    external set_signal : t -> int -> unit = "signal"[@@set ]
    external make : signal:((int)[@ns.namedArgLoc ]) -> t = ""
    [@@obj ]
  end
external uniffiRustCallAsync :
  rustCaller:((UniffiRustCaller.t)[@ns.namedArgLoc ]) ->
    rustFutureFunc:((unit -> Js.bigint)[@ns.namedArgLoc ]) ->
      pollFunc:((PollFunc.t)[@ns.namedArgLoc ]) ->
        cancelFunc:((Js.bigint -> unit)[@ns.namedArgLoc ]) ->
          completeFunc:((rustFuture:((Js.bigint)[@ns.namedArgLoc ]) ->
                           status:((UniffiRustCallStatus.t)[@ns.namedArgLoc ])
                             -> 'F)[@ns.namedArgLoc ])
            ->
            freeFunc:((Js.bigint -> unit)[@ns.namedArgLoc ]) ->
              liftFunc:(('F -> 'T)[@ns.namedArgLoc ]) ->
                liftString:((UniffiByteArray.t -> string)[@ns.namedArgLoc ])
                  ->
                  ?asyncOpts:((AnonymousInterface0.t)[@ns.namedArgLoc ]) ->
                    ?errorHandler:((UniffiErrorHandler.t)[@ns.namedArgLoc ])
                      -> 'T Js.Promise.t = "uniffiRustCallAsync"[@@val ]
external uniffiRustFutureHandleCount :
  unit -> float = "uniffiRustFutureHandleCount"[@@val ]
