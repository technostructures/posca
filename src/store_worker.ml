type on_message

type post_message

type worker

type context

external new_indexed_db_worker : post_message -> worker = "IndexedDBStoreWorker"
[@@bs.new] [@@bs.module "matrix-js-sdk/lib/indexeddb-worker"]

external context : context = "self" [@@bs.val]

external set_on_message : context -> on_message -> unit = "onmessage" [@@bs.set]

external get_on_message : worker -> on_message = "onMessage" [@@bs.get]

external get_post_message : context -> post_message = "postMessage" [@@bs.get]

let remote_worker = new_indexed_db_worker (get_post_message context)

let () = set_on_message context (get_on_message remote_worker)
