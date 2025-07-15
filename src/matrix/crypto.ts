import { type MatrixClient } from "matrix-js-sdk/src/matrix";
import { deriveRecoveryKeyFromPassphrase, decodeRecoveryKey, type CryptoCallbacks } from "matrix-js-sdk/src/crypto-api";

export const cryptoCallbacks: CryptoCallbacks = {
  getSecretStorageKey: async ({ keys: keyInfos }) => {
    console.log("getSecretStorageKey");

    const client: MatrixClient = window.matrixc;

    console.log(keyInfos);

    const defaultKeyId = await client.secretStorage.getDefaultKeyId();
    const key = keyInfos[defaultKeyId];

    if (!defaultKeyId || !key)
      return null;

    let recoveryKeyStr = sessionStorage.getItem("recoveryKey");
    let recoveryKey: Uint8Array;
    if (!recoveryKeyStr) {
      recoveryKeyStr = prompt("recovery key:");
      // sessionStorage.setItem("recoveryKey", recoveryKeyStr);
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
}
