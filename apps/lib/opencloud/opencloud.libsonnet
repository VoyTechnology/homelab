// OpenCloud settings on top of the library: sign-in through Pocket ID only.
{
  opencloud+: {
    env+:: {
      // Pocket ID replaces the built-in identity provider.
      OC_EXCLUDE_RUN_SERVICES: 'idp',
      OC_OIDC_ISSUER: 'https://%s' % $._config.oidc_host,
      WEBFINGER_WEB_OIDC_CLIENT_ID: 'opencloud',
      WEBFINGER_WEB_OIDC_CLIENT_SCOPES: 'openid profile email',
      PROXY_OIDC_REWRITE_WELLKNOWN: true,
      // Accounts are created on first login, named after the Pocket ID username.
      PROXY_AUTOPROVISION_ACCOUNTS: true,
      PROXY_USER_OIDC_CLAIM: 'preferred_username',
      PROXY_USER_CS3_CLAIM: 'username',
      PROXY_AUTOPROVISION_CLAIM_USERNAME: 'preferred_username',
      PROXY_AUTOPROVISION_CLAIM_EMAIL: 'email',
      PROXY_AUTOPROVISION_CLAIM_DISPLAYNAME: 'name',
    },
  },
}
