// The Pocket ID client for the web app. The operator creates the client; no Secret is needed
// because the client is public (PKCE) and its ID is fixed here. No generated library for the
// CRDs, so a plain object.
{
  local hosts = [$._config.internal_host, $._config.external_host],

  opencloud+: {
    oidc_client: {
      apiVersion: 'pocketid.internal/v1alpha1',
      kind: 'PocketIDOIDCClient',
      metadata: { name: 'opencloud', namespace: $._config.namespace },
      spec: {
        name: 'OpenCloud',
        clientID: 'opencloud',
        isPublic: true,
        pkceEnabled: true,
        // Both hosts are listed so that enabling the external route needs no change in Pocket ID.
        callbackUrls: std.flattenArrays([
          [
            'https://%s/' % h,
            'https://%s/oidc-callback.html' % h,
            'https://%s/oidc-silent-redirect.html' % h,
          ]
          for h in hosts
        ]),
        launchUrl: 'https://%s' % $._config.host,
        allowedUserGroups: [{ name: 'member', namespace: $._config.pocketid_namespace }],
        secret: { enabled: false },
      },
    },
  },
}
