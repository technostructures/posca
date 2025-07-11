import { type MatrixClient } from "matrix-js-sdk/src/matrix";
import { deriveRecoveryKeyFromPassphrase, decodeRecoveryKey, type CryptoCallbacks } from "matrix-js-sdk/src/crypto-api";

export const cryptoCallbacks: CryptoCallbacks = {
  getSecretStorageKey: async ({ keys: keyInfos }) => {
    const client: MatrixClient = window.matrixc;

    console.log(keyInfos);

    const defaultKeyId = await client.secretStorage.getDefaultKeyId();
    const key = keyInfos[defaultKeyId];
    console.assert(defaultKeyId && key);

    let recoveryKeyStr = sessionStorage.getItem("recoveryKey");
    let recoveryKey: Uint8Array;
    if (!recoveryKeyStr) {
      let recoveryKeyStr = prompt("recovery key:");
      sessionStorage.setItem("recoveryKey", recoveryKeyStr);
    }

    const hasPassphrase = key.passphrase?.salt && key.passphrase?.iterations;
    if (hasPassphrase)
      recoveryKey = await deriveRecoveryKeyFromPassphrase(recoveryKeyStr, key.passphrase.salt, key.passphrase.iterations);
    else
      recoveryKey = decodeRecoveryKey(recoveryKeyStr);
    console.log(recoveryKey);

    return [defaultKeyId, recoveryKey];
  }
}

export async function initCrypto() {
  const client: MatrixClient = window.matrixc;

  console.log("init");
  await client.initRustCrypto();

  const crypto = client.getCrypto();

  console.log("bootstrapSecretStorage");
  crypto.bootstrapSecretStorage({
    // createSecretStorageKey: async () => {
    //   return storageKey;
    // },
  });

  console.log("bootstrapCrossSigning");
  crypto.bootstrapCrossSigning({
    // authUploadDeviceSigningKeys: async (makeRequest) => {
    //   return makeRequest(authDict);
    // },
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
}
