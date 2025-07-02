import { IndexedDBStoreWorker } from "matrix-js-sdk/src/indexeddb-worker";

const remote_worker = new IndexedDBStoreWorker(self.postMessage);

self.onmessage = remote_worker.onMessage;
