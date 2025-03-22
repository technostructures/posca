import { OidcTokenRefresher } from "matrix-js-sdk/src/matrix";

export class TokenRefresher extends OidcTokenRefresher {
    async persistTokens({ accessToken, refreshToken }) {
        localStorage.setItem("access_token", accessToken);
        localStorage.setItem("refresh_token", refreshToken);
    }
}
