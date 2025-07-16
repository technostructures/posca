import { type MatrixClient } from "matrix-js-sdk/src/matrix";
import { deriveRecoveryKeyFromPassphrase, decodeRecoveryKey, type CryptoCallbacks } from "matrix-js-sdk/src/crypto-api";
import { VerifierEvent, } from "matrix-js-sdk/src/crypto-api";

declare global {
  interface Window {
    matrixc: MatrixClient;
  }
}

export const cryptoCallbacks: CryptoCallbacks = {
  getSecretStorageKey: async ({ keys: keyInfos }) => {
    const client: MatrixClient = window.matrixc;

    const defaultKeyId = await client.secretStorage.getDefaultKeyId();
    const key = keyInfos[defaultKeyId];

    if (!defaultKeyId || !key)
      return null;

    let recoveryKeyStr: string = null;

    // Load cached encrypted recovery key
    let encryptedRecoveryKey = localStorage.getItem("encryptedRecoveryKey");
    if (encryptedRecoveryKey) {
      const deviceKeyManager = new DeviceKeyManager();
      try {
        recoveryKeyStr = await deviceKeyManager.decrypt(encryptedRecoveryKey);
      } catch (e) {
        console.error("Failed to decrypt recovery key:", e);
        recoveryKeyStr = null;
      }
    }

    // If no cached recovery key, prompt the user
    if (!recoveryKeyStr) {
      recoveryKeyStr = prompt("recovery key:");
      const deviceKeyManager = new DeviceKeyManager();
      let b = new TextEncoder().encode(recoveryKeyStr);
      const encryptedRecoveryKey = await deviceKeyManager.encrypt(b);
      localStorage.setItem("encryptedRecoveryKey", encryptedRecoveryKey);
    }

    let recoveryKey: Uint8Array;
    const hasPassphrase = key.passphrase?.salt && key.passphrase?.iterations;
    if (hasPassphrase)
      recoveryKey = await deriveRecoveryKeyFromPassphrase(recoveryKeyStr, key.passphrase.salt, key.passphrase.iterations);
    else
      recoveryKey = decodeRecoveryKey(recoveryKeyStr);

    return [defaultKeyId, recoveryKey];
  }
}

// crypto initialization
//
// test if user has cross signing keys
// https://github.com/element-hq/element-web/blob/8bb1b22d466e47e5830d008d2012d0038ed0dfd8/src/components/structures/MatrixChat.tsx#L386
// create cross signing keys: bootstrapCrossSigning with proper callback
// https://github.com/element-hq/element-web/blob/8bb1b22d466e47e5830d008d2012d0038ed0dfd8/src/CreateCrossSigning.ts#L28
// check key backup and create if none
export async function initCrypto() {
  const client: MatrixClient = window.matrixc;

  console.log("init");
  await client.initRustCrypto();

  const crypto = client.getCrypto();

  // if (await client.secretStorage.hasKey())
  // if (client.secretStorage.checkKey(key, keyInfo))
  // await crypto.resetKeyBackup();
  // await crypto.userHasCrossSigningKeys()
  // const currentKeyBackup = await cryptoApi.checkKeyBackupAndEnable();
  // if (currentKeyBackup === null) {
  //     await cryptoApi.resetKeyBackup();
  // }

  const setupNewSecretStorage = false;
  const setupNewKeyBackup = false;
  const setupNewCrossSigning = false;

  console.log("bootstrapSecretStorage");
  crypto.bootstrapSecretStorage({
    createSecretStorageKey: async () => {
      console.log("createSecretStorageKey");

      const recoveryKey = await crypto.createRecoveryKeyFromPassphrase();

      console.log("save this recovery key: " + recoveryKey.encodedPrivateKey)

      // return null;
      return recoveryKey;
    },
    setupNewSecretStorage: setupNewSecretStorage,
    setupNewKeyBackup: setupNewKeyBackup,
  });

  console.log("bootstrapCrossSigning");
  crypto.bootstrapCrossSigning({
    authUploadDeviceSigningKeys: async (makeRequest) => {
      console.log("authUploadDeviceSigningKeys");

      const password = prompt("Password:");

      const authDict = {
        type: "m.login.password",
        identifier: {
          type: "m.id.user",
          user: client.getUserId(),
        },
        password: password,
      }

      return makeRequest(authDict);
    },
    setupNewCrossSigning: setupNewCrossSigning,
  })

  try {
    console.log("restoreKeyBackup from cache");
    await crypto.restoreKeyBackup({
      // progressCallback: this.progressCallback
    });
  } catch (e) {
    console.log(e);

    console.log("restoreKeyBackup from secret storage");
    await crypto.loadSessionBackupPrivateKeyFromSecretStorage();
    await crypto.restoreKeyBackup({
      // progressCallback: this.progressCallback
    });
  }

  //if (confirm("Verify device ?")) {
  //  const request = await crypto.requestDeviceVerification(window.matrixc.getUserId(), window.matrixc.getDeviceId());
  //  const verifier = await request.startVerification("m.sas.v1");
  //  verifier.on(VerifierEvent.ShowSas, (event) => {
  //    console.log("ShowSas:", event);
  //  });
  //  verifier.on(VerifierEvent.ShowReciprocateQr, (event) => {
  //    console.log("ShowReciprocateQr:", event);
  //  });
  //  verifier.on(VerifierEvent.Cancel, (event) => {
  //    console.log("Cancel:", event);
  //  });
  //  await verifier.verify()
  //}
}

const DB_NAME = "device_keys_db";
const STORE_NAME = "device_keys_store";
export class DeviceKeyManager {
  private db: IDBDatabase | null = null;

  constructor() { }

  private async openDb(): Promise<IDBDatabase> {
    if (this.db) {
      return this.db;
    }

    return new Promise((resolve, reject) => {
      const request = indexedDB.open(DB_NAME, 1);

      request.onerror = () => {
        reject(new Error('Failed to open IndexedDB.'));
      };

      request.onsuccess = () => {
        this.db = request.result;
        resolve(this.db);
      };

      request.onupgradeneeded = (event) => {
        const db = (event.target as IDBOpenDBRequest).result;
        if (!db.objectStoreNames.contains(STORE_NAME)) {
          db.createObjectStore(STORE_NAME);
        }
      };
    });
  }

  private async generateAndStoreKey(): Promise<CryptoKey> {
    const key = await window.crypto.subtle.generateKey(
      {
        name: 'AES-GCM',
        length: 256,
      },
      false, // non-extractable
      ['encrypt', 'decrypt']
    );

    const db = await this.openDb();
    const tx = db.transaction(STORE_NAME, 'readwrite');
    const store = tx.objectStore(STORE_NAME);
    store.put(key, window.matrixc.getUserId());

    await new Promise<void>((resolve, reject) => {
      tx.oncomplete = () => resolve();
      tx.onerror = () => reject(tx.error);
      tx.onabort = () => reject(new Error('Transaction aborted'));
    });

    return key;
  }

  public async getDeviceKey(): Promise<CryptoKey> {
    const db = await this.openDb();
    const tx = db.transaction(STORE_NAME, 'readonly');
    const store = tx.objectStore(STORE_NAME);
    const request = store.get(window.matrixc.getUserId());

    return new Promise((resolve, reject) => {
      request.onsuccess = () => {
        if (request.result) {
          resolve(request.result as CryptoKey);
        } else {
          // Key not found, generate and store a new one
          this.generateAndStoreKey().then(resolve).catch(reject);
        }
      };
      request.onerror = () => {
        reject(request.error);
      };
    });
  }

  public async encrypt(data: Uint8Array): Promise<string> {
    const key = await this.getDeviceKey();
    const iv = window.crypto.getRandomValues(new Uint8Array(12)); // 96-bit IV for AES-GCM

    const encryptedData = await window.crypto.subtle.encrypt(
      {
        name: 'AES-GCM',
        iv: iv,
      },
      key,
      data
    );

    // Prepend the IV to the ciphertext for storage
    const result = new Uint8Array(iv.length + encryptedData.byteLength);
    result.set(iv, 0);
    result.set(new Uint8Array(encryptedData), iv.length);

    // Convert to base64 using browser-compatible method
    const base64String = btoa(Array.from(result, byte => String.fromCharCode(byte)).join(''));
    return base64String;
  }

  public async decrypt(b64Data: string): Promise<string> {
    const key = await this.getDeviceKey();
    // Convert base64 to Uint8Array using browser-compatible method
    const binaryString = atob(b64Data);
    const dataArray = new Uint8Array(binaryString.length);
    for (let i = 0; i < binaryString.length; i++) {
      dataArray[i] = binaryString.charCodeAt(i);
    }

    const iv = dataArray.slice(0, 12);
    const encryptedData = dataArray.slice(12);

    const decryptedData = await window.crypto.subtle.decrypt(
      {
        name: 'AES-GCM',
        iv: iv,
      },
      key,
      encryptedData
    );

    // Convert decrypted data back to string
    const decryptedArray = new Uint8Array(decryptedData);
    return new TextDecoder().decode(decryptedArray);
  }

  public async clear(): Promise<void> {
    const db = await this.openDb();
    const tx = db.transaction(STORE_NAME, 'readwrite');
    const store = tx.objectStore(STORE_NAME);
    const request = store.clear();

    return new Promise((resolve, reject) => {
      tx.oncomplete = () => resolve();
      tx.onerror = () => reject(tx.error);
    });
  }
}
